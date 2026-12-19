import Law.Common
import Law.Prazos.Counting

/-!
# Varios 2043: CELE revenue for renewable overcost (Portaria 3-A/2014), reference prices of medicines
# (Portaria 195-B/2015), teacher evaluation appeals (Portaria 75/2015), INFARMED fee refund
# (Portaria 63/2015), State conversion rights (Portaria 293-A/2016), Mar 2020 support (Portaria 54/2016),
# Navy enlisted admission (Portaria 300/2016), chronic pain medicines (Portaria 329/2016),
# guaranteed livestock credit line (Portaria 330-A/2017), fraction rule (Portaria 19/2017)

## Articles formalized
* Portaria 3-A/2014 art. 2 (15 Sep inputs from ERSE/DGEG, 30 Sep APA communication; DGEG forecast uses
  the value of the second year before the target year), art. 3 (monthly compensation = FATOR × monthly auction
  revenue, assessed and transferred by the 10th business day after the IGCP monthly assessment; DGEG names the
  entity by 31 Dec), art. 4 (annual compensation assessment by 30 Sep from 2014, except 2017 and 2021, only if the
  ceiling was exceeded the year before), art. 5 (adjustments in 2017 and 2021: inputs by 30 Apr, publication by
  31 May, covering 2013-2016 and 2017-2020), art. 8 (2012 auctions as a supranumerary month of 2013 with the
  2013 FATOR; information ten days after publication; 2013 transfers by the 10th business day after it).
* Portaria 195-B/2015 art. 3 (publication by day 20; new medicine affects the reference price only from the next
  quarter), art. 4 (effects on the first day of the quarter / of the next month; validity until the end of the
  quarter).
* Portaria 75/2015 art. 12 (reclamação 10 business days; decision 15; no reclamação = acceptance), art. 13
  (recurso chain 10 / 10 / 5 / 2 / 10 / 5 business days).
* Portaria 63/2015 art. 4 (refund 90 %, retention 10 %), art. 7 (entry into force 30 days after publication).
* Portaria 293-A/2016 art. 5 (notice ≥ 15 days ahead; exercise period 15-60 days, ≤ 30 on request in the 60 days
  before the term), art. 6 (rounding down, pro-rata first allocation and excess, one irrevocable instruction,
  deposit within three months reduced pro rata).
* Portaria 54/2016 art. 7 (100 % / 50 %), art. 11 (30 business days, caducidade unless justified), art. 13 (two
  advances a year, annual FEAMP ceiling, 60 % justification for the second, return of unused advances).
* Portaria 300/2016 art. 3 (admission conditions by modality: ages 31 / 29 / 31-or-30 / 18-24, three years of
  service for RD), art. 4 (review within two years of entry into force).
* Portaria 329/2016 art. 1 (escalão A, 90 %), art. 3 (referral, reassessment at most yearly, express mention).
* Portaria 330-A/2017 art. 5 (180 / 40 / 120 / 5 EUR per head; 15 000 EUR ESB ceiling), art. 6 (two-year
  maximum, equal annual instalments, single drawdown within three months), art. 7 (150 000 EUR ceiling).
* Portaria 19/2017 art. 3 (any fraction of an hour / day / month counts as a whole one).

## Modelling choices and readings
* Days are `Date.toDays` numbers; "dias úteis" use `addC C.biz` over a calendar `Cal` from `Law.Prazos`.
  Money in cents, rates in milli-percent (`Law.Common`); products `Cents × Rate` are kept exact (`scaled`).
* Portaria 3-A/2014: FATOR is defined in Annex I, not part of this batch; it is an input `Rate`.
* Portaria 3-A/2014 art. 4 n.º 2 and art. 5: the years excluded from the annual assessment (2017, 2021) are
  exactly the adjustment years of art. 5 (`assessment_iff_not_adjustment`).
* Portaria 195-B/2015: months 1-12; quarter index `y*4 + (m-1)/3`. A new group created outside the last month
  of a quarter takes effect on the first day of the next month, which is always in the same quarter, so its
  price is in force for at least one month before the n.º 4 term (`newGroup_effect_same_quarter`).
* Portaria 75/2015 art. 12 n.º 4: a reclamação not filed within the 10 business days is treated as not filed
  (reading). Art. 13 n.º 6: the "conhecimento da falta de acordo" day is an input (no deadline is set for the
  arbitrators' meeting). N.º 7 "após o decurso de qualquer um dos prazos referidos nos n.os 5 e 6" is read as the
  period that applied (n.º 5 with agreement, n.º 6 without); `appeal_chain_agreement` gives the 20-business-day
  span from the counter-allegations to the homologation deadline.
* Portaria 293-A/2016 art. 6 n.º 6: the excess rateio method is not specified; only the first stage is computed.
* Portaria 300/2016 art. 3: "idade ... no ano civil de abertura do concurso" = opening year − birth year.
* Portaria 330-A/2017 art. 5 n.º 2: the ceiling is "expresso em equivalente subvenção bruto", so it applies to the
  ESB of the credit (an input), not to the nominal credit. `nominal_cap_at_84_bovines` shows where the nominal
  amount would cross 15 000 EUR if the ceiling were read nominally.
* Portaria 330-A/2017 art. 6: times in whole months from the contract. With the first instalment anchored to the
  planned drawdown, a two-instalment schedule ends after the two-year maximum whenever the drawdown is later
  than the contract (`drawdown_anchor_overruns`); the alternative anchor in the same sentence ("ou um ano após a
  data da celebração do contrato") always fits, so this is a note, not a finding.
* Portaria 19/2017 art. 3: durations in minutes; bounds proved for hours and days.

## Findings
None.

## Notes (not findings)
* Portaria 300/2016 art. 3 n.º 4 a): for military candidates the concurso externo requires exactly the n.º 3
  conditions, so it admits the same military candidates as the concurso interno geral (`externo_military_eq_geral`).
* Portaria 300/2016 art. 3 n.º 3 b) ii): a Navy military aged 31 without the promotion course is admitted to the
  interno limitado but not to the interno geral (`limitado_wider_than_geral`).
* Portaria 195-B/2015 art. 3 n.º 1 a)/b) and art. 4 n.º 1 a)/b) give the same deadline (day 20) for both cases.

## Left out
The Annex I-IV formulas of Portaria 3-A/2014 (not in the batch), what APA publishes (Annex II), the destination
of the transfer (art. 3 n.ºs 2-3), the content of the CSC art. 167 notice and CMVM publication, the IFAP
procedures, the medical/physical selection parameters, and the excess rateio of Portaria 293-A/2016.
-/

namespace Law.Acts.Varios.P2043

open Law Law.Prazos

/-! ## Portaria 3-A/2014 -/

/-- Source: Portaria 3-A/2014 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Deadline (15 September) for ERSE's
overcost forecast and DGEG's renewable fraction, sent to APA. -/
def inputDeadline (y : Nat) : Date := ⟨y, 9, 15⟩

/-- Source: Portaria 3-A/2014 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Deadline (30 September) for APA to send
ERSE and DGEG the estimated amount and the FATOR for the following year. -/
def apaDeadline (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: Portaria 3-A/2014 [decreto] art. 2 n.º 2 b) (vigor 1900-01-01). The DGEG forecast for target year `t`
uses the value observed in the second year before `t`. -/
def dgegBaseYear (t : Nat) : Nat := t - 2

/-- The inputs always reach APA 15 days before its own deadline, every year. -/
theorem inputs_before_apa (y : Nat) :
    (inputDeadline y).key + 15 = (apaDeadline y).key := by
  simp [inputDeadline, apaDeadline, Date.key]

/-- Source: Portaria 3-A/2014 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Monthly compensation: FATOR (x+1)
applied to the month's auction revenue for this purpose (exact, units of 10⁻⁵ cent). -/
def monthlyCompensation (revenue : Cents) (fator : Rate) : Int := scaled revenue fator

/-- Source: Portaria 3-A/2014 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). APA determines and transfers the
compensation by the tenth business day after IGCP's monthly revenue assessment (day `a`). -/
def monthlyTransferDeadline (C : Cal) (a : Nat) : Nat := addC C.biz a 10

/-- Source: Portaria 3-A/2014 [decreto] art. 3 n.º 4 (vigor 1900-01-01). DGEG names the last-resort supplier to
APA by 31 December each year (and at any time on a change). -/
def entityNoticeDeadline (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Source: Portaria 3-A/2014 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The adjustment years: 2017 (for
2013-2016) and 2021 (for 2017-2020). -/
def adjustmentYear (y : Nat) : Bool := y == 2017 || y == 2021

/-- Source: Portaria 3-A/2014 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Four-year period covered by the
adjustment made in year `y`. -/
def adjustmentPeriod (y : Nat) : Option (Nat × Nat) :=
  if adjustmentYear y then some (y - 4, y - 1) else none

/-- Source: Portaria 3-A/2014 [decreto] art. 5 n.ºs 1 e 3 (vigor 1900-01-01). Deadlines in an adjustment year:
inputs by 30 April, APA communication and publication by 31 May. -/
def adjustmentDeadlines (y : Nat) : Option (Date × Date) :=
  if adjustmentYear y then some (⟨y, 4, 30⟩, ⟨y, 5, 31⟩) else none

/-- Source: Portaria 3-A/2014 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The annual compensation assessment
(by 30 September) is due from 2014, except 2017 and 2021, only if the previous year's ceiling was exceeded. -/
def assessmentDue (y : Nat) (prevCeilingExceeded : Bool) : Bool :=
  decide (2014 ≤ y) && y != 2017 && y != 2021 && prevCeilingExceeded

/-- Source: Portaria 3-A/2014 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Deadline of the assessment. -/
def assessmentDeadline (y : Nat) : Date := ⟨y, 9, 30⟩

/-- The years excluded from the art. 4 assessment are exactly the art. 5 adjustment years. -/
theorem assessment_iff_not_adjustment (y : Nat) (h : 2014 ≤ y) :
    assessmentDue y true = !adjustmentYear y := by
  unfold assessmentDue adjustmentYear
  by_cases h1 : y = 2017 <;> by_cases h2 : y = 2021 <;> simp [h, h1, h2, bne]

/-- Source: Portaria 3-A/2014 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Accounting slot (year, month) of
auction revenue: the 2012 auctions belong to a supranumerary month 13 of 2013. -/
def revenueSlot (auctionYear auctionMonth : Nat) : Nat × Nat :=
  if auctionYear = 2012 then (2013, 13) else (auctionYear, auctionMonth)

/-- Source: Portaria 3-A/2014 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The FATOR applied to revenue is the one
of the year of its slot; for the 2012 auctions, that of 2013. -/
def fatorYear (auctionYear auctionMonth : Nat) : Nat := (revenueSlot auctionYear auctionMonth).1

/-- Publication date of Portaria 3-A/2014 (DR 4/2014, 1.º Suplemento, 2014-01-07, as shown in the DB header). -/
def pub3A : Date := ⟨2014, 1, 7⟩

/-- Source: Portaria 3-A/2014 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The 2012-2013 Annex I/II information is
assessed and published ten days after publication. -/
def transitionalInfoDate : Date := Date.addDays pub3A 10

/-- Source: Portaria 3-A/2014 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The 2013 transfers are made by the tenth
business day after publication. -/
def transitionalTransferDeadline (C : Cal) : Nat := addC C.biz pub3A.toDays 10

theorem transitionalInfo_date : transitionalInfoDate = ⟨2014, 1, 17⟩ := by decide +kernel

/-- Ten business days always take at least ten calendar days, so the transfers are never due before the
information is published. -/
theorem info_not_after_transfer (C : Cal) :
    transitionalInfoDate.toDays ≤ transitionalTransferDeadline C := by
  have := addC_ge C.biz pub3A.toDays 10
  unfold transitionalTransferDeadline
  have h : transitionalInfoDate.toDays = pub3A.toDays + 10 := by decide
  omega

/-! ## Portaria 195-B/2015 -/

/-- Quarter index of month `m` (1-12) of year `y`. -/
def quarterIdx (y m : Nat) : Nat := y * 4 + (m - 1) / 3

/-- Last month of a calendar quarter. -/
def lastOfQuarter (m : Nat) : Bool := m % 3 == 0

/-- Source: Portaria 195-B/2015 [corpo] art. 3 n.º 1 a)-b) (vigor 2017-09-13). Publication deadline (year, month,
day 20) of the homogeneous-group list: quarterly lists in the last month of each quarter; a new or repristinated
group created in another month, by day 20 of that month. -/
def listDeadline (y m : Nat) : Date := ⟨y, m, 20⟩

/-- Source: Portaria 195-B/2015 [corpo] art. 3 n.ºs 2-3 (vigor 2017-09-13). A medicine joining an existing group
from its marketing start (quarter `q`) affects the group's reference price only from the next quarter. -/
def inclusionPriceQuarter (q : Nat) : Nat := q + 1

/-- Source: Portaria 195-B/2015 [corpo] art. 4 n.º 2 a)-b) (vigor 2017-09-13). Start of effects (year, month,
day 1) of a reference price published in month `m`: quarterly prices from the first day of the quarter they
relate to (the next one); prices of new groups from the first day of the next month. -/
def priceEffectStart (newGroup : Bool) (y m : Nat) : Nat × Nat :=
  if newGroup && !lastOfQuarter m then (y, m + 1)
  else if m + 1 > 12 then (y + 1, 1) else (y, m + 1)

/-- Source: Portaria 195-B/2015 [corpo] art. 4 n.º 4 (vigor 2017-09-13). Reference prices are in force until the
end of their quarter regardless of later suspensions: number of months of validity from effect month `m`. -/
def monthsInForce (m : Nat) : Nat := 3 - (m - 1) % 3

/-- A new group created outside the last month of a quarter takes effect inside the same quarter, so its price is in
force for at least one month. -/
theorem newGroup_effect_same_quarter (y m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) (h : lastOfQuarter m = false) :
    priceEffectStart true y m = (y, m + 1) ∧ quarterIdx y (m + 1) = quarterIdx y m ∧
    1 ≤ monthsInForce (m + 1) := by
  simp [lastOfQuarter] at h
  simp [priceEffectStart, lastOfQuarter, h, quarterIdx, monthsInForce]
  omega

/-! ## Portaria 75/2015 -/

/-- Source: Portaria 75/2015 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Last day for the reclamação: ten business
days from notification of the evaluation decision. -/
def reclamacaoDeadline (C : Cal) (notif : Nat) : Nat := addC C.biz notif 10

/-- Source: Portaria 75/2015 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Maximum period for the decision on the
reclamação: fifteen business days from its filing. -/
def reclamacaoDecisionDeadline (C : Cal) (filed : Nat) : Nat := addC C.biz filed 15

/-- Source: Portaria 75/2015 [corpo] art. 12 n.º 4 (vigor 1900-01-01). The evaluation counts as accepted unless a
reclamação was filed within the period (`filed = none` if none). -/
def evaluationAccepted (C : Cal) (notif : Nat) (filed : Option Nat) : Bool :=
  match filed with
  | none => true
  | some f => decide (reclamacaoDeadline C notif < f)

/-- Source: Portaria 75/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Recurso within ten business days of
notification of the decision on the reclamação. -/
def recursoDeadline (C : Cal) (notif : Nat) : Nat := addC C.biz notif 10

/-- Source: Portaria 75/2015 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Director / section: ten business days from
its notification to counter-allege and name its arbitrator. -/
def counterDeadline (C : Cal) (notif : Nat) : Nat := addC C.biz notif 10

/-- Source: Portaria 75/2015 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Five business days after the
counter-allegations to notify the two arbitrators. -/
def arbitersNoticeDeadline (C : Cal) (counter : Nat) : Nat := addC C.biz counter 5

/-- Source: Portaria 75/2015 [corpo] art. 13 n.º 6 (vigor 1900-01-01). Without agreement on the third arbitrator,
an external one is designated within two business days of knowledge of the disagreement. -/
def externalArbiterDeadline (C : Cal) (known : Nat) : Nat := addC C.biz known 2

/-- Source: Portaria 75/2015 [corpo] art. 13 n.ºs 7-8 (vigor 1900-01-01). Proposal within ten business days after
the n.º 5 or n.º 6 period that applied (`agreement` selects n.º 5); homologation within five business days. -/
def proposalDeadline (C : Cal) (counter : Nat) (agreement : Bool) (known : Nat) : Nat :=
  addC C.biz (if agreement then arbitersNoticeDeadline C counter else externalArbiterDeadline C known) 10

/-- Source: Portaria 75/2015 [corpo] art. 13 n.º 8 (vigor 1900-01-01). Homologation deadline. -/
def homologationDeadline (C : Cal) (counter : Nat) (agreement : Bool) (known : Nat) : Nat :=
  addC C.biz (proposalDeadline C counter agreement known) 5

/-- With agreement, homologation is due 20 business days after the counter-allegations, for every calendar. -/
theorem appeal_chain_agreement (C : Cal) (counter known : Nat) :
    homologationDeadline C counter true known = addC C.biz counter 20 := by
  simp only [homologationDeadline, proposalDeadline, arbitersNoticeDeadline, if_true]
  rw [← addC_add, ← addC_add]

/-- Without agreement, homologation is due 17 business days after knowledge of the disagreement. -/
theorem appeal_chain_disagreement (C : Cal) (counter known : Nat) :
    homologationDeadline C counter false known = addC C.biz known 17 := by
  simp only [homologationDeadline, proposalDeadline, externalArbiterDeadline]
  simp only [Bool.false_eq_true, if_false]
  rw [← addC_add, ← addC_add]

/-! ## Portaria 63/2015 -/

/-- Source: Portaria 63/2015 [corpo] art. 4 (vigor 1900-01-01). On non-validation INFARMED refunds 90 % of the
fee (exact, units of 10⁻⁵ cent). -/
def refund (fee : Cents) : Int := scaled fee 90000

/-- Source: Portaria 63/2015 [corpo] art. 4 (vigor 1900-01-01). Retention of 10 % for administrative costs. -/
def retention (fee : Cents) : Int := scaled fee 10000

theorem refund_add_retention (fee : Cents) : refund fee + retention fee = fee * 100000 := by
  unfold refund retention scaled; omega

/-- Publication date of Portaria 63/2015 (DR 45/2015, 2015-03-05, as shown in the DB header). -/
def pub63 : Date := ⟨2015, 3, 5⟩

/-- Source: Portaria 63/2015 [corpo] art. 7 (vigor 1900-01-01). Entry into force 30 days after publication
(publication day excluded, CC 279 b) counting). -/
def entryIntoForce63 : Date := Date.addDays pub63 30

theorem entryIntoForce63_date : entryIntoForce63 = ⟨2015, 4, 4⟩ := by decide +kernel

/-! ## Portaria 293-A/2016 -/

/-- Source: Portaria 293-A/2016 [corpo] art. 5 n.ºs 1, 3 e 7 (vigor 2020-03-06). A notice published on day
`notice` for an exercise period starting on `start` and lasting `dur` days is lawful: at least 15 days' notice;
15 to 60 days, or 15 to 30 days for a period opened on request under n.ºs 4-5. -/
def exercisePeriodOk (onRequest : Bool) (notice start dur : Nat) : Bool :=
  decide (notice + 15 ≤ start) && decide (15 ≤ dur) && decide (dur ≤ (if onRequest then 30 else 60))

/-- Source: Portaria 293-A/2016 [corpo] art. 5 n.ºs 4-5 (vigor 2020-03-06). Holders not yet covered may request
immediate publication in the 60 days before the term (day `termEnd`) of the three-year (regime especial art. 11
n.º 5) or one-year (Lei 98/2019 art. 8 n.º 2) period. -/
def requestWindow (termEnd day : Nat) : Bool := decide (termEnd ≤ day + 60) && decide (day ≤ termEnd)

/-- On request the admissible durations are exactly 15-30 days; the general 31-60 days are excluded. -/
theorem onRequest_durations (n s d : Nat) (h : n + 15 ≤ s) :
    exercisePeriodOk true n s d = true ↔ 15 ≤ d ∧ d ≤ 30 := by
  simp [exercisePeriodOk, h]

/-- Source: Portaria 293-A/2016 [corpo] art. 6 n.º 1 e n.º 6 a) (vigor 2017-09-14). Pro-rata entitlement of a
holder with participation `num/den` in `total` conversion rights, rounded down to a whole number. -/
def entitlement (total num den : Nat) : Nat := total * num / den

/-- Source: Portaria 293-A/2016 [corpo] art. 6 n.º 6 a)-b) (vigor 2017-09-14). First-stage allocation: the
pro-rata entitlement or the smaller number requested; the rest of the request goes to the excess rateio. -/
def firstStage (total num den req : Nat) : Nat := min req (entitlement total num den)

/-- Source: Portaria 293-A/2016 [corpo] art. 6 n.º 6 b) (vigor 2017-09-14). Part of the request left for the
excess rateio(s). -/
def excessRequest (total num den req : Nat) : Nat := req - firstStage total num den req

/-- Rounding down never gives a holder more than its exact share. -/
theorem entitlement_le_share (total num den : Nat) :
    entitlement total num den * den ≤ total * num := Nat.div_mul_le_self _ _

theorem firstStage_add_excess (total num den req : Nat) :
    firstStage total num den req + excessRequest total num den req = req := by
  unfold excessRequest firstStage; omega

/-- Source: Portaria 293-A/2016 [corpo] art. 6 n.º 5 (vigor 2017-09-14). One instruction per holder per exercise
period, irrevocable on receipt: a list of instructions (holder ids) is admissible iff it has no repetitions. -/
def instructionsOk (holders : List Nat) : Bool := holders.eraseDups.length == holders.length

/-- Source: Portaria 293-A/2016 [corpo] art. 6 n.º 8 (vigor 2017-09-14). Deposit due within three months of the
confirmation of the conversion (date `conf`). -/
def depositDeadline (conf : Date) : Date := addMonths conf 3

/-- Source: Portaria 293-A/2016 [corpo] art. 6 n.º 8 (vigor 2017-09-14). Outstanding deposit: exercise price per
right times the rights neither bought by holders nor exercised by the State. -/
def depositOutstanding (pricePerRight : Cents) (total settled : Nat) : Cents :=
  pricePerRight * ((total - settled : Nat) : Int)

/-! ## Portaria 54/2016 -/

/-- Source: Portaria 54/2016 [anexo] art. 7 (vigor 1900-01-01). Public support rate: 100 % for bodies governed by
public law, 50 % otherwise. -/
def supportRate (publicBody : Bool) : Rate := if publicBody then 100000 else 50000

/-- Source: Portaria 54/2016 [anexo] art. 7 (vigor 1900-01-01). Support on the eligible expenditure (exact). -/
def support (publicBody : Bool) (eligible : Cents) : Int := scaled eligible (supportRate publicBody)

/-- Source: Portaria 54/2016 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Deadline for submitting the acceptance
term: 30 business days from notification of approval. -/
def acceptanceDeadline (C : Cal) (notif : Nat) : Nat := addC C.biz notif 30

/-- Source: Portaria 54/2016 [anexo] art. 11 n.º 2 (vigor 1900-01-01). The approval lapses if the term is not
submitted in time, unless a justified reason not attributable to the beneficiary is accepted by the authority. -/
def approvalLapses (C : Cal) (notif : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  let late := match submitted with
    | none => true
    | some d => decide (acceptanceDeadline C notif < d)
  late && !justifiedAccepted

/-- Source: Portaria 54/2016 [anexo] art. 13 n.ºs 1, 2 e 4 (vigor 2018-05-05). Request for an advance of `amount`
in a year where `granted` advances (amounts) were already given; `justified` is the expenditure justifying the
previous advance; `annualFeamp` the approved FEAMP financing for the year; `available` Mar 2020 availability. -/
def advanceAdmissible (granted : List Cents) (amount justified annualFeamp : Cents) (available : Bool) : Bool :=
  decide (granted.length < 2) &&
  decide (granted.foldl (· + ·) 0 + amount ≤ annualFeamp) &&
  (match granted.getLast? with
   | none => true
   | some prev => decide (justified * 100 ≥ prev * 60)) &&
  available

/-- Source: Portaria 54/2016 [anexo] art. 13 n.º 3 (vigor 2018-05-05). Advances still unused on 31 January of the
following year must be returned, unless IFAP authorizes the carry-over. -/
def mustReturn (unused : Cents) (onJan31 : Bool) (carryOverAuthorized : Bool) : Bool :=
  decide (0 < unused) && onJan31 && !carryOverAuthorized

/-- A third advance in the same year is never admissible. -/
theorem no_third_advance (a b x j f : Cents) (av : Bool) :
    advanceAdmissible [a, b] x j f av = false := by
  simp [advanceAdmissible]

/-! ## Portaria 300/2016 -/

inductive Branch | marinha | exercito | forcaAerea
  deriving DecidableEq, Repr

/-- Service situation of a candidate. -/
inductive Status
  | rc            -- regime de contrato
  | rcTraining    -- attending the training that gives access to RC
  | rd (years : Nat)  -- regime de voluntariado, with years of effective service in the branch
  deriving DecidableEq, Repr

structure Candidate where
  secondary : Bool         -- n.º 1 a)
  specialReqs : Bool       -- n.º 1 b): medical, physical, psychological and other requirements of the notice
  military : Option (Branch × Status)  -- none = civilian
  age : Nat                -- age reached in the calendar year of opening
  favorableMerit : Bool
  cemAuthorization : Bool  -- authorization of the branch's chief of staff (Army / Air Force)
  promotionCourse : Bool   -- curso de promoção de marinheiros
  deriving Repr

def serviceOk : Status → Bool
  | .rc => true
  | .rcTraining => true
  | .rd y => decide (3 ≤ y)

/-- Source: Portaria 300/2016 [corpo] art. 3 n.º 1 (vigor 2023-03-30). Common conditions. -/
def commonOk (c : Candidate) : Bool := c.secondary && c.specialReqs

/-- Source: Portaria 300/2016 [corpo] art. 3 n.º 2 (vigor 2023-03-30). Concurso interno limitado: Navy military in
RC or training (or RD with three years of Navy service), aged at most 31. -/
def internoLimitadoOk (c : Candidate) : Bool :=
  commonOk c && (match c.military with
    | some (.marinha, s) => serviceOk s && decide (c.age ≤ 31)
    | _ => false)

/-- Source: Portaria 300/2016 [corpo] art. 3 n.º 3 (vigor 2023-03-30). Concurso interno geral: Army / Air Force
(service, age ≤ 29, favourable merit, chief-of-staff authorization) or Navy (service, age ≤ 31, or ≤ 30 without
the promotion course, favourable merit). -/
def geralMilitaryOk (c : Candidate) : Bool :=
  match c.military with
  | some (.marinha, s) =>
      serviceOk s && decide (c.age ≤ (if c.promotionCourse then 31 else 30)) && c.favorableMerit
  | some (_, s) => serviceOk s && decide (c.age ≤ 29) && c.favorableMerit && c.cemAuthorization
  | none => false

def internoGeralOk (c : Candidate) : Bool := commonOk c && geralMilitaryOk c

/-- Source: Portaria 300/2016 [corpo] art. 3 n.º 4 (vigor 2023-03-30). Concurso externo: militaries under the n.º 3
conditions; civilians aged 18 to 24 in the year of opening. -/
def externoOk (c : Candidate) : Bool :=
  commonOk c && (match c.military with
    | some _ => geralMilitaryOk c
    | none => decide (18 ≤ c.age) && decide (c.age ≤ 24))

/-- For military candidates the concurso externo admits exactly the interno geral candidates. -/
theorem externo_military_eq_geral (c : Candidate) (h : c.military.isSome) :
    externoOk c = internoGeralOk c := by
  cases hm : c.military with
  | none => simp [hm] at h
  | some p => simp [externoOk, internoGeralOk, hm]

/-- A Navy RC military aged 31 without the promotion course qualifies for the interno limitado but not the geral. -/
theorem limitado_wider_than_geral :
    let c : Candidate := ⟨true, true, some (.marinha, .rc), 31, true, false, false⟩
    internoLimitadoOk c = true ∧ internoGeralOk c = false := by decide

/-- Source: Portaria 300/2016 [corpo] art. 4 (vigor 1900-01-01). Review due within two years of entry into force
(date `entry`). -/
def reviewDeadline (entry : Date) : Date := addMonths entry 24

/-! ## Portaria 329/2016 -/

/-- Source: Portaria 329/2016 [decreto] art. 1 (vigor 1900-01-01). Escalão A: 90 % of the price is
comparticipated (exact). -/
def comparticipation (price : Cents) : Int := scaled price 90000

/-- Source: Portaria 329/2016 [decreto] art. 3 n.ºs 1-2 (vigor 1900-01-01). The exceptional regime applies to a
prescription on date `presc` iff the patient is referred to a Pain Unit or palliative team, was reassessed at
most one year before (`lastReassess`), and the prescriber expressly mentions the Portaria and attests the referral. -/
def regimeApplies (referred mentionsPortaria attests : Bool) (lastReassess presc : Date) : Bool :=
  referred && decide (presc ≤ addMonths lastReassess 12) && mentionsPortaria && attests

/-! ## Portaria 330-A/2017 -/

/-- Source: Portaria 330-A/2017 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Guaranteed credit (cents): 180 EUR per
bovine/equine/asinine female over 24 months, 40 EUR per ovine/caprine female over 12 months, 120 EUR per
extensive breeding sow, 5 EUR per hive. -/
def creditAmount (bovine ovineCaprine sows hives : Nat) : Cents :=
  18000 * bovine + 4000 * ovineCaprine + 12000 * sows + 500 * hives

/-- Source: Portaria 330-A/2017 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Ceiling per beneficiary: 15 000 EUR
expressed in gross grant equivalent (ESB of the credit, an input). -/
def esbCeiling : Cents := 1500000

def withinCeiling (esb : Cents) : Bool := decide (esb ≤ esbCeiling)

/-- If the ceiling were applied to the nominal credit, 83 bovines fit and 84 do not. -/
theorem nominal_cap_at_84_bovines :
    creditAmount 83 0 0 0 ≤ esbCeiling ∧ esbCeiling < creditAmount 84 0 0 0 := by decide

/-- Source: Portaria 330-A/2017 [corpo] art. 6 n.ºs 1-2 (vigor 2018-04-07). Schedule in whole months after the
contract: drawdown at month `u` (single, within 3 months), `n` equal annual instalments, the first 12 months after
the planned drawdown (`drawdownAnchor`) or after the contract; the loan lasts at most 24 months. -/
def lastInstalment (drawdownAnchor : Bool) (u n : Nat) : Nat :=
  (if drawdownAnchor then u + 12 else 12) + 12 * (n - 1)

def scheduleOk (drawdownAnchor : Bool) (u n : Nat) : Bool :=
  decide (u ≤ 3) && decide (1 ≤ n) && decide (lastInstalment drawdownAnchor u n ≤ 24)

/-- With two instalments anchored to the drawdown, the schedule overruns the two-year maximum iff the drawdown is
after the contract month; the contract anchor always fits. -/
theorem drawdown_anchor_overruns (u : Nat) (hu : u ≤ 3) :
    (scheduleOk true u 2 = true ↔ u = 0) ∧ scheduleOk false u 2 = true := by
  simp [scheduleOk, lastInstalment, hu]

/-- Source: Portaria 330-A/2017 [corpo] art. 7 (vigor 1900-01-01). Ceiling of 150 000 EUR on the expense with the
bonus on the guarantee commission. -/
def bonusCeiling : Cents := 15000000

def bonusWithinCeiling (spent : Cents) : Bool := decide (spent ≤ bonusCeiling)

/-! ## Portaria 19/2017 -/

/-- Source: Portaria 19/2017 [decreto] art. 3 (vigor 1900-01-01). Where an annex value is per hour / day / month,
any fraction counts as a whole unit: number of units billed for `dur` minutes with units of `unit` minutes. -/
def billedUnits (dur unit : Nat) : Nat := (dur + unit - 1) / unit

/-- Hours: the billed time covers the duration and exceeds it by less than one hour. -/
theorem billed_hours_bounds (dur : Nat) :
    dur ≤ billedUnits dur 60 * 60 ∧ billedUnits dur 60 * 60 < dur + 60 := by
  unfold billedUnits; omega

/-- Days (1440 minutes): same bounds. -/
theorem billed_days_bounds (dur : Nat) :
    dur ≤ billedUnits dur 1440 * 1440 ∧ billedUnits dur 1440 * 1440 < dur + 1440 := by
  unfold billedUnits; omega

end Law.Acts.Varios.P2043
