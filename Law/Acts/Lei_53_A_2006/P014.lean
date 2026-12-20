import Law.Common

/-!
# Lei 53-A/2006 (Orçamento do Estado para 2007): RGIT amendments, legislative authorizations,
# regularization of liabilities, State borrowing limits, EU-fund advances, health-price measures,
# IRS relief for taxpayers with disabilities

## Articles formalized
* 95: the 2007 wording of RGIT (Lei 15/2001) arts. 26 n.º 3 (minimum coima 30 € / 15 € when reduced), 28 n.º 2
  (forfeiture of the cash above 150 000 €), 52 b) (competence split at 25 000 € of missing tax), 70 n.º 1
  (10-day defence term), 75 n.ºs 1-3 (early payment: legal minimum, half costs, loss without regularization),
  78 n.ºs 1, 2, 4 (voluntary payment: 75 % with the minimum as floor, 15 days, loss without regularization),
  105 n.º 4 (punishability: more than 90 days, unpaid 30 days after notification), 108 n.ºs 6-7 (cash declaration
  duty at ≥ 10 000 € per person and trip; when an incorrect declaration counts as a breach).
* 98: authorization on aggressive tax planning (n.º 2 b) who is bound, f) coima ceiling 100 000 € per breach).
* 105: authorization on the CDO statute (180 days from entry into force; c) 3-year mandate; i) quota exemption).
* 109: regularization of past liabilities (item caps i), j), l), m), o), p); dates of g) and n); the shared 610 M€
  limit of art. 119 n.º 2).
* 110: 50 235 000 € ceiling on leasing instalments.
* 111: EU-fund advances (800 M€ / 350 M€, compensation, 200 M€ FSE, regularization by end 2008 / end 2010).
* 116: use of chapter-60 balances (rubrics, 2007-12-31 obligation, 2008-02-15 payment and account closure).
* 119: net borrowing 7 404,3 M€, of which the arts. 108-109 operations at most 610 M€.
* 120: gross issuance ceiling a) + b) + c), the n.º 2 exclusion, 50-year maximum term.
* 121: currency exposure ≤ 10 % of direct debt.  122: floating debt ≤ 12 000 M€.
* 128: report due 2007-01-31.  132: authorization until 2007-06-30.
* 137: Carbon Fund transfers (19,1 M€ assets, abated by the excess of b) + c) over 58,9 M€).
* 143: data-interconnection authorization (180 days; categories; n.º 4 limits).
* 147: 6 % PVP cut and maximum distribution margins (6,87 % / 18,25 % of PVP net of VAT).
* 149: 0 % growth of SNS convention spending versus 2006.  151: maximum prices of SNS purchases.
* 152: 1,5 % cosmetics levy in 2007.  153: 0,4 % medicine-marketing levy kept.
* 161: IRS categories A, B, H of taxpayers with disabilities counted at 80 % (2007) / 90 % (2008), the excluded
  part capped at 5 000 € / 2 500 € per category.

## Modelling choices and readings
* Money in cents (`Cents`), percentages in milli-percent; percentage products are exact in units of 10⁻⁵ cent
  ("u5"). Entry into force (art. 163): 2007-01-01. Day periods are counted in calendar days with `Date.addDays`
  (the RGIT/CPPT counting rules are not read here).
* 95 / RGIT 78 n.º 1: "montante mínimo respectivo" is the minimum of the coima frame, an input. 75 n.º 1 halves the
  costs; the rounding of an odd cent is not regulated, so the halved costs are kept exact in half-cents.
* 95 / RGIT 52 b): arts. 114, 118, 119, 126 appear in both lists; the 25 000 € test decides them
  (`art116_always_local`, `art114_split`).
* 95 / RGIT 28 n.º 2 vs 108 n.º 6: an intentional breach of the cash declaration duty between 10 000 € and
  150 000 € carries no forfeiture (`no_forfeiture_band`); forfeiture takes only the excess, so the amount kept is
  continuous at the threshold (`kept_after_forfeiture`). Policy choice, not a finding.
* 95 / RGIT 105 n.º 4 b): read literally, b) presupposes a "prestação comunicada ... através da correspondente
  declaração". Reading A: a) and b) are cumulative for every case, so an undeclared withheld amount never meets
  b). Reading B: b) applies only when the amount was declared. See Findings.
* 98, 105, 132, 143: the authorizations are formalized by their computable limits (terms, ceilings, conditions);
  the remaining "sentido e extensão" items are qualitative. 105 g) ("reforço da maioria") gives no number.
  143 n.º 5 (180 days) is counted from the entry into force of the law.
* 109: each capped item is checked against its own cap and the sum of arts. 108 + 109 operations against 610 M€;
  the capped items together total 175,6 M€ (`capped_items_below_global`). Art. 108 is read (DB) only for the fact
  that it is subject to the same art. 119 n.º 2 limit.
* 111 n.º 3 "compensação entre si" is read as: with the authorization, room unused under one limit covers excess
  under the other, so only the 1 150 M€ sum binds (`compensation_widens`).
* 137 n.º 2: the abatement can at most reduce a) to zero (`carbonFund_total_bound`: total ≤ max(78 M€, b + c)).
* 151: "fixar os preços máximos, em valor inferior a 6% em relação aos preços praticados em 2006" is read as "at
  least 6 % below the 2006 price" (reading A). Reading B ("less than 6 % below") gives disjoint outcomes
  (`price151_readings_disjoint`). Noted, not a finding: the article's saving purpose makes A the natural reading.
* 161: the 25 000 € line is where the cap starts to bind in both years (`cap161_binds_iff_2007`, `_2008`); the
  2008 taxable base is never below the 2007 one (`relief161_phases_out`).
* 152 is limited to 2007 by its own text but carries a computable rate, so it is formalized.

## Findings
* `undeclared_escapes_readingA`, `withholding_readings_differ`: depends on the reading. In the art.
  95 wording, RGIT art. 105 n.º 4 b) is about «A prestação comunicada à administração tributária
  através da correspondente declaração» that is not paid «no prazo de 30 dias após notificação para
  o efeito».
  - reading A, b) is a condition for every case, together with a): whoever withholds and neither
    pays nor declares is never punishable under art. 105, while whoever declares and does not pay
    after the notification is;
  - reading B, b) is a condition only for the declared amounts: whoever does not declare is
    punishable under a) alone, once the 90 days have passed. No defect.

## Left out
95: RGIT 41 n.º 3, 47 n.º 1, 73 n.ºs 1, 4, 5 (procedure, no decidable quantity), 109 n.º 2 p), q) and 110 n.º 2
(new conduct descriptions; the coima they carry is in parts of the RGIT not reproduced here), the coima amount of
108 n.º 6 ("a mesma coima"). 98 n.º 2 a), c)-e), g), 105 n.º 2 a), b), d)-h), 109 b)-f), h), 143 n.ºs 1-2,
147 n.ºs 2 and 4, 149 n.º 2 (price mechanism), 120 n.º 1 b) valuation rules beyond the inputs.
-/

namespace Law.Acts.Lei_53_A_2006.P014

open Law

/-- Source: Lei 53-A/2006 [decreto] art. 163 (vigor 1900-01-01). Entry into force on 1 January 2007. -/
def entryIntoForce : Date := ⟨2007, 1, 1⟩

/-! ## Art. 95 — RGIT as amended -/

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 26 n.º 3: minimum coima 30 €, 15 € in case
of reduction. -/
def minCoima (reduced : Bool) : Cents := if reduced then 1500 else 3000

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 28 n.º 2: threshold above which the cash
is forfeited (150 000 €). -/
def forfeitureThreshold : Cents := 15000000

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 28 n.º 2: accessory forfeiture of the cash
exceeding 150 000 € for an intentional art. 108 n.º 6 breach. -/
def forfeiture (breach108n6 dolo : Bool) (amount : Cents) : Cents :=
  if breach108n6 && dolo && decide (amount > forfeitureThreshold) then amount - forfeitureThreshold else 0

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 108 n.º 6: declaration threshold
(10 000 € per person and trip). -/
def cashThreshold : Cents := 1000000

structure CashCrossing where
  crossingBorder : Bool       -- entry into or exit from the national territory
  amount : Cents              -- carried by the person, per trip
  declared : Bool
  infoCorrectComplete : Bool
  suppliableAtControl : Bool  -- the errors can be (ordered to be) supplied at the control
  nonCulpable : Bool          -- the inaccuracies or omissions are not culpable

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 108 n.º 6: the declaration duty. -/
def mustDeclare (c : CashCrossing) : Bool := c.crossingBorder && decide (cashThreshold ≤ c.amount)

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 108 n.ºs 6-7: the duty is breached when no
declaration is made, or the form is incorrect/incomplete, unless suppliable at the control and not culpable. -/
def dutyBreached (c : CashCrossing) : Bool :=
  mustDeclare c &&
    (!c.declared || (!c.infoCorrectComplete && !(c.suppliableAtControl && c.nonCulpable)))

theorem no_forfeiture_band (amount : Int) (h : amount ≤ forfeitureThreshold) (b d : Bool) :
    forfeiture b d amount = 0 := by
  unfold forfeiture
  have : decide (amount > forfeitureThreshold) = false := by simp; omega
  simp [this]

theorem kept_after_forfeiture (amount : Int) (h : amount > forfeitureThreshold) :
    amount - forfeiture true true amount = forfeitureThreshold := by
  unfold forfeiture
  have : decide (amount > forfeitureThreshold) = true := by simp; omega
  simp [this]
  omega

/-- Forfeiture can only hit a crossing that was subject to the declaration duty. -/
theorem forfeiture_implies_duty (c : CashCrossing) (hb : c.crossingBorder = true)
    (h : forfeiture true true c.amount ≠ 0) : mustDeclare c = true := by
  unfold forfeiture at h
  unfold mustDeclare
  by_cases hc : c.amount > forfeitureThreshold
  · simp [hb]; unfold cashThreshold; unfold forfeitureThreshold at hc; unfold Cents at *; omega
  · simp [hc] at h

inductive Authority | localHead | financeDirector | none
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 52 b): competence to apply the coima of
RGIT article `art` (or an autonomous contra-ordenação), given the missing tax. -/
def competent52 (art : Nat) (autonomous : Bool) (taxMissing : Cents) : Authority :=
  if (art = 114 ∨ art = 118 ∨ art = 119 ∨ art = 126) ∧ taxMissing > 2500000 then .financeDirector
  else if art = 113 ∨ art = 115 ∨ art = 127 ∨ art = 128 then .financeDirector
  else if art = 114 ∨ (116 ≤ art ∧ art ≤ 126) ∨ autonomous = true then .localHead
  else .none

theorem art116_always_local (t : Int) : competent52 116 false t = .localHead := by
  simp [competent52]

theorem art114_split (t : Int) :
    competent52 114 false t = (if t > 2500000 then .financeDirector else .localHead) := by
  by_cases h : t > 2500000 <;> simp [competent52, h]

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 70 n.º 1: last day of the 10-day defence
term (also the term for early payment under art. 75). -/
def defenceDeadline (notified : Date) : Date := notified.addDays 10

/-- Result of a payment: coima due (u5) and costs due (half-cents). -/
structure Payment where
  coimaU5 : Int
  costsHalfCents : Int
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 75 n.ºs 1 and 3: payment within the defence
term reduces the coima to the legal minimum and halves the costs, unless the tax situation is not regularized in
time, in which case the coima is fixed (`fixedCoima`) and the costs are full. -/
def earlyPayment (legalMin fixedCoima costs : Cents) (paidInDefenceTerm regularized : Bool) : Payment :=
  if paidInDefenceTerm && regularized then ⟨legalMin * 100000, costs⟩ else ⟨fixedCoima * 100000, 2 * costs⟩

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 78 n.ºs 1, 2, 4: voluntary payment within
15 days of notification of the fixed coima reduces it to 75 %, never below the minimum, costs unaffected; without
regularization by the decision the reduction is lost. -/
def voluntaryPayment (minimum fixedCoima costs : Cents) (paidWithin15 regularized : Bool) : Payment :=
  if paidWithin15 && regularized then ⟨max (scaled fixedCoima 75000) (minimum * 100000), 2 * costs⟩
  else ⟨fixedCoima * 100000, 2 * costs⟩

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 78 n.º 2: last day for voluntary payment. -/
def voluntaryDeadline (notified : Date) : Date := notified.addDays 15

/-- Early payment never costs more coima than voluntary payment. -/
theorem early_never_worse (m f c : Int) :
    (earlyPayment m f c true true).coimaU5 ≤ (voluntaryPayment m f c true true).coimaU5 := by
  simp [earlyPayment, voluntaryPayment]
  omega

/-- The voluntary-payment reduction never raises the coima above the fixed one. -/
theorem voluntary_le_fixed (m f c : Int) (hf : m ≤ f) (h0 : 0 ≤ f) (b r : Bool) :
    (voluntaryPayment m f c b r).coimaU5 ≤ f * 100000 := by
  unfold voluntaryPayment scaled
  cases b <;> cases r <;> simp <;> omega

structure Withholding where
  legalDeadline : Date
  declared : Bool               -- communicated through the corresponding declaration
  notified : Option Date        -- notification to pay (tax + interest + coima)
  paidWithin30 : Bool

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 105 n.º 4 a): more than 90 days elapsed. -/
def cond105a (w : Withholding) (today : Date) : Bool := decide (w.legalDeadline.addDays 90 < today)

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 105 n.º 4 b): the declared amount is unpaid
30 days after notification. -/
def cond105b (w : Withholding) (today : Date) : Bool :=
  w.declared && match w.notified with
    | some n => decide (n.addDays 30 < today) && !w.paidWithin30
    | none => false

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 105 n.º 4, reading A: a) and b) cumulative
in every case. -/
def punishable105A (w : Withholding) (today : Date) : Bool := cond105a w today && cond105b w today

/-- Source: Lei 53-A/2006 [decreto] art. 95 (vigor 1900-01-01). RGIT art. 105 n.º 4, reading B: b) applies only to a
declared amount. -/
def punishable105B (w : Withholding) (today : Date) : Bool :=
  cond105a w today && (!w.declared || cond105b w today)

/-- Finding that depends on the reading: if b) is a condition for every case (reading A), an
undeclared withholding is never punishable. No defect if it is a condition only for declared amounts
(B). -/
theorem undeclared_escapes_readingA (w : Withholding) (today : Date) (h : w.declared = false) :
    punishable105A w today = false := by
  simp [punishable105A, cond105b, h]

/-- The two readings on one case: the undeclared withholding is punishable only under reading B, and
the declared and notified one already under reading A. -/
theorem withholding_readings_differ :
    let undeclared : Withholding := ⟨⟨2007, 2, 15⟩, false, none, false⟩
    let declared : Withholding := ⟨⟨2007, 2, 15⟩, true, some ⟨2007, 6, 1⟩, false⟩
    punishable105A undeclared ⟨2008, 1, 1⟩ = false ∧ punishable105B undeclared ⟨2008, 1, 1⟩ = true ∧
    punishable105A declared ⟨2008, 1, 1⟩ = true := by decide +kernel

/-! ## Art. 98 — aggressive tax planning authorization -/

/-- Source: Lei 53-A/2006 [decreto] art. 98 n.º 2 f) (vigor 1900-01-01). Maximum coima per breach: 100 000 €. -/
def planningCoimaCap : Cents := 10000000

/-- Source: Lei 53-A/2006 [decreto] art. 98 n.º 2 f) (vigor 1900-01-01). A coima frame of the authorized decree is
within the authorization. -/
def planningCoimaWithin (maxPerBreach : Cents) : Bool := decide (maxPerBreach ≤ planningCoimaCap)

/-- Source: Lei 53-A/2006 [decreto] art. 98 n.º 2 b) (vigor 1900-01-01). Who may be bound: tax advisers always;
users when the scheme is not promoted by such an entity or the entity is not established in Portugal. -/
def boundByInformationDuty (isAdviser promotedByAdviser adviserInPortugal : Bool) : Bool :=
  isAdviser || !promotedByAdviser || !adviserInPortugal

/-! ## Art. 105 — CDO statute authorization -/

/-- Source: Lei 53-A/2006 [decreto] art. 105 n.º 1 (vigor 1900-01-01). Last day of the 180-day authorization. -/
def cdoDeadline : Date := entryIntoForce.addDays 180

theorem cdoDeadline_eq : cdoDeadline = ⟨2007, 6, 30⟩ := by decide +kernel

/-- Source: Lei 53-A/2006 [decreto] art. 105 n.º 2 c) (vigor 1900-01-01). Mandate of the CDO bodies and president. -/
def cdoMandateYears : Nat := 3

/-- Source: Lei 53-A/2006 [decreto] art. 105 n.º 2 i) (vigor 1900-01-01). Quota exemption on retirement only for
those who no longer practise. -/
def cdoQuotaExempt (retired stillPractising : Bool) : Bool := retired && !stillPractising

/-- Source: Lei 53-A/2006 [decreto] art. 105 n.º 1 (vigor 1900-01-01). The decree is within the authorization. -/
def cdoDecreeTimely (approved : Date) : Bool :=
  decide (entryIntoForce ≤ approved) && decide (approved ≤ cdoDeadline)

/-! ## Art. 109 / 119 — regularization of liabilities and borrowing -/

inductive Item109 | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 109 (vigor 1900-01-01). Item caps (i) 1 M€, j) 14,85 M€, l) 9,15 M€,
m) 95 M€, o) 5,7 M€, p) 49,9 M€); `none` = no item cap. -/
def itemCap : Item109 → Option Cents
  | .i => some 100000000
  | .j => some 1485000000
  | .l => some 915000000
  | .m => some 9500000000
  | .o => some 570000000
  | .p => some 4990000000
  | _ => none

/-- Source: Lei 53-A/2006 [decreto] art. 119 n.º 2 (vigor 1900-01-01). Limit of the arts. 108 and 109 operations. -/
def ops108_109Limit : Cents := 61000000000

/-- Source: Lei 53-A/2006 [decreto] art. 119 n.º 1 (vigor 1900-01-01). Maximum increase of net direct debt. -/
def netBorrowingLimit : Cents := 740430000000

/-- Source: Lei 53-A/2006 [decreto] art. 109 g), n) (vigor 1900-01-01). Date conditions: g) period up to
2004-12-31, n) liabilities contracted up to 2006-12-31 (`refDate`); other items unrestricted by date. -/
def itemDateOk (it : Item109) (refDate : Date) : Bool :=
  match it with
  | .g => decide (refDate ≤ ⟨2004, 12, 31⟩)
  | .n => decide (refDate ≤ ⟨2006, 12, 31⟩)
  | _ => true

/-- Source: Lei 53-A/2006 [decreto] art. 109 (vigor 1900-01-01). A set of regularizations (item, amount, reference
date) together with the art. 108 operations respects the item caps, dates and the art. 119 n.º 2 limit. -/
def regularizationsAllowed (regs : List (Item109 × Cents × Date)) (ops108 : Cents) : Bool :=
  regs.all (fun r => decide (0 ≤ r.2.1) && itemDateOk r.1 r.2.2 &&
    match itemCap r.1 with | some c => decide (r.2.1 ≤ c) | none => true) &&
  decide (ops108 + (regs.map (fun r => r.2.1)).foldl (· + ·) 0 ≤ ops108_109Limit)

theorem capped_items_below_global :
    100000000 + 1485000000 + 915000000 + 9500000000 + 570000000 + 4990000000 < ops108_109Limit := by
  decide

/-- Source: Lei 53-A/2006 [decreto] art. 119 (vigor 1900-01-01). Borrowing within the global limit, the arts. 108-109
operations within their sub-limit, which counts towards the global one. -/
def borrowingWithin (otherNeeds ops108_109 : Cents) : Bool :=
  decide (ops108_109 ≤ ops108_109Limit) && decide (otherNeeds + ops108_109 ≤ netBorrowingLimit)

theorem sublimit_inside_global : ops108_109Limit < netBorrowingLimit := by decide

/-! ## Art. 110 — leasing instalments -/

/-- Source: Lei 53-A/2006 [decreto] art. 110 (vigor 1900-01-01). Instalments of public-investment leases within
50 235 000 €. -/
def leasingWithin (instalments : Cents) : Bool := decide (instalments ≤ 5023500000)

/-! ## Art. 111 — advances of EU funds -/

/-- Source: Lei 53-A/2006 [decreto] art. 111 n.º 2 a) (vigor 1900-01-01). FEDER / initiatives / Cohesion limit. -/
def federLimit : Cents := 80000000000
/-- Source: Lei 53-A/2006 [decreto] art. 111 n.º 2 b) (vigor 1900-01-01). FEOGA-O / FEADER / IFOP / FEP limit. -/
def feogaLimit : Cents := 35000000000

/-- Source: Lei 53-A/2006 [decreto] art. 111 n.ºs 2-4 (vigor 1900-01-01). Outstanding advances (including those made
up to 2006) within the limits at a given moment; with the n.º 3 authorization the limits compensate. -/
def advancesWithin (feder feoga : Cents) (compensationAuthorized : Bool) : Bool :=
  if compensationAuthorized then decide (feder + feoga ≤ federLimit + feogaLimit)
  else decide (feder ≤ federLimit) && decide (feoga ≤ feogaLimit)

theorem compensation_widens (x y : Int) (h : advancesWithin x y false = true) :
    advancesWithin x y true = true := by
  simp [advancesWithin, federLimit, feogaLimit] at *
  unfold Cents at *
  omega

/-- Source: Lei 53-A/2006 [decreto] art. 111 n.ºs 1, 5, 6, 7 (vigor 1900-01-01). Regularization deadlines: QCA III /
QREN operations by end 2008; FSE advances through the social-security budget (≤ 200 M€) by end 2010. -/
def advancesRegularizationOk (qcaQrenSettled fseSettled : Date) (fseAdvance : Cents) : Bool :=
  decide (qcaQrenSettled ≤ ⟨2008, 12, 31⟩) && decide (fseAdvance ≤ 20000000000) &&
  decide (fseSettled ≤ ⟨2010, 12, 31⟩)

/-! ## Art. 116 — chapter-60 balances -/

inductive Rubric | currentTransfers | subsidies | financialAssets | otherCurrent | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 116 n.ºs 1-2 (vigor 1900-01-01). A 2007 chapter-60 balance may pay an expense
if the rubric is listed, the obligation arose by 2007-12-31 with a known/estimable amount, and payment (and the
special account) ends by 2008-02-15. -/
def balanceUseAllowed (r : Rubric) (chapter60 : Bool) (obligation payment : Date) (knownOrEstimable : Bool) :
    Bool :=
  r != .other && chapter60 && decide (obligation ≤ ⟨2007, 12, 31⟩) && knownOrEstimable &&
  decide (payment ≤ ⟨2008, 2, 15⟩)

/-! ## Art. 120-122 — financing conditions -/

/-- Source: Lei 53-A/2006 [decreto] art. 120 n.ºs 1-2 (vigor 1900-01-01). Ceiling on net issuance: art. 119 limit +
amortizations of the year (minus those made by the FRDP with privatization receipts) + other debt reductions. -/
def issuanceCeiling (amortizations frdpPrivatization otherReductions : Cents) : Cents :=
  netBorrowingLimit + (amortizations - frdpPrivatization) + otherReductions

/-- Source: Lei 53-A/2006 [decreto] art. 120 n.ºs 1, 3 (vigor 1900-01-01). An issuance programme is authorized. -/
def issuanceAllowed (netProceeds amortizations frdpPrivatization otherReductions : Cents) (termYears : Nat) : Bool :=
  decide (netProceeds ≤ issuanceCeiling amortizations frdpPrivatization otherReductions) && decide (termYears ≤ 50)

/-- Source: Lei 53-A/2006 [decreto] art. 121 (vigor 1900-01-01). Unhedged non-euro exposure ≤ 10 % of direct debt. -/
def fxExposureWithin (unhedgedExposure directDebt : Cents) : Bool :=
  decide (unhedgedExposure * 100 ≤ directDebt * 10)

/-- Source: Lei 53-A/2006 [decreto] art. 122 (vigor 1900-01-01). Outstanding floating debt ≤ 12 000 M€. -/
def floatingDebtWithin (outstanding : Cents) : Bool := decide (outstanding ≤ 1200000000000)

/-! ## Art. 128, 132, 143 — dated duties and authorizations -/

/-- Source: Lei 53-A/2006 [decreto] art. 128 n.º 1 (vigor 1900-01-01). Fraud-report delivered to the AR on time. -/
def fraudReportOnTime (delivered : Date) : Bool := decide (delivered ≤ ⟨2007, 1, 31⟩)

/-- Source: Lei 53-A/2006 [decreto] art. 132 (vigor 1900-01-01). Decree on Lei 30/2003 within the authorization. -/
def audiovisualDecreeTimely (approved : Date) : Bool := decide (approved ≤ ⟨2007, 6, 30⟩)

inductive DataCategory
  | identification | nationalityResidence | socialBenefits | publicEmployment | income | registeredAssets
  | ancillaryObligations | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 143 n.ºs 3-5 (vigor 1900-01-01). The authorized decree is within the
authorization: approved within 180 days, only listed categories, and access tied to a concrete verification need,
justified by the head of service by prior despacho. -/
def interconnectionAllowed (approved : Date) (cats : List DataCategory)
    (concreteNeed justifiedByHead priorDespacho : Bool) : Bool :=
  decide (approved ≤ entryIntoForce.addDays 180) && cats.all (· != .other) &&
  concreteNeed && justifiedByHead && priorDespacho

/-! ## Art. 137 — Portuguese Carbon Fund -/

/-- Source: Lei 53-A/2006 [decreto] art. 137 n.ºs 1-2 (vigor 1900-01-01). Assets transferred under a): up to 19,1 M€,
abated by the excess of b) + c) over 58,9 M€ (never below zero). -/
def carbonAssets (assets fuelRevenue lampRevenue : Cents) : Cents :=
  let excess := max 0 (fuelRevenue + lampRevenue - 5890000000)
  max 0 (min assets 1910000000 - excess)

/-- Source: Lei 53-A/2006 [decreto] art. 137 (vigor 1900-01-01). Total transferred to the Fund. -/
def carbonTotal (assets fuelRevenue lampRevenue : Cents) : Cents :=
  carbonAssets assets fuelRevenue lampRevenue + fuelRevenue + lampRevenue

theorem carbonFund_total_bound (a b c : Int) :
    carbonTotal a b c ≤ max 7800000000 (b + c) := by
  simp only [carbonTotal, carbonAssets]
  unfold Cents at *
  omega

/-! ## Art. 147, 149, 151-153 — health prices and levies -/

/-- Source: Lei 53-A/2006 [decreto] art. 147 n.º 1 (vigor 1900-01-01). PVP after the 6 % cut (u5). -/
def reducedPvp (pvp : Cents) : Int := scaled pvp 94000

/-- Source: Lei 53-A/2006 [decreto] art. 147 n.º 3 (vigor 1900-01-01). Margins within 6,87 % (wholesaler) and
18,25 % (pharmacy) of the PVP net of VAT. -/
def marginsWithin (pvpNetVat wholesale pharmacy : Cents) : Bool :=
  decide (wholesale * 100000 ≤ scaled pvpNetVat 6870) && decide (pharmacy * 100000 ≤ scaled pvpNetVat 18250)

/-- Source: Lei 53-A/2006 [decreto] art. 149 n.º 1 (vigor 1900-01-01). Convention spending does not grow over 2006. -/
def conventionsWithin (spending2006 spending : Cents) : Bool := decide (spending ≤ spending2006)

/-- Source: Lei 53-A/2006 [decreto] art. 151 n.º 1 (vigor 1900-01-01). Reading A: maximum price at least 6 % below the
2006 price, for products with relevant financial impact bought by SNS establishments. -/
def maxPriceOkA (relevantImpact : Bool) (price2006 maxPrice : Cents) : Bool :=
  !relevantImpact || decide (maxPrice * 100 ≤ price2006 * 94)

/-- Source: Lei 53-A/2006 [decreto] art. 151 n.º 1 (vigor 1900-01-01). Reading B: a cut of less than 6 %. -/
def maxPriceOkB (relevantImpact : Bool) (price2006 maxPrice : Cents) : Bool :=
  !relevantImpact || (decide (price2006 * 94 < maxPrice * 100) && decide (maxPrice ≤ price2006))

theorem price151_readings_disjoint (p q : Int) :
    ¬ (maxPriceOkA true p q = true ∧ maxPriceOkB true p q = true) := by
  simp [maxPriceOkA, maxPriceOkB]
  unfold Cents at *
  omega

/-- Source: Lei 53-A/2006 [decreto] art. 152 (vigor 1900-01-01). 2007 cosmetics levy: 1,5 % of sales (u5). -/
def cosmeticsLevy (sales : Cents) : Int := scaled sales 1500

/-- Source: Lei 53-A/2006 [decreto] art. 153 (vigor 1900-01-01). Medicine-marketing levy kept at 0,4 % of each
medicine's sales (u5). -/
def medicineLevy (sales : Cents) : Int := scaled sales 400

/-! ## Art. 161 — IRS, taxpayers with disabilities -/

inductive IrsCategory | A | B | H | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-A/2006 [decreto] art. 161 n.ºs 1-2 (vigor 1900-01-01). Share of gross income counted
(milli-percent) and cap on the excluded part (cents), by year. -/
def relief161 (year : Nat) : Option (Rate × Cents) :=
  if year = 2007 then some (80000, 500000)
  else if year = 2008 then some (90000, 250000)
  else none

/-- Source: Lei 53-A/2006 [decreto] art. 161 n.ºs 1-2 (vigor 1900-01-01). Gross income of one category counted for
IRS (u5): the reduced share, but the excluded part never above the cap; categories other than A, B, H and other
years count in full. -/
def countedIncome (year : Nat) (cat : IrsCategory) (gross : Cents) : Int :=
  match relief161 year, cat with
  | some (share, cap), .A | some (share, cap), .B | some (share, cap), .H =>
      max (scaled gross share) ((gross - cap) * 100000)
  | _, _ => gross * 100000

theorem cap161_binds_iff_2007 (g : Int) :
    countedIncome 2007 .A g = (g - 500000) * 100000 ∧ (g - 500000) * 100000 ≠ g * 80000 ↔ g > 2500000 := by
  simp only [countedIncome, relief161, scaled]
  simp
  omega

theorem cap161_binds_iff_2008 (g : Int) :
    countedIncome 2008 .A g = (g - 250000) * 100000 ∧ (g - 250000) * 100000 ≠ g * 90000 ↔ g > 2500000 := by
  simp only [countedIncome, relief161, scaled]
  simp
  omega

theorem relief161_phases_out (c : IrsCategory) (g : Int) (hg : 0 ≤ g) :
    countedIncome 2007 c g ≤ countedIncome 2008 c g ∧ countedIncome 2008 c g ≤ countedIncome 2009 c g := by
  cases c <;> simp [countedIncome, relief161, scaled] <;> omega

end Law.Acts.Lei_53_A_2006.P014
