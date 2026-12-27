import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Varios 1823: sale of social housing (DL 141/88), VAT refunds to the Church and IPSS (DL 20/90), GNR officers
# (DL 265/93), conservation seed varieties (DL 257/2009), ECOMPENSA (DL 150/2019)

## Articles formalized
* DL 141/1988 art. 8 (contest for vacant dwellings: validity up to two years, two newspapers, one dwelling per
  competitor, preference tiers 3/2 conditions, income up to 3x the minimum wage, residence over five years, 30-day
  acceptance, rotation of the waiting list, direct-sale routes n.º 11, 13, 14, best-payment rule n.º 12),
  art. 9 (financing up to 100 % of the price of rented dwellings), art. 10 (five-year inalienability, exceptions,
  cessation, start moved to the promissory contract).
* DL 20/1990 art. 1 (Church: 50 000$00 / 200 000$00 thresholds; option for the 0,5 % IRS quota), art. 2 (IPSS:
  thresholds and caps a)-e), one vehicle per category every four years), art. 3 (one-year filing period;
  January-February window for n.º 1 b) of art. 2; validity only after the confirmation declaration), art. 4 (keep
  originals four years), art. 5 (credit at the end of three months, or by end of June), art. 6 (set-off of undue
  refunds, additional assessment after 90 days, no refund while unpaid).
* DL 265/1993 art. 195 (entry as alferes, ordering, seniority date with anticipation / delay over five years),
  arts. 196, 228, 262 (minimum effective service 8 / 8 / 4 years), art. 197 (age limits for reserve).
* DL 257/2009 art. 7 (off-type standard 10 %, acceptance probability >= 90 %), art. 8 (10-day decision, tacit
  approval at 180 days or 10 days), art. 13 (region of origin, supplementary regions, 20 business days),
  art. 18 (quantitative caps 0,5 % / 0,3 % / 10 % with 100 ha floor; annex I/II limits as parameters),
  art. 19 (field notice within 20 days of sowing; allocation), art. 27 (reporting; 31 December).
* DL 150/2019 art. 15 (fee cap 1 %, equal sharing), art. 17 (audits: 30-day correction, cancellation),
  art. 18 (coimas), art. 21 (60/40 split).

## Modelling choices and readings
* Amounts in DL 20/1990 are kept in escudos as written in the DB text (`Nat`); no conversion is applied.
* "Um ano", "cinco anos", "quatro anos", "três meses" use `Law.Prazos.addMonths` (CC 279 c)). Day periods are day
  numbers (`Date.toDays`); where the statute does not say "corridos" or "úteis", a flag selects business days.
  A deadline for an act that ends on a Sunday or holiday passes to the next working day in both
  cases (Código Civil, art. 279 e).
* DL 141/1988 art. 8 n.º 3-4: the preferred group is those meeting all three conditions; only if there are none,
  those meeting two (`preferred`). Candidates meeting fewer are not excluded (n.º 3 "podem candidatar-se todos").
  The corrected-income table and the minimum wage are parameters.
* DL 141/1988 art. 8 n.º 10: a declining or silent competitor goes to the end of the list (`rotateAfterRefusal`).
* DL 20/1990 art. 2 n.º 1 b) and e): the annual global ceilings are read as conditions of the benefit: if the
  yearly total exceeds the ceiling, nothing is refunded (`ipssAssetCliff`).
* DL 265/1993 art. 195 n.º 3 only anticipates; n.º 4 anticipates or delays (`seniorityYearCourse`,
  `seniorityYearLicenciado`).
* DL 150/2019 art. 15 "de forma equitativa" is read as equal shares; rounding is not stated (exact division by
  scaling: `equalShares`).
* DL 20/1990 arts. 3 n.os 3 and 4 and 5: the year, the end of February, the three months and the
  end of June pass from a Sunday or holiday to the next working day.
* DL 141/1988 art. 8 n.º 8 (30 days to accept) and DL 150/2019 art. 17 n.º 3 (30 days to correct):
  the same. DL 141/1988 art. 10 n.º 4: the year in which the sale must take place passes too.
* DL 257/2009 art. 8 n.º 2 (10 days to decide) is a step of an administrative procedure: the flag
  set to business days (Código do Procedimento Administrativo, art. 87) is the reading. Other
  reading: consecutive days with the end passed. The 180 days of n.º 3 a) are "dias corridos", with
  the end passed. In both cases silence only counts after the last day.
* DL 257/2009 art. 8, end of a period in consecutive days: it passes from a Sunday or holiday
  (Código Civil, art. 279 e)), so a Saturday counts. Other reading: the application is before the
  DGADR, and the end also passes from a day on which the service is not open, Saturdays included
  (CPA, art. 87 f)). For an application of 18 May 2026, tacit approval exists on Sunday, 15
  November, under the first, and only on Tuesday, the 17th, under the other.
* Durations and elapsed times do not pass: DL 141/1988 art. 8 n.os 1 a) and 3 c) and art. 10
  n.os 1 and 3; DL 20/1990 arts. 2 n.º 2, 4 and 6 n.º 3 ("decorridos mais de 90 dias").
* DL 257/2009 arts. 19 n.º 1 and 27 n.º 2 are duties to report: consecutive days, and a last day on
  a Sunday or holiday passes to the next working day (Código Civil, art. 279 e), `ccEnd`,
  `passaFim`).

## Findings
None.

## Notes (not findings)
* DL 20/1990 art. 3 n.º 3 (one year from the invoice) and n.º 4 (January-February of the following year for art. 2
  n.º 1 b)): if both apply cumulatively, invoices from January-February have a shortened window (an invoice of
  10 January can be filed only up to 10 January of the next year): `cumulative_window_shortened`. The n.º 4 rule is
  naturally read as special and displacing n.º 3, so no rule is lost.
* DL 20/1990 art. 5: requests filed in the art. 3 n.º 4 window would under the general rule be credited by end of
  May; the June date only gives more time (`three_months_by_30_june`, `june_credit_not_earlier`).
* DL 257/2009 art. 7 n.º 4 "Em derrogação do disposto no número anterior" restates exactly the 10 % / 90 % rule of
  n.º 3: redundant, no conflict.
* DL 257/2009 art. 18 n.º 3 ("independentemente") prevails over n.º 1-2: several varieties each at the 100 ha floor
  can exceed the total cap (`total_cap_binds`).
* DL 265/1993 art. 197: a bacharelato-track tenente-coronel has a higher age limit (59) than any other rank of
  either track, and the bacharelato "restantes postos" (58) exceed the licenciatura ones (56): policy, not a defect.
* DL 150/2019 art. 21 b) is revoked; the remaining 60 % + 40 % add up to 100 % (`split_total`).

## Left out
Advertisement content, the declaration models (DL 141/88 art. 8 n.º 5), the portaria of n.º 14, competence and
processing of VAT requests (DL 20/90 art. 3 n.º 1-2, 5, 7), the oath and the portaria of DL 265/93 art. 195
n.º 6-7, the technical questionnaires (DL 257/2009 art. 7 n.º 1-2), notification duties to the Commission
(art. 13 n.º 3, art. 27 n.º 3-4), CNCS recommendations (DL 150/2019 art. 17 n.º 5).
-/

namespace Law.Acts.Varios.P1823

open Law Law.Prazos

/-- End of a period of `n` days after day `s`: business days (`Cal.biz`) or continuous days. -/
def periodEnd (C : Cal) (business : Bool) (s n : Nat) : Nat :=
  if business then addC C.biz s n else roll (ccOpen C) (s + n)

/-- `x` is within `r` (milli-percent) of `base`. -/
def withinRate (x base : Int) (r : Rate) : Bool := decide (x * 100000 ≤ r * base)

/-! ## DL 141/1988 art. 8 — vacant dwellings -/

/-- Source: DL 141/1988 [corpo] art. 8 n.º 1 a) e b) (vigor 1993-09-19). A contest is regular if its validity does
not exceed two years and it is announced in at least two of the most-read local newspapers. -/
def contestRegular (opened validUntil : Date) (newspapers : Nat) : Bool :=
  decide (validUntil ≤ addMonths opened 24) && decide (2 ≤ newspapers)

/-- Source: DL 141/1988 [corpo] art. 8 n.º 1 c) (vigor 1993-09-19). Each competitor may be awarded only one
dwelling: the list of awardees (one entry per dwelling awarded) has no repetitions. -/
def awardsRegular (awardees : List Nat) : Bool := awardees.eraseDups.length == awardees.length

/-- Source: DL 141/1988 [corpo] art. 8 n.º 2 (vigor 1993-09-19). The deductions of art. 4 n.º 2 do not apply to
vacant dwellings, except for the direct sale to tenants of n.º 11. -/
def deductionsApply (directSaleToTenant : Bool) : Bool := directSaleToTenant

/-- Source: DL 141/1988 [corpo] art. 8 n.º 3 (vigor 1993-09-19). The three preference conditions: no own dwelling
in the municipality; corrected gross annual household income not above three times the minimum wage (both
parameters); residence in the municipality for more than five years. -/
def conditionsMet (ownsHomeInMunicipality : Bool) (correctedIncome minWage : Cents)
    (residenceStart today : Date) : Nat :=
  (if ownsHomeInMunicipality then 0 else 1) +
  (if correctedIncome ≤ 3 * minWage then 1 else 0) +
  (if addMonths residenceStart 60 < today then 1 else 0)

/-- Source: DL 141/1988 [corpo] art. 8 n.º 3 e 4 (vigor 1993-09-19). Preferred candidates (given their counts of
conditions met): those meeting all three; if there are none, those meeting two; otherwise no preference. -/
def preferred (cands : List (Nat × Nat)) : List (Nat × Nat) :=
  let t3 := cands.filter (fun c => c.2 == 3)
  if t3 ≠ [] then t3
  else
    let t2 := cands.filter (fun c => c.2 == 2)
    if t2 ≠ [] then t2 else cands

theorem preferred_sub (cands : List (Nat × Nat)) (c : Nat × Nat) :
    c ∈ preferred cands → c ∈ cands := by
  unfold preferred
  simp only
  split
  · intro h; exact (List.mem_filter.mp h).1
  · split
    · intro h; exact (List.mem_filter.mp h).1
    · exact id

/-- Source: DL 141/1988 [corpo] art. 8 n.º 8 (vigor 1993-09-19). The first competitor on the waiting list is
notified by registered letter and has 30 days to accept (`business` selects the counting regime). -/
def acceptanceDeadline (C : Cal) (business : Bool) (notified : Nat) : Nat :=
  periodEnd C business notified 30

/-- Thirty days from 16 October 2026 end on Sunday, 15 November. -/
example : acceptanceDeadline calendario false (Date.toDays ⟨2026, 10, 16⟩) =
    Date.toDays ⟨2026, 11, 16⟩ := by
  decide +kernel

/-- Source: DL 141/1988 [corpo] art. 8 n.º 7, 9 e 10 (vigor 1993-09-19). Offer to the head of the waiting list:
if they accept, they leave the list; if they refuse or say nothing, they go to the end of the list and the next one
is contacted. -/
def rotateAfterRefusal (accepted : Bool) : List Nat → List Nat
  | [] => []
  | x :: xs => if accepted then xs else xs ++ [x]

theorem refusal_keeps_everyone (l : List Nat) : (rotateAfterRefusal false l).length = l.length := by
  cases l <;> simp [rotateAfterRefusal]

/-- Source: DL 141/1988 [corpo] art. 8 n.º 11, 13 e 14 (vigor 1993-09-19). Routes for selling a vacant dwelling
outside the contest: to a tenant of another dwelling of the institute who accepts the termination of the lease and
hands it back vacant (n.º 11); to public bodies, private bodies of public utility or IPSS for their purposes
(n.º 13); to any interested party when the contest ended without candidates for it (n.º 14). -/
def directSaleAllowed (tenantAcceptsRevocationAndVacates qualifyingEntityForItsPurposes
    contestHeldNoCandidates : Bool) : Bool :=
  tenantAcceptsRevocationAndVacates || qualifyingEntityForItsPurposes || contestHeldNoCandidates

/-- Source: DL 141/1988 [corpo] art. 8 n.º 6 e 12 (vigor 1993-09-19). Award: by draw per neighbourhood and type
(the draw order is the list); for dwellings in the conditions of art. 7 n.º 1 or analogous, to the first in list
order among those offering the best payment terms (`bestTerms` is a judgment input). -/
def awardee (art7Conditions : Bool) (bestTerms : Nat → Bool) (list : List Nat) : Option Nat :=
  if art7Conditions then list.find? bestTerms else list.head?

/-! ## DL 141/1988 art. 9 and 10 -/

/-- Source: DL 141/1988 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Financing for the purchase of rented dwellings may
reach 100 % of the sale price. -/
def financingWithinCap (loan price : Cents) : Bool := decide (loan ≤ price)

/-- Source: DL 141/1988 [corpo] art. 10 n.º 4 (vigor 2008-07-21). Start of the inalienability period: the date of
the promissory contract when, through the institute's fault, the sale did not take place within one year of it;
otherwise the acquisition date. -/
def lockStart (promise acquisition : Date) (instituteFault : Bool) : Date :=
  if instituteFault && decide (passaFim (addMonths promise 12) < acquisition) then promise
  else acquisition

/-- The year from 15 November 2025 ends on a Sunday: a sale on the 16th is still in time. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (lockStart ⟨2025, 11, 15⟩ · true) =
    [⟨2026, 11, 16⟩, ⟨2025, 11, 15⟩] := by
  decide +kernel

/-- Source: DL 141/1988 [corpo] art. 10 n.º 1 e 2 (vigor 2008-07-21). A dwelling bought under the decree may be
sold before five years only to the entities of art. 2 n.º 2-3 / art. 8 n.º 13, in a tax execution, or in execution
of debts from its own purchase secured on it; the lock ceases on death or permanent absolute invalidity of the
buyer, and automatically after five years. -/
def resaleAllowed (promise acquisition today : Date) (instituteFault : Bool)
    (toQualifyingEntity taxExecution securedPurchaseDebtExecution deathOrInvalidity : Bool) : Bool :=
  toQualifyingEntity || taxExecution || securedPurchaseDebtExecution || deathOrInvalidity ||
    decide (addMonths (lockStart promise acquisition instituteFault) 60 ≤ today)

/-- Source: DL 141/1988 [corpo] art. 10 n.º 3 (vigor 2008-07-21). During the five years the dwelling may only be
the buyer's permanent residence. -/
def useLawful (promise acquisition today : Date) (instituteFault permanentResidence : Bool) : Bool :=
  permanentResidence || decide (addMonths (lockStart promise acquisition instituteFault) 60 ≤ today)

/-! ## DL 20/1990 — VAT refunds -/

/-- Source: DL 20/1990 [corpo] art. 1 n.º 1 a) e b) (vigor 2011-01-01). Refund to Church institutions: cult
objects on documents of at least 50 000$00 excluding VAT and wholly for such goods; construction, maintenance and
conservation of the listed buildings on documents of at least 200 000$00 excluding VAT. Amounts in escudos. -/
inductive ChurchPurpose | cultObjects | buildings
def churchRefundEligible (p : ChurchPurpose) (docValueEsc : Nat) (whollyCult : Bool) : Bool :=
  match p with
  | .cultObjects => whollyCult && decide (50000 ≤ docValueEsc)
  | .buildings => decide (200000 ≤ docValueEsc)

/-- Source: DL 20/1990 [corpo] art. 1 n.º 2 (vigor 2011-01-01). The institutions choose either the refund regime
or the benefit of Lei 16/2001 art. 32 n.º 4, under which taxpayers may assign them 0,5 % of the IRS assessed
(milli-percent). -/
def irsQuotaRate : Rate := 500
def churchRegimeValid (refund irsQuota : Bool) : Bool := !(refund && irsQuota)

/-- Source: DL 20/1990 [corpo] art. 2 n.º 1 a) (vigor 2017-01-01). IPSS / SCML buildings: invoices of at least
200 000$00 excluding VAT. -/
def ipssBuildingEligible (invoiceEsc : Nat) : Bool := decide (200000 ≤ invoiceEsc)

/-- Source: DL 20/1990 [corpo] art. 2 n.º 1 b) (vigor 2017-01-01). Depreciable fixed assets (not vehicles):
refund of the VAT on invoices of unit value at least 20 000$00, provided the year's total does not exceed
2 000 000$00 (both excluding VAT). -/
def ipssAssetRefund (invoices : List (Nat × Nat)) (yearTotalEsc : Nat) : Nat :=
  if yearTotalEsc ≤ 2000000 then
    ((invoices.filter (fun i => 20000 ≤ i.1)).map Prod.snd).foldl (· + ·) 0
  else 0

theorem ipssAssetCliff :
    ipssAssetRefund [(2000000, 460000)] 2000000 = 460000 ∧
    ipssAssetRefund [(2000001, 460000)] 2000001 = 0 := by decide

/-- Source: DL 20/1990 [corpo] art. 2 n.º 1 c) e d) (vigor 2017-01-01). New vehicles registered in the
institution's name: refund capped at 500 000$00 (light) or 1 500 000$00 (heavy). -/
inductive Vehicle | light | heavy
def vehicleCap : Vehicle → Nat
  | .light => 500000 | .heavy => 1500000
def vehicleRefund (v : Vehicle) (registeredOwn : Bool) (vatEsc : Nat) : Nat :=
  if registeredOwn then min vatEsc (vehicleCap v) else 0

/-- Source: DL 20/1990 [corpo] art. 2 n.º 1 e) (vigor 2017-01-01). Repairs of own vehicles: refund only if the
year's total of repair invoices does not exceed 100 000$00 excluding VAT. -/
def repairRefund (registeredOwn : Bool) (yearTotalEsc vatEsc : Nat) : Nat :=
  if registeredOwn && yearTotalEsc ≤ 100000 then vatEsc else 0

/-- Source: DL 20/1990 [corpo] art. 2 n.º 2 (vigor 2017-01-01). The vehicle benefit is used for one vehicle per
category, again only four years after the previous purchase, unless theft or serious accident is proven and the
Minister authorizes a shorter period. -/
def vehicleBenefitAvailable (previous : Option Date) (today : Date) (theftOrAccident ministerAuthorized : Bool) :
    Bool :=
  match previous with
  | none => true
  | some p => decide (addMonths p 48 ≤ today) || (theftOrAccident && ministerAuthorized)

/-- Source: DL 20/1990 [corpo] art. 3 n.º 3 e 6 (vigor 2011-01-01). The request is filed within one year of the
date of the document and is valid only after the confirming declaration of the supervising authority. -/
def requestTimely (doc filed : Date) : Bool := decide (filed ≤ passaFim (addMonths doc 12))
def requestValid (doc filed : Date) (confirmed : Bool) : Bool := requestTimely doc filed && confirmed

example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (requestTimely ⟨2025, 11, 15⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 20/1990 [corpo] art. 3 n.º 4 (vigor 2011-01-01). Requests for art. 2 n.º 1 b) are filed in January
or February and cover only the operations of the previous year. -/
def assetRequestWindow (operationYear : Nat) (filed : Date) : Bool :=
  let fevereiro := Date.daysInMonth (operationYear + 1) 2
  decide (⟨operationYear + 1, 1, 1⟩ ≤ filed) &&
    decide (filed ≤ passaFim ⟨operationYear + 1, 2, fevereiro⟩)

/-- 28 February 2027 is a Sunday. -/
example : [⟨2027, 3, 1⟩, ⟨2027, 3, 2⟩].map (assetRequestWindow 2026) = [true, false] := by
  decide +kernel

theorem cumulative_window_shortened :
    assetRequestWindow 2025 ⟨2026, 2, 1⟩ = true ∧ requestTimely ⟨2025, 1, 10⟩ ⟨2026, 2, 1⟩ = false := by
  decide +kernel

/-- Source: DL 20/1990 [corpo] art. 4 (vigor 2007-01-01). The originals are kept for four years. -/
def mayDiscardOriginals (request today : Date) : Bool := decide (addMonths request 48 ≤ today)

/-- Source: DL 20/1990 [corpo] art. 5 (vigor 2007-01-01). Once granted, the refund is credited at the end of the
three months following receipt; for art. 3 n.º 4 requests, by the end of the following June. -/
def creditDeadline (received : Date) (assetRequest : Bool) : Date :=
  if assetRequest then passaFim ⟨received.y, 6, 30⟩ else passaFim (addMonths received 3)

/-- Three months from 15 August 2026 end on Sunday, 15 November. -/
example : creditDeadline ⟨2026, 8, 15⟩ false = ⟨2026, 11, 16⟩ := by decide +kernel

/-- 30 June 2024 is a Sunday. -/
example : creditDeadline ⟨2024, 2, 1⟩ true = ⟨2024, 7, 1⟩ := by decide +kernel

/-- For requests of January or February the three months, before any passing, end by 30 June. -/
theorem three_months_by_30_june (r : Date) (hm : r.m = 1 ∨ r.m = 2) (hd : r.d ≤ 31) :
    addMonths r 3 ≤ ⟨r.y, 6, 30⟩ := by
  show Date.key _ ≤ Date.key _
  rcases hm with h | h <;>
  · simp [addMonths, Date.key, h]
    omega

/-- For requests of January or February the June date is never the earlier one, also once both ends
pass: `three` and `june` are the day numbers of the two deadlines. -/
theorem june_credit_not_earlier (r : Date) (hm : r.m = 1 ∨ r.m = 2) (hd : r.d ≤ 31) :
    ∃ three june, creditDeadline r false = Date.ofDays three ∧
      creditDeadline r true = Date.ofDays june ∧ three ≤ june := by
  refine ⟨_, _, rfl, rfl, roll_mono _ ?_⟩
  have hmin : min r.d (Date.daysInMonth r.y (r.m + 3)) ≤ 31 := by omega
  rcases hm with h | h <;>
  · simp [addMonths, Date.toDays, h] at hmin ⊢
    omega

/-- Source: DL 20/1990 [corpo] art. 6 n.º 1, 3 e 4 (vigor 1900-01-01). An undue or excess refund `excess` is
deducted from later claims; while an additional assessment is unpaid, nothing is refunded. Returns the amount paid
and the excess still to recover. -/
def nextRefund (claim excess : Nat) (unpaidAssessment : Bool) : Nat × Nat :=
  if unpaidAssessment then (0, excess) else (claim - min claim excess, excess - min claim excess)

theorem refund_conserves (c e : Nat) :
    (nextRefund c e false).1 + (e - (nextRefund c e false).2) = c := by
  unfold nextRefund; simp; omega

/-- Source: DL 20/1990 [corpo] art. 6 n.º 3 (vigor 1900-01-01). An additional assessment is issued when more than
90 days have passed since the undue refund (day number) and the set-off has not been possible. -/
def additionalAssessmentDue (refundDay today : Nat) (setOffPossible : Bool) : Bool :=
  decide (refundDay + 90 < today) && !setOffPossible

/-! ## DL 265/1993 — GNR officers -/

/-- Source: DL 265/1993 [corpo] art. 195 n.º 1 (vigor 2002-02-03). Entry as officer is in the rank of alferes, by
a suitable course, or for graduates admitted by contest, after the training period (tirocínio) passed. -/
def officerEntry (courseCompleted graduateByContest tirocinioPassed : Bool) : Bool :=
  courseCompleted || (graduateByContest && tirocinioPassed)

/-- Source: DL 265/1993 [corpo] art. 195 n.º 3 (vigor 2002-02-03). Seniority of course-trained alferes: 1 October of
the year of completion, anticipated by as many years as the course exceeds five years. -/
def seniorityYearCourse (completionYear courseYears : Nat) : Int :=
  (completionYear : Int) - ((courseYears - 5 : Nat) : Int)

/-- Source: DL 265/1993 [corpo] art. 195 n.º 4 (vigor 2002-02-03). Seniority of graduates admitted by contest:
1 October of the year the tirocínio ended, anticipated or delayed by the difference between five years and the
degree + military preparation (+ internship, for Law and Medicine). -/
def seniorityYearLicenciado (tirocinioYear degreeYears prepYears internshipYears : Nat) (lawOrMedicine : Bool) :
    Int :=
  (tirocinioYear : Int) + 5 - (degreeYears + prepYears + (if lawOrMedicine then internshipYears else 0) : Nat)

theorem course_never_delayed (y n : Nat) : seniorityYearCourse y n ≤ y := by
  unfold seniorityYearCourse; omega

theorem licenciado_can_be_delayed :
    seniorityYearLicenciado 2020 3 1 0 false = 2021 ∧ seniorityYearCourse 2020 4 = 2020 := by decide

/-- Source: DL 265/1993 [corpo] art. 195 n.º 5 (vigor 2002-02-03). Among graduates with the same seniority, order
by the final classification, a weighted mean of degree and tirocínio (weights not given: parameters); ties go to
art. 28 (input `art28Before`). `a` precedes `b`. -/
def licenciadoBefore (wDeg wTir : Nat) (aDeg aTir bDeg bTir : Nat) (art28Before : Bool) : Bool :=
  let fa := wDeg * aDeg + wTir * aTir
  let fb := wDeg * bDeg + wTir * bTir
  decide (fa > fb) || (fa == fb && art28Before)

/-- Source: DL 265/1993 [corpo] art. 196 (vigor 1900-01-01). Minimum effective service for art. 74 n.º 2 a)
(Título II): eight years. -/
def minServiceTitleII : Nat := 8
/-- Source: DL 265/1993 [corpo] art. 228 (vigor 1900-01-01). Minimum effective service for art. 74 n.º 2 a)
(Título III): eight years. -/
def minServiceTitleIII : Nat := 8
/-- Source: DL 265/1993 [corpo] art. 262 (vigor 1900-01-01). Minimum effective service for art. 74 n.º 2 a)
(Título IV): four years. -/
def minServiceTitleIV : Nat := 4

inductive Title | II | III | IV
/-- Source: DL 265/1993 [corpo] art. 196 (vigor 1900-01-01). Source: DL 265/1993 [corpo] art. 228 (vigor
1900-01-01). Source: DL 265/1993 [corpo] art. 262 (vigor 1900-01-01). The art. 74 n.º 2 a) requirement is met
when the complete years of effective service reach the minimum of the military's Title. -/
def minServiceMet (t : Title) (years : Nat) : Bool :=
  match t with
  | .II => decide (minServiceTitleII ≤ years)
  | .III => decide (minServiceTitleIII ≤ years)
  | .IV => decide (minServiceTitleIV ≤ years)

/-- Source: DL 265/1993 [corpo] art. 197 (vigor 1900-01-01). Age limits for passing to the reserve under art. 77
n.º 1 a): licenciatura-trained: coronel 58, other ranks 56; bacharelato-equivalent: tenente-coronel 59, other
ranks 58. -/
inductive Track | licenciatura | bacharelato
inductive Rank | coronel | tenenteCoronel | other
def reserveAge : Track → Rank → Nat
  | .licenciatura, .coronel => 58
  | .licenciatura, _ => 56
  | .bacharelato, .tenenteCoronel => 59
  | .bacharelato, _ => 58

theorem bacharelato_not_lower (r : Rank) : reserveAge .licenciatura r ≤ reserveAge .bacharelato r := by
  cases r <;> decide

/-! ## DL 257/2009 — conservation varieties -/

/-- Source: DL 257/2009 [decreto] art. 7 n.º 3 e 4 (vigor 2011-04-19). Homogeneity based on off-type plants: a
population standard of 10 % and an acceptance probability of at least 90 % (milli-percent). -/
def offTypeTestValid (populationStd acceptanceProb : Rate) : Bool :=
  populationStd == 10000 && decide (90000 ≤ acceptanceProb)

/-- Source: DL 257/2009 [decreto] art. 7 n.º 5 (vigor 2011-04-19). Non-official trial results may be accepted
if carried out under n.º 1-4. -/
def trialAcceptable (official compliesWithRules dgadrAccepts : Bool) : Bool :=
  (official || dgadrAccepts) && compliesWithRules

/-- Source: DL 257/2009 [decreto] art. 8 n.º 2 (vigor 2011-04-19). The director-general decides within 10 days of
the CNPPV opinion. -/
def decisionDeadline (C : Cal) (business : Bool) (opinion : Nat) : Nat :=
  periodEnd C business opinion 10

/-- Ten days from 5 November 2026 end on Sunday, the 15th. -/
example : decisionDeadline calendario false (Date.toDays ⟨2026, 11, 5⟩) =
    Date.toDays ⟨2026, 11, 16⟩ := by
  decide +kernel

/-- Source: DL 257/2009 [decreto] art. 8 n.º 3 (vigor 2011-04-19). Tacit approval when, without notification of
the final decision, 180 calendar days have passed since the application, or 10 days since the CNPPV opinion. -/
def tacitApproval (C : Cal) (business : Bool) (application : Nat) (opinion : Option Nat) (notified : Bool)
    (today : Nat) : Bool :=
  !notified && (decide (roll (ccOpen C) (application + 180) < today) ||
    match opinion with
    | none => false
    | some o => decide (decisionDeadline C business o < today))

/-- The 180th day after 19 May 2026 is Sunday, 15 November: approval only from the 17th. -/
example : ([⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩] : List Date).map (fun t =>
    tacitApproval calendario false (Date.toDays ⟨2026, 5, 19⟩) none false t.toDays) =
    [false, true] := by
  decide +kernel

/-- The 180th day after 18 May 2026 is Saturday, 14 November, which counts: approval on the 15th. -/
example : ([⟨2026, 11, 14⟩, ⟨2026, 11, 15⟩] : List Date).map (fun t =>
    tacitApproval calendario false (Date.toDays ⟨2026, 5, 18⟩) none false t.toDays) =
    [false, true] := by
  decide +kernel

/-- Source: DL 257/2009 [decreto] art. 13 n.º 1, 2 e 6 (vigor 2011-04-19). Seed of a conservation variety is
produced only in its region of origin, or in an approved supplementary region when an environmental problem
prevents certification at origin; seed from a supplementary region is used only in the region of origin. -/
def productionAllowed (inOrigin inApprovedSupplementary envProblemAtOrigin : Bool) : Bool :=
  inOrigin || (inApprovedSupplementary && envProblemAtOrigin)
def useAllowed (fromSupplementary usedInOrigin : Bool) : Bool := !fromSupplementary || usedInOrigin

/-- Source: DL 257/2009 [decreto] art. 13 n.º 4 e 5 (vigor 2011-04-19). The Commission or Member States have 20
business days from receipt of the notification to refer the matter to the Standing Committee; without referral the
DGADR approves the supplementary region. -/
def referralDeadline (C : Cal) (received : Nat) : Nat := addC C.biz received 20
def dgadrMayApprove (C : Cal) (received today : Nat) (referred : Bool) : Bool :=
  !referred && decide (referralDeadline C received < today)

/-- Source: DL 257/2009 [decreto] art. 18 n.º 1 e 2 (vigor 2011-04-19). Per conservation variety of an agricultural
species: marketed seed at most 0,5 % (0,3 % for the listed species) of the seed of the species used in Portugal in
a season, or the quantity for 100 ha if higher. Quantities in the same unit. -/
def varietyRate (listedSpecies : Bool) : Rate := if listedSpecies then 300 else 500
def varietyWithinCap (listedSpecies : Bool) (marketed nationalUse qty100ha : Nat) : Bool :=
  withinRate marketed nationalUse (varietyRate listedSpecies) || decide (marketed ≤ qty100ha)

theorem listed_stricter (m u q : Nat) : varietyWithinCap true m u q = true → varietyWithinCap false m u q = true := by
  simp [varietyWithinCap, withinRate, varietyRate]
  omega

/-- Source: DL 257/2009 [decreto] art. 18 n.º 3 (vigor 2011-04-19). Total of conservation varieties of a species
marketed in Portugal: at most 10 % of the seed of the species used annually, or the quantity for 100 ha if this
is lower. -/
def totalWithinCap (totalMarketed annualUse qty100ha : Nat) : Bool :=
  withinRate totalMarketed annualUse 10000 || decide (totalMarketed ≤ qty100ha)

theorem total_cap_binds :
    varietyWithinCap false 100 1000 100 = true ∧ totalWithinCap (100 + 100) 1000 100 = false := by decide

/-- Source: DL 257/2009 [decreto] art. 18 n.º 4 e 5 (vigor 2011-04-19). Horticultural conservation varieties:
yearly seed at most what is needed for the hectares in annex I; varieties for particular conditions only in small
packages up to the annex II net weight (annex values are parameters). -/
def horticultureWithinCap (seedMarketed seedForAnnexHectares : Nat) : Bool := decide (seedMarketed ≤ seedForAnnexHectares)
def packageLawful (netWeight annexMax : Nat) : Bool := decide (netWeight ≤ annexMax)

/-- Source: DL 257/2009 [decreto] art. 19 n.º 1 (vigor 2011-04-19). Multiplication fields are notified to the
DGADR at the latest 20 days after sowing or planting. -/
def fieldNoticeTimely (sowing notice : Nat) : Bool := decide (notice ≤ ccEnd calendario sowing 20)

/-- Sown on Monday, 2 June 2025: the 20th day is Sunday the 22nd. -/
example : [23, 24].map (fun d => fieldNoticeTimely (Date.toDays ⟨2025, 6, 2⟩)
    (Date.toDays ⟨2025, 6, d⟩)) = [true, false] := by
  decide +kernel

/-- Source: DL 257/2009 [decreto] art. 19 n.º 2 e 3 (vigor 2011-04-19). Producers report output before the
marketing campaign; if the art. 18 limits may be exceeded, the DGADR allocates a quantity to each producer, which
then bounds what each may market. -/
def producerMayMarket (reportedBeforeCampaign capsAtRisk : Bool) (allocation : Nat) (qty : Nat) : Bool :=
  reportedBeforeCampaign && (!capsAtRisk || decide (qty ≤ allocation))

/-- Source: DL 257/2009 [decreto] art. 27 n.º 2 (vigor 2011-04-19). Suppliers report the quantities of varieties
for particular conditions placed on the national market by 31 December of each year. -/
def reportDeadline (year : Nat) : Date := passaFim ⟨year, 12, 31⟩

/-- 31 December 2023 is a Sunday. -/
example : reportDeadline 2023 = ⟨2024, 1, 2⟩ := by decide +kernel

/-! ## DL 150/2019 — ECOMPENSA -/

/-- Source: DL 150/2019 [corpo] art. 15 (vigor 1900-01-01). The managing entity's fee may not exceed the maximum
set by the portaria, which may not exceed 1 % of the amount set off (milli-percent). -/
def feeCapCeiling : Rate := 1000
def feeLawful (fee amount : Cents) (portariaRate : Rate) : Bool :=
  decide (portariaRate ≤ feeCapCeiling) && withinRate fee amount portariaRate

theorem fee_le_one_percent (f a : Cents) (r : Rate) (ha : 0 ≤ a) :
    feeLawful f a r = true → f * 100000 ≤ 1000 * a := by
  unfold feeLawful withinRate feeCapCeiling
  intro h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have : r * a ≤ 1000 * a := Int.mul_le_mul_of_nonneg_right h.1 ha
  exact Int.le_trans h.2 this

/-- Source: DL 150/2019 [corpo] art. 15 (vigor 1900-01-01). The fee is paid equitably by the participating
entities of the operation; read as equal shares: each share times the number of participants equals the fee. -/
def equalShares (fee : Cents) (shares : List Cents) : Bool :=
  shares.all (fun s => s * shares.length == fee)

/-- Source: DL 150/2019 [corpo] art. 17 n.º 2 e 3 (vigor 2023-12-21). The audit may not be done by the platform's
own system auditors; a breach found must be corrected within 30 days at most, after which a new audit is ordered. -/
def auditorEligible (ownSystemsAuditor : Bool) : Bool := !ownSystemsAuditor
def correctionDeadline (C : Cal) (business : Bool) (ordered : Nat) : Nat :=
  periodEnd C business ordered 30

example : correctionDeadline calendario false (Date.toDays ⟨2026, 10, 16⟩) =
    Date.toDays ⟨2026, 11, 16⟩ := by
  decide +kernel

/-- Source: DL 150/2019 [corpo] art. 17 n.º 4 (vigor 2023-12-21). The credentialing is cancelled when the new audit
shows situations not duly corrected and the prior-hearing period has elapsed. -/
def mustCancel (uncorrected hearingElapsed : Bool) : Bool := uncorrected && hearingElapsed

/-- Source: DL 150/2019 [corpo] art. 18 n.º 2 e 3 (vigor 1900-01-01). Coima frames in cents: n.º 2 750-3 000 EUR
(natural persons), 10 000-40 000 EUR (legal persons); n.º 3 350-1 500 EUR and 5 000-25 000 EUR. -/
inductive Grade | serious | lesser
def coimaFrame : Grade → Bool → Cents × Cents
  | .serious, false => (75000, 300000)
  | .serious, true => (1000000, 4000000)
  | .lesser, false => (35000, 150000)
  | .lesser, true => (500000, 2500000)

/-- Source: DL 150/2019 [corpo] art. 18 n.º 2 e 3 (vigor 1900-01-01). Classification: n.º 2 a)-f) are the serious
group (unlicensed management, false information, missing records, admitting ineligible participants, not reporting
insolvency, prohibited credits); n.º 3 a)-i) the lesser group. -/
inductive Infraction
  | unlicensed | falseInfo | noRecords | ineligibleAdmission | insolvencyNotReported | prohibitedCredits
  | impedimentNotReported | insufficientInfo | noReceipt | dataProtection | rulesNotPublished
  | discriminatoryAccess | ineligibleOrders | assignmentNotNotified | auditNotCorrected
def grade : Infraction → Grade
  | .unlicensed | .falseInfo | .noRecords | .ineligibleAdmission | .insolvencyNotReported
  | .prohibitedCredits => .serious
  | _ => .lesser

theorem serious_frames_higher (legal : Bool) :
    (coimaFrame .lesser legal).2 < (coimaFrame .serious legal).2 ∧
    (coimaFrame .lesser legal).1 < (coimaFrame .serious legal).1 := by
  cases legal <;> decide

/-- Source: DL 150/2019 [corpo] art. 21 (vigor 2023-12-21). Proceeds of coimas: 60 % to the State, 40 % to the
CNCS (b) revoked). -/
def stateShare : Rate := 60000
def cncsShare : Rate := 40000

theorem split_total : stateShare + cncsShare = 100000 := by decide

end Law.Acts.Varios.P1823
