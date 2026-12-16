import Law.Common

/-!
# DL 166/2013 (práticas individuais restritivas do comércio, PIRC), batch 007

## Articles formalized
* 4 (transparency): who must hold price tables and give them on request; the mandatory content of the conditions of
  sale (unless trade secret); nullity of unwritten supplier-remuneration clauses; three-year retention.
* 5 (venda com prejuízo): effective purchase price (invoice unit price net of qualifying discounts and payments),
  the sale floor (plus taxes and, where applicable, transport), selling price net of direct sale discounts
  (deferred ones only for later purchase of the same product), the exceptions of n.º 11 (c substitutes the new
  invoice price), invoice acceptance (25 days), rectification (20 days) and n.º 9.
* 7 (práticas negociais abusivas): n.ºs 1, 3, 4, 5 as a decision procedure over `Bool` facts, the three-month
  credit/debit-note limit of n.º 1 d) and its exceptional extension up to six months (n.º 7), nullity (n.º 8).
* 7-B (agri-food): the 30-day perishable/cancellation rule and alíneas b) to e) with their exceptions.
* 8 (medidas cautelares): hearing within 5 days, decision within 10 days of the hearing, automatic lapse of the
  provisional measure and of the art. 11 sanction, 90-day definitive measure renewable once, 180-day accusation.
* 10 (coimas): the 2 × 5 table of frames by severity and agent size.
* 11 (sanção pecuniária compulsória): daily amount 2 000 to 50 000 EUR, non-decreasing, at most 30 days and
  1 500 000 EUR cumulatively.
* 17 (existing supply contracts cease 12 months after entry into force unless revised; nullity of new clauses),
  18 (biennial DGAE report from the end of the second year; ASAE data by 15 February), 21 (entry into force 60 days
  after publication on 2013-12-27; art. 19 the day after).

## Modelling choices and readings
* Money in integer cents. Judgment facts ("efetivas e proporcionais", "exorbitantes", "ameaçados de deterioração
  rápida", "devidamente justificado") are `Bool` inputs.
* Month periods ("três meses", "12 meses", "seis meses") use `addMonths`, clamping the day to the month end. Day
  periods are counted as calendar days with `Date.addDays`.
* 5 n.º 11 c): although listed as an exception to n.º 1, the text says the effective purchase price "é substituído
  pelo preço resultante da nova fatura": modelled as a substitution (only when the new price is lower), not as a
  blanket exemption (`replenishment_still_bounded`).
* 5 n.º 7: an invoice is accepted iff no complaint within 25 days of receipt; n.ºs 8 and 9: a rectified invoice is
  considered only if the complaint was timely and the rectification is issued within 20 days of the complaint
  (`rectification_latest`: at most 45 days after receipt).
* 7 n.º 3: the conjunction "e" is literal: an undiscriminated deduction is prohibited only if the other party
  objects within 25 days (the start of that period is not stated; it is an input `objectedInTime`).
* 7 n.º 7: the extension is available only for the listed goods, if justified and agreed, capped at 6 months.
* 8 n.º 2: the 5 days bound the *promotion* of the hearing and the 10 days run from its *realização*; nothing in the
  text bounds when the hearing is held, so the provisional measure has no hard upper bound in days
  (`provisional_no_hard_bound`). Read as drafting looseness, not as a finding. The start of the 180-day accusation
  period (n.º 4) is not stated; it is a parameter.
* 10: the severity (art. 9) and the agent size (RJCE, n.º 4) are inputs; art. 9 is not in this batch.
* 18 n.º 1: "no final do segundo ano a contar da data da respetiva entrada em vigor" is read as 24 months after
  2014-02-25, then every 24 months.

## Notes (not findings)
* 5: the DB text has two paragraphs numbered 11; the second (burden of proof on the seller) cites "n.os 4 e 5" for
  the selling price, which is governed by n.ºs 5 and 6 (n.º 4 governs the documentation of discounts). Harmless.
* 5 n.º 4 and 7 n.º 1 d) agree on the three-month limit (`art5_note_counts_not_late_art7`); a note issued under
  the n.º 7 extension (months 4 to 6) is lawful under art. 7 but is not counted in the effective purchase price
  under art. 5 n.º 4 (`art7_extended_note_ignored_by_art5`), so it raises the sale floor. Coherent, stricter.
* 11 n.º 4 b) (1 500 000 EUR) is redundant: 30 days × 50 000 EUR is exactly that (`sps_amount_cap_redundant`).
* 11: the DB text runs the numbered paragraphs together (artefact).
* 10: frames are increasing with agent size and muito grave ≥ grave for every size (`coima_frames_monotone`).

## Findings
None.

## Left out
4 n.º 1 (only the qualitative principle, kept as an input), 5 n.º 10 (material error), 7 n.º 9 (self-regulation
under art. 16), 18 n.º 3's report content.
-/

namespace Law.Acts.DL_166_2013.P007

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Article 21: entry into force -/

/-- Publication date (DR n.º 251/2013, Série I de 2013-12-27). -/
def publication : Date := ⟨2013, 12, 27⟩

/-- Source: DL 166/2013 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

/-- Source: DL 166/2013 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Art. 19 enters into force the day after publication. -/
def art19EntryIntoForce : Date := publication.addDays 1

theorem entry_dates : entryIntoForce = ⟨2014, 2, 25⟩ ∧ art19EntryIntoForce = ⟨2013, 12, 28⟩ := by decide +kernel

/-! ## Article 4: transparency -/

inductive Operator
  | producer | manufacturer | importer | distributor | packer | wholesaler | serviceProvider | retailer | consumer
  deriving DecidableEq, Repr

/-- Source: DL 166/2013 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Operators bound to hold price tables with conditions of sale. -/
def mustHoldPriceTables : Operator → Bool
  | .producer | .manufacturer | .importer | .distributor | .packer | .wholesaler | .serviceProvider => true
  | _ => false

/-- Source: DL 166/2013 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Breach: a bound operator lacks the tables, or refuses
them to a requesting reseller/user. -/
def art4n2Breach (op : Operator) (holdsTables requested provided : Bool) : Bool :=
  mustHoldPriceTables op && (!holdsTables || (requested && !provided))

/-- The conditions of sale (n.º 3): an item is required unless covered by trade secret. -/
structure SaleConditions where
  paymentTerms : Bool
  discountModalities : Bool
  discountTiers : Bool

/-- Source: DL 166/2013 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Conditions of sale reference payment terms, discount
modalities and tiers, each unless covered by trade secret (`secret*`). -/
def art4n3Compliant (c : SaleConditions) (secretPay secretMod secretTiers : Bool) : Bool :=
  (c.paymentTerms || secretPay) && (c.discountModalities || secretMod) && (c.discountTiers || secretTiers)

/-- Source: DL 166/2013 [corpo] art. 4 n.º 4 (vigor 1900-01-01). A clause on remuneration from suppliers for specific
services is valid only if written (otherwise null). n.º 1 (effective, proportional counterparts) is an input. -/
def remunerationClauseValid (written effectiveAndProportional : Bool) : Bool :=
  written && effectiveAndProportional

/-- Source: DL 166/2013 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Documents must be kept for three years. -/
def mustStillKeep (docDate today : Date) : Bool := decide (today ≤ addMonths docDate 36)

/-! ## Article 5: venda com prejuízo -/

/-- How a purchase discount/payment is documented (n.º 4). -/
inductive DocBasis
  | onInvoice
  /-- contract or price table in force at the transaction, determinable at issue -/
  | contractOrTable (inForce determinable : Bool)
  /-- credit or debit note issued on `issued`, `discriminated` = duly itemised -/
  | note (issued : Date) (discriminated : Bool)
  | undocumented

/-- Source: DL 166/2013 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Admissible documentation; notes only within three
months of the invoice date and duly itemised. -/
def documented (invoiceDate : Date) : DocBasis → Bool
  | .onInvoice => true
  | .contractOrTable f d => f && d
  | .note i d => d && decide (i ≤ addMonths invoiceDate 3)
  | .undocumented => false

/-- A purchase discount (n.º 3 a) or payment (n.º 3 b) per unit. -/
structure Rebate where
  amount : Cents
  isPayment : Bool
  /-- discount: identifiable as to product, quantity and period (n.º 3 a) -/
  identifiable : Bool
  /-- payment: previously negotiated and reduced to writing (n.º 3 b) -/
  negotiatedInWriting : Bool
  doc : DocBasis

/-- Source: DL 166/2013 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Whether a discount/payment is deducted (n.ºs 2-4). -/
def rebateCounts (invoiceDate : Date) (r : Rebate) : Bool :=
  (if r.isPayment then r.negotiatedInWriting else r.identifiable) && documented invoiceDate r.doc

def sumCounted (invoiceDate : Date) : List Rebate → Cents
  | [] => 0
  | r :: rs => (if rebateCounts invoiceDate r then r.amount else 0) + sumCounted invoiceDate rs

/-- Source: DL 166/2013 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Effective purchase price: invoice unit price net of
the qualifying discounts and payments. -/
def effectivePurchasePrice (unitPrice : Cents) (invoiceDate : Date) (rs : List Rebate) : Cents :=
  unitPrice - sumCounted invoiceDate rs

/-- A discount granted on the sale (n.ºs 5-6). -/
structure SaleDiscount where
  amount : Cents
  directAndExclusive : Bool
  deferred : Bool
  forLaterPurchaseOfSameProduct : Bool

/-- Source: DL 166/2013 [corpo] art. 5 n.º 6 (vigor 1900-01-01). Deferred discounts count only for later purchase of the
same product. -/
def saleDiscountCounts (d : SaleDiscount) : Bool :=
  d.directAndExclusive && (!d.deferred || d.forLaterPurchaseOfSameProduct)

def sumSaleDiscounts : List SaleDiscount → Cents
  | [] => 0
  | d :: ds => (if saleDiscountCounts d then d.amount else 0) + sumSaleDiscounts ds

/-- Source: DL 166/2013 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Selling price net of direct sale discounts. -/
def sellingPrice (listPrice : Cents) (ds : List SaleDiscount) : Cents := listPrice - sumSaleDiscounts ds

/-- Exceptions of art. 5 n.º 11 (first n.º 11). -/
structure Art5Exceptions where
  perishableThreatened : Bool
  commercialValueAffected : Bool
  /-- (c) new invoice unit price on replenishment, if any -/
  replenishmentPrice : Option Cents
  clearanceOrSale : Bool

/-- Source: DL 166/2013 [corpo] art. 5 n.º 11 (vigor 1900-01-01). (c): a lower replenishment price replaces the
effective purchase price. -/
def adjustedPurchasePrice (epp : Cents) (e : Art5Exceptions) : Cents :=
  match e.replenishmentPrice with
  | some p => if p < epp then p else epp
  | none => epp

/-- Source: DL 166/2013 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Sale floor: effective purchase price plus taxes and,
if applicable, transport charges. -/
def saleFloor (epp taxes transport : Cents) (transportApplies : Bool) (e : Art5Exceptions) : Cents :=
  adjustedPurchasePrice epp e + taxes + (if transportApplies then transport else 0)

/-- Source: DL 166/2013 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Sale at a loss prohibited, unless n.º 11 a), b), d). -/
def lossSaleProhibited (price epp taxes transport : Cents) (transportApplies : Bool) (e : Art5Exceptions) : Bool :=
  !(e.perishableThreatened || e.commercialValueAffected || e.clearanceOrSale) &&
    decide (price < saleFloor epp taxes transport transportApplies e)

/-- Raising the price never turns a lawful sale into a prohibited one. -/
theorem lossSale_mono (p p' epp t tr : Cents) (b : Bool) (e : Art5Exceptions) (h : p ≤ p')
    (hp : lossSaleProhibited p' epp t tr b e = true) : lossSaleProhibited p epp t tr b e = true := by
  unfold lossSaleProhibited at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨hp.1, ?_⟩
  have := hp.2
  unfold Cents at *; omega

/-- (c) is a substitution, not an exemption: below the replenishment price (plus taxes) the sale is still
prohibited when no other exception applies. -/
theorem replenishment_still_bounded (p epp t q : Cents) (hq : q < epp) (hp : p < q + t) :
    lossSaleProhibited p epp t 0 false ⟨false, false, some q, false⟩ = true := by
  simp [lossSaleProhibited, saleFloor, adjustedPurchasePrice, hq]; omega

/-- (c) can only lower the floor. -/
theorem replenishment_lowers_floor (epp t tr : Cents) (b : Bool) (e : Art5Exceptions) :
    saleFloor epp t tr b e ≤ saleFloor epp t tr b { e with replenishmentPrice := none } := by
  unfold saleFloor adjustedPurchasePrice
  cases e.replenishmentPrice with
  | none => simp
  | some q =>
    by_cases h : q < epp
    · simp only [h, if_true]; unfold Cents at *; omega
    · simp only [h, if_false]; unfold Cents at *; omega

/-- Source: DL 166/2013 [corpo] art. 5 n.º 7 (vigor 1900-01-01). A complaint is timely within 25 days of receipt. -/
def complaintTimely (receipt complaint : Date) : Bool :=
  decide (complaint.toDays ≤ receipt.toDays + 25)

/-- Source: DL 166/2013 [corpo] art. 5 n.º 7 (vigor 1900-01-01). Invoice deemed accepted in all its terms if not
complained of within 25 days. -/
def invoiceAccepted (receipt : Date) : Option Date → Bool
  | none => true
  | some c => !complaintTimely receipt c

/-- Source: DL 166/2013 [corpo] art. 5 n.º 9 (vigor 1900-01-01). Rectified invoices count only if issued within 20 days
of a timely complaint (n.º 8). -/
def rectificationConsidered (receipt complaint rectified : Date) : Bool :=
  complaintTimely receipt complaint && decide (rectified.toDays ≤ complaint.toDays + 20)

theorem rectification_latest (r c x : Date) (h : rectificationConsidered r c x = true) :
    x.toDays ≤ r.toDays + 45 := by
  simp [rectificationConsidered, complaintTimely] at h; omega

/-! ## Article 7: abusive practices -/

/-- Source: DL 166/2013 [corpo] art. 7 n.º 7 (vigor 1900-01-01). Month limit for credit/debit notes (n.º 1 d):
3, extendable for the listed goods, if justified and agreed, up to 6. -/
def noteLimitMonths (listedGoods justified mutualAgreement : Bool) (agreed : Nat) : Nat :=
  if listedGoods && justified && mutualAgreement then max 3 (min agreed 6) else 3

theorem noteLimit_bounds (g j a : Bool) (n : Nat) :
    3 ≤ noteLimitMonths g j a n ∧ noteLimitMonths g j a n ≤ 6 := by
  unfold noteLimitMonths; split <;> omega

/-- Source: DL 166/2013 [corpo] art. 7 n.º 1 d) (vigor 1900-01-01). Note issued beyond the limit after the invoice date. -/
def noteTooLate (invoiceDate issued : Date) (limitMonths : Nat) : Bool :=
  decide (addMonths invoiceDate limitMonths < issued)

theorem art5_note_counts_not_late_art7 (inv i : Date) (d : Bool)
    (h : documented inv (.note i d) = true) : noteTooLate inv i 3 = false := by
  simp [documented, noteTooLate] at *
  show ¬ (addMonths inv 3).key < i.key
  have := h.2; change i.key ≤ (addMonths inv 3).key at this; omega

/-- A note issued five months after the invoice, lawful under the n.º 7 extension, is not counted by art. 5. -/
theorem art7_extended_note_ignored_by_art5 :
    noteTooLate ⟨2024, 1, 10⟩ ⟨2024, 6, 10⟩ (noteLimitMonths true true true 6) = false ∧
    documented ⟨2024, 1, 10⟩ (.note ⟨2024, 6, 10⟩ true) = false := by decide

/-- Facts for art. 7 (judgment facts as inputs). -/
structure Art7Facts where
  preventsLowerPriceSale : Bool          -- n.º 1 a)
  exorbitantVsGeneralConditions : Bool   -- n.º 1 b), n.º 2
  unilateralPromotion : Bool             -- n.º 1 c) i)
  unilateralPromotionPayment : Bool      -- n.º 1 c) ii)
  counterpartForPromotion : Bool         -- n.º 1 d) promotions in course/past
  nonEffectiveCounterpart : Bool         -- n.º 1 d) not effective and proportional
  invoiceDate : Date
  noteIssued : Option Date               -- n.º 1 d) credit/debit note
  noteLimit : Nat                        -- from `noteLimitMonths`
  retroactiveChange : Bool               -- n.º 1 e)
  penalisesForceMajeure : Bool           -- n.º 1 f) (supplier proved the impediment)
  tradeSecretMisuse : Bool               -- n.º 1 g)
  retaliation : Bool                     -- n.º 1 h)
  deduction : Bool                       -- n.º 3
  deductionDiscriminated : Bool
  objectedInTime : Bool                  -- n.º 3 b) within 25 days, reasoned
  imposedEarlyPerformanceNoCompensation : Bool  -- n.º 4 a)
  imposedNonContractualDebits : Bool     -- n.º 4 b)
  payUnmetExpectations : Bool            -- n.º 5 a)
  payListing : Bool                      -- n.º 5 b)
  payConsumerComplaint : Bool            -- n.º 5 c)
  complaintDueToSupplier : Bool          -- n.º 5 c) exception proved by buyer
  payPostDeliveryLogistics : Bool        -- n.º 5 d)
  payStoreOpening : Bool                 -- n.º 5 e)
  payToStartRelationship : Bool          -- n.º 5 f)

/-- Source: DL 166/2013 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Undiscriminated deduction prohibited only if the other
party objects within 25 days. -/
def deductionProhibited (f : Art7Facts) : Bool :=
  f.deduction && !f.deductionDiscriminated && f.objectedInTime

/-- Source: DL 166/2013 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Prohibited practices of n.ºs 1, 3, 4 and 5. -/
def art7Prohibited (f : Art7Facts) : Bool :=
  f.preventsLowerPriceSale || f.exorbitantVsGeneralConditions || f.unilateralPromotion ||
  f.unilateralPromotionPayment || f.counterpartForPromotion || f.nonEffectiveCounterpart ||
  (match f.noteIssued with | some i => noteTooLate f.invoiceDate i f.noteLimit | none => false) ||
  f.retroactiveChange || f.penalisesForceMajeure || f.tradeSecretMisuse || f.retaliation ||
  deductionProhibited f ||
  f.imposedEarlyPerformanceNoCompensation || f.imposedNonContractualDebits ||
  f.payUnmetExpectations || f.payListing || (f.payConsumerComplaint && !f.complaintDueToSupplier) ||
  f.payPostDeliveryLogistics || f.payStoreOpening || f.payToStartRelationship

/-- Source: DL 166/2013 [corpo] art. 7 n.º 8 (vigor 1900-01-01). A clause violating art. 7 is null. -/
def art7ClauseValid (f : Art7Facts) : Bool := !art7Prohibited f

/-- n.º 3 reading: a discriminated deduction is never prohibited under n.º 3, nor one the other party lets pass. -/
theorem deduction_needs_both (f : Art7Facts) (h : deductionProhibited f = true) :
    f.deductionDiscriminated = false ∧ f.objectedInTime = true := by
  simp [deductionProhibited] at h; exact ⟨h.1.2, h.2⟩

/-! ## Article 7-B: agri-food -/

/-- Source: DL 166/2013 [corpo] art. 7-B a) (vigor 1900-01-01). Perishable: unfit for sale within at most 30 days of
harvest, production or processing. -/
def perishable (daysUntilUnfit : Nat) : Bool := decide (daysUntilUnfit ≤ 30)

/-- Source: DL 166/2013 [corpo] art. 7-B a) (vigor 1900-01-01). Cancellation of perishable orders notified less than
30 days before the scheduled delivery. -/
def lateCancellation (daysUntilUnfit : Nat) (notice delivery : Date) : Bool :=
  perishable daysUntilUnfit && decide (delivery.toDays < notice.toDays + 30)

/-- Facts for art. 7-B b) to e). -/
structure Art7BFacts where
  unilateralChange : Bool        -- b), per art. 7-C (input)
  payNotRelatedToSale : Bool     -- c) i)
  payForLossAtBuyer : Bool       -- c) ii)
  lossDueToSupplier : Bool       -- c) ii) exception, proved by buyer
  rejectionOrReturn : Bool       -- d)
  supplierFaultProved : Bool     -- d) proved by buyer
  refusedWrittenConfirmation : Bool  -- e)
  requestedBySupplier : Bool
  coopOrPOMember : Bool          -- e) exception: cooperative / producer organisation and its members
  statutesSimilarEffect : Bool

/-- Source: DL 166/2013 [corpo] art. 7-B (vigor 1900-01-01). Prohibited agri-food buyer practices. -/
def art7BProhibited (cancellationLate : Bool) (f : Art7BFacts) : Bool :=
  cancellationLate || f.unilateralChange || f.payNotRelatedToSale ||
  (f.payForLossAtBuyer && !f.lossDueToSupplier) ||
  (f.rejectionOrReturn && !f.supplierFaultProved) ||
  (f.refusedWrittenConfirmation && f.requestedBySupplier && !(f.coopOrPOMember && f.statutesSimilarEffect))

/-- Notice exactly 30 days ahead is lawful; 29 days is not (for perishables). -/
theorem cancellation_boundary :
    lateCancellation 10 ⟨2025, 3, 1⟩ ⟨2025, 3, 31⟩ = false ∧
    lateCancellation 10 ⟨2025, 3, 2⟩ ⟨2025, 3, 31⟩ = true ∧
    lateCancellation 31 ⟨2025, 3, 30⟩ ⟨2025, 3, 31⟩ = false := by decide

/-! ## Article 8: interim measures -/

/-- Source: DL 166/2013 [corpo] art. 8 n.º 3 (vigor 1900-01-01). The provisional measure (and the art. 11 sanction)
lapses unless the hearing is promoted within 5 days and the conversion decided within 10 days of the hearing (n.º 2). -/
def provisionalLapses (applied : Date) (promoted held decided : Option Date) : Bool :=
  match promoted, held, decided with
  | some p, some h, some d =>
      !(decide (p.toDays ≤ applied.toDays + 5) && decide (d.toDays ≤ h.toDays + 10))
  | _, _, _ => true

/-- The text bounds the promotion, not the holding, of the hearing: a non-lapsed measure can last any number of days. -/
theorem provisional_no_hard_bound (applied held : Date) :
    provisionalLapses applied (some applied) (some held) (some held) = false := by
  simp [provisionalLapses]

/-- Source: DL 166/2013 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Maximum duration of the definitive measure: 90 days,
once renewable for an equal period. -/
def definitiveMaxDays (renewed : Bool) : Nat := if renewed then 180 else 90

/-- Source: DL 166/2013 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Accusation to be notified within 180 days of `start`
(start not stated in the text). -/
def accusationTimely (start notified : Date) : Bool := decide (notified.toDays ≤ start.toDays + 180)

/-! ## Article 10: coimas -/

inductive Severity | muitoGrave | grave deriving DecidableEq, Repr
inductive Agent | singular | micro | small | medium | large deriving DecidableEq, Repr

/-- Source: DL 166/2013 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Coima frames (min, max) in cents; n.º 2 for graves. -/
def coimaFrame : Severity → Agent → Cents × Cents
  | .muitoGrave, .singular => (75000, 2000000)
  | .muitoGrave, .micro => (250000, 5000000)
  | .muitoGrave, .small => (300000, 15000000)
  | .muitoGrave, .medium => (400000, 45000000)
  | .muitoGrave, .large => (500000, 250000000)
  | .grave, .singular => (25000, 750000)
  | .grave, .micro => (50000, 1000000)
  | .grave, .small => (75000, 2500000)
  | .grave, .medium => (100000, 10000000)
  | .grave, .large => (250000, 50000000)

/-- Source: DL 166/2013 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Admissible coima. -/
def coimaAdmissible (s : Severity) (a : Agent) (c : Cents) : Bool :=
  decide ((coimaFrame s a).1 ≤ c ∧ c ≤ (coimaFrame s a).2)

def agentRank : Agent → Nat
  | .singular => 0 | .micro => 1 | .small => 2 | .medium => 3 | .large => 4

/-- Frames are non-empty, increasing with agent size, and muito grave dominates grave for every agent. -/
theorem coima_frames_monotone :
    (∀ s a, (coimaFrame s a).1 ≤ (coimaFrame s a).2) ∧
    (∀ s a b, agentRank a ≤ agentRank b →
      (coimaFrame s a).1 ≤ (coimaFrame s b).1 ∧ (coimaFrame s a).2 ≤ (coimaFrame s b).2) ∧
    (∀ a, (coimaFrame .grave a).1 ≤ (coimaFrame .muitoGrave a).1 ∧
      (coimaFrame .grave a).2 ≤ (coimaFrame .muitoGrave a).2) := by
  refine ⟨?_, ?_, ?_⟩
  · intro s a; cases s <;> cases a <;> decide
  · intro s a b; cases s <;> cases a <;> cases b <;> decide
  · intro a; cases a <;> decide

/-! ## Article 11: sanção pecuniária compulsória -/

def sumL : List Cents → Cents
  | [] => 0
  | x :: xs => x + sumL xs

def nondecreasing : List Cents → Bool
  | x :: y :: rest => decide (x ≤ y) && nondecreasing (y :: rest)
  | _ => true

/-- Source: DL 166/2013 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Daily amount between 2 000 and 50 000 EUR. -/
def dailyOk (a : Cents) : Bool := decide (200000 ≤ a ∧ a ≤ 5000000)

/-- Source: DL 166/2013 [corpo] art. 11 n.º 4 (vigor 1900-01-01). A schedule of daily amounts (one per day of
non-compliance after the deadline, n.º 2): each within n.º 3, non-decreasing, at most 30 days and 1 500 000 EUR. -/
def spsValid (days : List Cents) : Bool :=
  days.all dailyOk && nondecreasing days && decide (days.length ≤ 30) && decide (sumL days ≤ 150000000)

theorem sumL_le (days : List Cents) (h : ∀ x ∈ days, x ≤ 5000000) :
    sumL days ≤ 5000000 * days.length := by
  induction days with
  | nil => simp [sumL]
  | cons x xs ih =>
    have hx := h x (by simp)
    have := ih (fun y hy => h y (by simp [hy]))
    simp only [sumL, List.length_cons]; unfold Cents at *; push_cast; omega

/-- n.º 4 b) is implied by n.º 3 and n.º 4 a): 30 × 50 000 EUR = 1 500 000 EUR. -/
theorem sps_amount_cap_redundant (days : List Cents) (h1 : days.all dailyOk = true)
    (h2 : days.length ≤ 30) : sumL days ≤ 150000000 := by
  have : ∀ x ∈ days, x ≤ 5000000 := by
    intro x hx
    have := List.all_eq_true.mp h1 x hx
    simp [dailyOk] at this; unfold Cents at *; omega
  have h3 := sumL_le days this
  have h4 : (days.length : Int) ≤ 30 := by exact_mod_cast h2
  unfold Cents at *; omega

/-! ## Article 17: existing supply contracts -/

/-- Source: DL 166/2013 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Deadline for revising existing supply contracts:
12 months after entry into force. -/
def revisionDeadline : Date := addMonths entryIntoForce 12

/-- Source: DL 166/2013 [corpo] art. 17 n.º 1 (vigor 1900-01-01). An existing contract ceases unless revised and made
compatible by the deadline. -/
def existingContractCeases (revisedOn : Option Date) : Bool :=
  match revisedOn with
  | some r => !decide (r ≤ revisionDeadline)
  | none => true

/-- Source: DL 166/2013 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Non-conforming clauses of new contracts are null. -/
def newClauseValid (conforms : Bool) : Bool := conforms

theorem revision_deadline_date : revisionDeadline = ⟨2015, 2, 25⟩ := by decide +kernel

/-! ## Article 18: evaluation -/

/-- Source: DL 166/2013 [corpo] art. 18 n.º 1 (vigor 1900-01-01). k-th DGAE report (k = 0 first): end of the second
year from entry into force, then every two years. -/
def reportDue (k : Nat) : Date := addMonths entryIntoForce (24 * (k + 1))

/-- Source: DL 166/2013 [corpo] art. 18 n.º 3 (vigor 1900-01-01). ASAE sends data on year `y - 1` by 15 February of
year `y`. -/
def asaeDataDeadline (y : Nat) : Date := ⟨y, 2, 15⟩

theorem first_reports : reportDue 0 = ⟨2016, 2, 25⟩ ∧ reportDue 1 = ⟨2018, 2, 25⟩ := by decide +kernel

end Law.Acts.DL_166_2013.P007
