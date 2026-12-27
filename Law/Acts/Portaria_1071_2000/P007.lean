import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 1071/2000 (aid regime for the modernisation of fishing vessels), part 7

## Articles formalized
[decreto] 5 (special access conditions: licence and two years of activity, age under 30 unless work/safety project,
no start before the application except studies of art. 7 n.º 2 a) done in the six months before), 6 (excluded
projects: minimum investment 1 500 € / 10 000 € by length, 50 % cap against an identical new vessel cumulated over
five years, vessels built with public aid less than five years ago), 7 (eligible categories, 6 % general-expense
cap, tonnage re-measurement, annex II ceiling), 8 (ineligible expenses), 9 (final score AF, 50-point exclusion,
simplified formula below 50 000 € or safety-only projects, two regional groups), 10 (40 % grant split 5 % / 35 %,
PME 10 % repayable uplift, zero-rate loan schedules 3+3 / 2+2 years, exceptional 8 / 6 years, counted from payment),
11 (15-day reply deadline, lapse unless non-imputability shown in the same period), 12 (120-day decision deadline,
interrupted by requests), 13 (30-day contract deadline with 15-day excuse, payment conditions: 25 % first
installment, last installment at least 20 %, repayable after grant), 14 (pro rata temporis corrections within five
years), 15 (promoter obligations with deadlines: 180 days / one year, five-year insurance and non-alienation,
one-year report, 30 June fiscal copies).
Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`). Percentages are kept exact (scaled by 10⁵) where
  compared, and floored to the cent only where an amount is produced (the text does not say how to round).
* Scores of art. 9 are natural numbers (the scale is in annex III, not in the DB text); AF is computed in tenths of a
  point (`10·AF = 3 AE + 3 AT + 4 AS`).
* Lengths in centimetres (12 m = 1200 cm). Vessel age in whole years.
* Day periods are counted as consecutive calendar days with `Date.addDays` (the portaria gives no
  counting rule), except in art. 15 a) (below). The five years of art. 14 and the loan term of
  art. 10 n.º 7 end on the corresponding day, or on the last day of the month when there is none
  (DL 47344/1966 [anexo] art. 279 c), `Law.Prazos.addMonths`). The five years are durations and do
  not pass from a Sunday or holiday; the last repayment is an act, and passes (art. 279 e),
  `passaFim`).
* The years of arts. 6 n.º 1 c) and 15 a), g), i) and j) also end with `addMonths`, and «seis meses
  antes» (art. 5 c)) is `Law.Prazos.mesesAntes`: five years from 29 February end on 28 February.
* «há menos de cinco anos» (art. 6 n.º 1 c)) is time gone by: on the fifth anniversary the vessel
  is no longer that new. «Durante um período de cinco anos» (art. 15 i)) is a duration that includes
  the anniversary (Código Civil, art. 279 c)): a sale without authorisation is free only after it.
  The other reading, in each case: the anniversary falls on the other side.
* Art. 15 a) and j): to start within 180 days, to complete within one year and to deliver the report
  within one year are periods for an act, and pass from a Sunday or holiday (DL 47344/1966 [anexo]
  art. 279 e), `fimDoPrazo`, `passaFim`). The other reading: they end on the corresponding day.
  30 June, for the fiscal returns (art. 15 l)), passes in the same way.
* 7 n.º 2 a): "6 % das despesas elegíveis" is read as 6 % of the art. 7 n.º 1 expenses (the base), since including
  the general expenses themselves would be circular; guarantee costs share the same 6 % cap.
* 12 n.º 4: "interrompido" is read as interruption in the technical sense (the 120 days restart from the reply);
  `decisao_interrupcao_ge_suspensao` shows this never gives less time than a suspension reading.
* 14: the pro rata factor is the part of the five years not yet elapsed (remaining days / days in the five years);
  n.º 1 is read as reducing the annex II ceiling by the prior eligible expenses times that factor.
* Judgement elements (dispensable equipment, adequate documentation, "não imputável", "devidamente fundamentado",
  IFOP uplift granted under "poderá") are `Bool` inputs.

## Notes (not findings)
* Art. 9 n.º 4 drops AE for investment "inferior a 50000 euros", while art. 10 n.º 4 uses the short loan schedule for
  investment "igual ou inferior a (euro) 50000": a project of exactly 50 000 € needs AE but gets the short schedule.
  Different purposes, no conflict (`exatamente_50000`).
* Art. 10 n.º 5 extends the maximum term to 8 / 6 years but does not split it into grace and repayment periods.
* Art. 13 n.º 6 (last installment at least 20 %) caps all earlier installments at 80 % of the aid even when the
  investment is further executed (`antes_ultima_max_80`).
* Art. 11 and 12 still name DGPA and IFADAP; 10 n.º 5-6 (as amended) names IFAP, I. P. Organisational, not modelled.

## Findings
None.

## Left out
Annex II ceilings (quadros 1 and 2) and annex III scoring grids are not in the batch text: `annexMax` and the AE / AT /
AS scores are inputs. The PME definition of annex IV is an input. Art. 15 b)-f), h), m) are qualitative obligations
(Bool inputs). The obligations of art. 8 of DL 224/2000 are not modelled.
-/

namespace Law.Acts.Portaria_1071_2000.P007

open Law
open Law.Prazos (addMonths fimDoPrazo mesesAntes passaFim)

/-- `r` milli-percent of `x` cents, floored to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## Art. 5 — special access conditions -/

structure AccessInput where
  licensed : Bool
  fishedLastTwoYears : Bool
  vesselAgeYears : Nat
  /-- The modernisation concerns the improvement of working and safety conditions. -/
  workSafetyProject : Bool
  applicationDate : Date
  /-- Some execution (other than studies) started before the application. -/
  worksStartedBefore : Bool
  /-- Date of the art. 7 n.º 2 a) studies made before the application, if any. -/
  studiesBefore : Option Date

/-- Source: Portaria 1071/2000 [decreto] art. 5 (vigor 1900-01-01). Special access conditions a), b), c). -/
def accessOk (i : AccessInput) : Bool :=
  i.licensed && i.fishedLastTwoYears
  && (decide (i.vesselAgeYears < 30) || i.workSafetyProject)
  && !i.worksStartedBefore
  && (match i.studiesBefore with
      | none => true
      | some s => decide (mesesAntes i.applicationDate 6 ≤ s) && decide (s ≤ i.applicationDate))

/-- Six months before 31 August 2026 is 28 February: a study of that day counts. -/
example : [27, 28].map (fun d => accessOk ⟨true, true, 10, false, ⟨2026, 8, 31⟩, false,
    some ⟨2026, 2, d⟩⟩) = [false, true] := by
  decide

/-- A vessel of 30 years or more is admitted only for work/safety projects. -/
theorem old_vessel_only_safety (i : AccessInput) (h : 30 ≤ i.vesselAgeYears) (hok : accessOk i = true) :
    i.workSafetyProject = true := by
  unfold accessOk at hok
  cases hw : i.workSafetyProject
  · have : decide (i.vesselAgeYears < 30) = false := by simp; omega
    simp [this, hw] at hok
  · rfl

/-! ## Art. 6 — excluded projects -/

structure ProjectInput where
  /-- Global investment value. -/
  investment : Cents
  /-- Length overall in centimetres. -/
  lengthCm : Nat
  /-- Eligible cost of an identical new vessel. -/
  newVesselCost : Cents
  /-- Eligible expenses of applications supported in the last five years (n.º 2). -/
  priorEligible5y : Cents
  builtWithPublicAid : Bool
  constructionDate : Date
  applicationDate : Date

/-- Source: Portaria 1071/2000 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). Minimum global investment: 1 500 € up to
12 m overall, 10 000 € for the others. -/
def minInvestment (lengthCm : Nat) : Cents := if lengthCm ≤ 1200 then 150000 else 1000000

/-- Source: Portaria 1071/2000 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). Investment above 50 % of the eligible
cost of an identical new vessel; n.º 2: cumulated with the eligible expenses supported in the last five years. -/
def over50 (p : ProjectInput) : Bool :=
  decide (scaled (p.investment + p.priorEligible5y) 100000 > scaled p.newVesselCost 50000)

/-- Source: Portaria 1071/2000 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The project is excluded under a), b) or c)
(c: vessel built with public aid less than five years before the application). -/
def excluded (p : ProjectInput) : Bool :=
  decide (p.investment < minInvestment p.lengthCm) || over50 p
  || (p.builtWithPublicAid && decide (p.applicationDate < addMonths p.constructionDate 60))

/-- Built on 29 February 2024: on 28 February 2029 it is no longer less than five years old. -/
example : [27, 28].map (fun d => excluded ⟨2000000, 1500, 10000000, 0, true, ⟨2024, 2, 29⟩,
    ⟨2029, 2, d⟩⟩) = [true, false] := by
  decide

/-- Source: Portaria 1071/2000 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Splitting a project over several
applications within five years does not escape the 50 % cap: the cumulated amount is tested. -/
theorem split_does_not_evade (inv prior cost : Cents) (len : Nat) (c a : Date) (b : Bool)
    (h : 2 * (inv + prior) > cost) :
    over50 ⟨inv, len, cost, prior, b, c, a⟩ = true := by
  unfold Cents at *
  simp only [over50, scaled, decide_eq_true_eq]; omega

/-- Cliff at 12 m: 1 cm more raises the minimum investment from 1 500 € to 10 000 €. -/
theorem min_investment_cliff : minInvestment 1200 = 150000 ∧ minInvestment 1201 = 1000000 := by decide

/-! ## Art. 7 and 8 — eligible and ineligible expenses -/

/-- Source: Portaria 1071/2000 [decreto] art. 7 n.º 1 (vigor 2001-02-03). Eligible expense categories. -/
inductive Category
  | casco | propulsor | hidraulico | processamentoPescado | eletrico | eletronico | auxiliar | seguranca
  deriving DecidableEq, Repr

structure Expense where
  category : Option Category
  /-- Routine maintenance (painting, periodic maintenance, repairs). -/
  maintenance : Bool
  /-- Carried out separately from any modernisation or conversion. -/
  separateFromModernisation : Bool
  dispensable : Bool
  secondHand : Bool
  /-- Fiscal depreciation period in years allowed by tax law. -/
  depreciationYears : Nat
  fishingGear : Bool
  recoverableVAT : Bool
  documented : Bool
  financingOrWorkingCapital : Bool

/-- Source: Portaria 1071/2000 [decreto] art. 8 (vigor 1900-01-01). Ineligible expenses a) to h). -/
def ineligible (e : Expense) : Bool :=
  (e.maintenance && e.separateFromModernisation) || e.dispensable || e.secondHand
  || decide (e.depreciationYears ≤ 1) || e.fishingGear || e.recoverableVAT || !e.documented
  || e.financingOrWorkingCapital

/-- Source: Portaria 1071/2000 [decreto] art. 7 n.º 1 (vigor 2001-02-03). An expense in a listed category and not
excluded by art. 8. -/
def eligibleExpense (e : Expense) : Bool := e.category.isSome && !ineligible e

/-- Source: Portaria 1071/2000 [decreto] art. 7 n.º 2 a) (vigor 2001-02-03). General expenses (studies, contingencies,
guarantee costs) eligible up to 6 % of the eligible expenses. -/
def generalCap (base : Cents) : Cents := pct base 6000

/-- Source: Portaria 1071/2000 [decreto] art. 7 n.º 2 and n.º 3 (vigor 2001-02-03). Total eligible expenses: base,
capped general expenses, tonnage re-measurement cost, all under the annex II ceiling `annexMax`. -/
def eligibleTotal (base general tonnage annexMax : Cents) : Cents :=
  min (base + min general (generalCap base) + tonnage) annexMax

theorem eligibleTotal_le_annex (b g t m : Cents) : eligibleTotal b g t m ≤ m := by
  unfold eligibleTotal; exact Int.min_le_right _ _

/-! ## Art. 9 — selection -/

/-- Source: Portaria 1071/2000 [decreto] art. 9 n.º 4 (vigor 1900-01-01). AE is dispensed for investment below
50 000 € or safety-only applications. -/
def simplified (investment : Cents) (safetyOnly : Bool) : Bool := decide (investment < 5000000) || safetyOnly

/-- Source: Portaria 1071/2000 [decreto] art. 9 n.º 1 and n.º 4 (vigor 1900-01-01). Final score AF in tenths:
0,3 AE + 0,3 AT + 0,4 AS, or 0,4 AT + 0,6 AS in the simplified case. -/
def af10 (investment : Cents) (safetyOnly : Bool) (ae tech as : Nat) : Nat :=
  if simplified investment safetyOnly then 4 * tech + 6 * as else 3 * ae + 3 * tech + 4 * as

/-- Source: Portaria 1071/2000 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Excluded below 50 points. -/
def selected (investment : Cents) (safetyOnly : Bool) (ae tech as : Nat) : Bool :=
  decide (500 ≤ af10 investment safetyOnly ae tech as)

/-- Source: Portaria 1071/2000 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Two ranking groups. -/
inductive Group | lisboaValeTejo | restoContinente deriving DecidableEq, Repr

/-- Weights sum to one: an application scoring at least 50 in every component is never excluded. -/
theorem all_50_selected (inv : Cents) (s : Bool) (ae tech as : Nat) (h1 : 50 ≤ ae) (h2 : 50 ≤ tech) (h3 : 50 ≤ as) :
    selected inv s ae tech as = true := by
  unfold selected af10; split <;> simp <;> omega

/-- Cliff at 50 000 €: with AE = 0, AT = AS = 50 the application passes at 49 999,99 € and fails at 50 000 €. -/
theorem af_cliff_50000 : selected 4999999 false 0 50 50 = true ∧ selected 5000000 false 0 50 50 = false := by
  decide

/-! ## Art. 10 — nature and amount of support -/

/-- Source: Portaria 1071/2000 [decreto] art. 10 n.º 2 (vigor 2013-08-03). Non-repayable grant: 40 % of eligible
expenses, State 5 % and IFOP 35 %. -/
def grantState (eligible : Cents) : Int := scaled eligible 5000
def grantIFOP (eligible : Cents) : Int := scaled eligible 35000
/-- Source: Portaria 1071/2000 [decreto] art. 10 n.º 2 (vigor 2013-08-03). Total grant, exact (10⁻⁵ cent). -/
def grantTotal (eligible : Cents) : Int := scaled eligible 40000

theorem grant_split (e : Cents) : grantState e + grantIFOP e = grantTotal e := by
  simp [grantState, grantIFOP, grantTotal, scaled]; omega

/-- Source: Portaria 1071/2000 [decreto] art. 10 n.º 3 (vigor 2013-08-03). PME uplift: repayable 10 % of eligible
investment, if the applicant is a PME (annex IV) and the uplift is granted ("poderá"). -/
def repayable (eligible : Cents) (pme granted : Bool) : Int :=
  if pme && granted then scaled eligible 10000 else 0

/-- Loan schedule in years: grace, repayment, maximum term. -/
structure Schedule where
  grace : Nat
  repayment : Nat
  maxTerm : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 1071/2000 [decreto] art. 10 n.º 4 and n.º 5 (vigor 2013-08-03). Zero-rate loan: above 50 000 €
3 + 3 years (max 6), otherwise 2 + 2 (max 4); on a justified request to IFAP the maximum becomes 8 / 6 years. -/
def schedule (investment : Cents) (justifiedRequest : Bool) : Schedule :=
  if investment > 5000000 then ⟨3, 3, if justifiedRequest then 8 else 6⟩
  else ⟨2, 2, if justifiedRequest then 6 else 4⟩

/-- Source: Portaria 1071/2000 [decreto] art. 10 n.º 7 (vigor 2013-08-03). The term runs from the date the subsidy is
paid; latest final repayment date. -/
def finalRepaymentBy (paymentDate : Date) (investment : Cents) (justifiedRequest : Bool) : Date :=
  passaFim (addMonths paymentDate (12 * (schedule investment justifiedRequest).maxTerm))

/-- Paid on 29 February 2024, a term of six years ends on Thursday, 28 February 2030. Paid on 31
March 2024, it ends on Sunday, 31 March 2030, and passes to 1 April. -/
example : [⟨2024, 2, 29⟩, ⟨2024, 3, 31⟩].map (finalRepaymentBy · 5000000 true) =
    [⟨2030, 2, 28⟩, ⟨2030, 4, 1⟩] := by
  decide +kernel

/-- In the ordinary schedule grace plus repayment exhausts the maximum term; the exception adds two years. -/
theorem schedule_props (inv : Cents) :
    (schedule inv false).grace + (schedule inv false).repayment = (schedule inv false).maxTerm ∧
    (schedule inv true).maxTerm = (schedule inv false).maxTerm + 2 := by
  unfold schedule; split <;> simp

/-- At exactly 50 000 €: AE required (art. 9 n.º 4) yet the short loan schedule applies (art. 10 n.º 4). -/
theorem exatamente_50000 : simplified 5000000 false = false ∧ schedule 5000000 false = ⟨2, 2, 4⟩ := by decide

/-! ## Art. 11 — applications -/

/-- Source: Portaria 1071/2000 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Reply deadline: 15 days unless another is
fixed. -/
def replyDays (fixed : Option Nat) : Nat := fixed.getD 15

/-- Source: Portaria 1071/2000 [decreto] art. 11 n.º 4 (vigor 1900-01-01). The application is treated as withdrawn
when no reply arrives in time, unless the promoter shows within that period that the failure is not imputable. -/
def withdrawn (request : Date) (fixed : Option Nat) (reply : Option Date)
    (nonImputableShownInTime : Bool) : Bool :=
  let dl := request.addDays (replyDays fixed)
  let replied := match reply with
    | some r => decide (r ≤ dl)
    | none => false
  !replied && !nonImputableShownInTime

/-! ## Art. 12 — decision deadline (day numbers) -/

/-- Source: Portaria 1071/2000 [decreto] art. 12 n.º 4 (vigor 1900-01-01). 120 days from the complete application;
interruption reading: a request restarts the 120 days from the reply (day numbers). -/
def decisionDeadline (submission : Nat) (lastReply : Option Nat) : Nat :=
  match lastReply with
  | none => submission + 120
  | some r => max submission r + 120

/-- Alternative suspension reading: the days between request and reply are added. -/
def decisionDeadlineSusp (submission request reply : Nat) : Nat := submission + 120 + (reply - request)

theorem decisao_interrupcao_ge_suspensao (s q r : Nat) (h1 : s ≤ q) (h2 : q ≤ r) :
    decisionDeadlineSusp s q r ≤ decisionDeadline s (some r) := by
  simp [decisionDeadlineSusp, decisionDeadline]; omega

/-! ## Art. 13 — award and payment -/

/-- Source: Portaria 1071/2000 [decreto] art. 13 n.º 1 and n.º 2 (vigor 1900-01-01). The right to aid is lost if the
contract is not signed within 30 days of receiving the award notice, unless non-imputability is proven in the 15
following days. -/
def aidLost (noticeReceived : Date) (contractSigned : Option Date) (nonImputableProof : Option Date) : Bool :=
  let dl := noticeReceived.addDays 30
  let signedInTime := match contractSigned with
    | some c => decide (c ≤ dl)
    | none => false
  let excused := match nonImputableProof with
    | some p => decide (p ≤ dl.addDays 15)
    | none => false
  !signedInTime && !excused

structure PaymentInput where
  taxRegular : Bool
  socialSecurityRegular : Bool
  proofOfExpenses : Bool
  /-- Investment executed so far and total investment. -/
  executed : Cents
  totalInvestment : Cents
  /-- Aid already paid, aid of this installment, total aid. -/
  paidBefore : Cents
  installment : Cents
  aid : Cents
  isFirst : Bool
  isLast : Bool
  /-- For a repayable-subsidy installment: the grant has been fully paid. -/
  isRepayable : Bool
  grantFullyPaid : Bool

/-- Source: Portaria 1071/2000 [decreto] art. 13 n.º 3 a n.º 7 (vigor 1900-01-01). An installment may be paid: tax and
social security regular, expenses proven, first one only after 25 % execution, cumulative aid proportional to
execution, last at least 20 % of the aid (so earlier ones leave at least 20 %), repayable after the grant. -/
def installmentOk (p : PaymentInput) : Bool :=
  p.taxRegular && p.socialSecurityRegular && p.proofOfExpenses
  && (!p.isFirst || decide (scaled p.executed 100000 ≥ scaled p.totalInvestment 25000))
  && decide ((p.paidBefore + p.installment) * p.totalInvestment ≤ p.aid * p.executed)
  && (if p.isLast then decide (scaled p.installment 100000 ≥ scaled p.aid 20000)
      else decide (scaled (p.paidBefore + p.installment) 100000 ≤ scaled p.aid 80000))
  && (!p.isRepayable || p.grantFullyPaid)

theorem antes_ultima_max_80 (p : PaymentInput) (h : installmentOk p = true) (hl : p.isLast = false) :
    5 * (p.paidBefore + p.installment) ≤ 4 * p.aid := by
  simp only [installmentOk, hl, scaled, Bool.and_eq_true, decide_eq_true_eq, Bool.false_eq_true,
    if_false] at h
  unfold Cents at *; omega

/-! ## Art. 14 — financial corrections -/

/-- Fraction of the five years not elapsed between `start` and `event`, as (remaining days, total days). -/
def remainingFraction (start event : Date) : Nat × Nat :=
  let endD := (addMonths start 60).toDays
  (endD - event.toDays, endD - start.toDays)

/-- Works ended on 29 February 2024: the five years end on 28 February 2029, after 1826 days. -/
example : remainingFraction ⟨2024, 2, 29⟩ ⟨2029, 2, 28⟩ = (0, 1826) := by
  decide +kernel

/-- Source: Portaria 1071/2000 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Annex II ceiling reduced pro rata temporis
when modernisation aid was granted less than five years before (from end of works to new application). -/
def reducedCeiling (annexMax priorEligible : Cents) (endOfWorks newApplication : Date) : Cents :=
  let (rem, tot) := remainingFraction endOfWorks newApplication
  if tot = 0 then annexMax else annexMax - priorEligible * rem / tot

/-- Source: Portaria 1071/2000 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Pro rata repayment when the vessel leaves the
Community fleet register before five years from the end of the modernisation works. -/
def repayment (aid : Cents) (endOfWorks removal : Date) : Cents :=
  let (rem, tot) := remainingFraction endOfWorks removal
  if tot = 0 then 0 else aid * rem / tot

/-- Removal after five years owes nothing. -/
theorem repayment_after_5y (aid : Cents) (e r : Date) (h : (addMonths e 60).toDays ≤ r.toDays) :
    repayment aid e r = 0 := by
  simp only [repayment, remainingFraction]
  have : (addMonths e 60).toDays - r.toDays = 0 := by omega
  rw [this]; split <;> simp

/-! ## Art. 15 — promoter obligations -/

structure ObligationsInput where
  contractDate : Date
  executionStart : Date
  /-- Material conclusion of the project / works. -/
  conclusion : Date
  /-- Hull insurance in force from `insuranceFrom` until `insuranceUntil`. -/
  insuranceFrom : Date
  insuranceUntil : Date
  /-- Sale of the vessel, and whether the manager authorised it beforehand. -/
  sale : Option Date
  saleAuthorised : Bool
  reportDate : Option Date
  /-- Qualitative obligations b)-f), h), m). -/
  otherObligations : Bool

/-- Source: Portaria 1071/2000 [decreto] art. 15 a) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 e) (vigor 1900-01-01). Start within 180 days and complete within one year of the contract. -/
def executionOk (o : ObligationsInput) : Bool :=
  decide (o.executionStart ≤ fimDoPrazo o.contractDate 180) &&
    decide (o.conclusion ≤ passaFim (addMonths o.contractDate 12))

/-- 180 days from 7 October 2025 end on Easter Sunday, 5 April 2026: a start of Monday is in
time. -/
example : [6, 7].map (fun d => executionOk ⟨⟨2025, 10, 7⟩, ⟨2026, 4, d⟩, ⟨2026, 6, 1⟩,
    ⟨2026, 6, 1⟩, ⟨2031, 6, 1⟩, none, false, none, true⟩) = [true, false] := by
  decide +kernel

/-- The year from a contract of 9 August 2025 ends on a Sunday: completion on the 10th is in
time. -/
example : [10, 11].map (fun d => executionOk ⟨⟨2025, 8, 9⟩, ⟨2025, 9, 1⟩, ⟨2026, 8, d⟩,
    ⟨2026, 8, d⟩, ⟨2031, 8, d⟩, none, false, none, true⟩) = [true, false] := by
  decide +kernel

/-- Source: Portaria 1071/2000 [decreto] art. 15 (vigor 1900-01-01). Obligations a), g) (insurance from conclusion
for five years), i) (no unauthorised sale within five years of conclusion), j) (report within one year of
conclusion) and the qualitative ones. -/
def obligationsOk (o : ObligationsInput) : Bool :=
  executionOk o
  && decide (o.insuranceFrom ≤ o.conclusion)
  && decide (addMonths o.conclusion 60 ≤ o.insuranceUntil)
  && (match o.sale with
      | some s => o.saleAuthorised || decide (addMonths o.conclusion 60 < s)
      | none => true)
  && (match o.reportDate with
      | some r => decide (r ≤ passaFim (addMonths o.conclusion 12))
      | none => false)
  && o.otherObligations

/-- Concluded on 29 February 2024: insurance until 28 February 2029 covers the five years. -/
example : [27, 28].map (fun d => obligationsOk ⟨⟨2023, 10, 2⟩, ⟨2023, 11, 2⟩, ⟨2024, 2, 29⟩,
    ⟨2024, 2, 29⟩, ⟨2029, 2, d⟩, none, false, some ⟨2024, 6, 3⟩, true⟩) = [false, true] := by
  decide +kernel

/-- Concluded on 11 March 2024: a sale without authorisation on the fifth anniversary is still
within the five years. -/
example : [11, 12].map (fun d => obligationsOk ⟨⟨2023, 10, 2⟩, ⟨2023, 11, 2⟩, ⟨2024, 3, 11⟩,
    ⟨2024, 3, 11⟩, ⟨2029, 3, 11⟩, some ⟨2029, 3, d⟩, false, some ⟨2024, 6, 3⟩, true⟩) =
    [false, true] := by
  decide +kernel

/-- The year to report from 9 August 2025 ends on a Sunday: the report of the 10th is in time. -/
example : [10, 11].map (fun d => obligationsOk ⟨⟨2025, 1, 2⟩, ⟨2025, 2, 3⟩, ⟨2025, 8, 9⟩,
    ⟨2025, 8, 9⟩, ⟨2030, 8, 9⟩, none, false, some ⟨2026, 8, d⟩, true⟩) = [true, false] := by
  decide +kernel

/-- Source: Portaria 1071/2000 [decreto] art. 15 l) (vigor 1900-01-01). With repayable aid outstanding, the fiscal
returns of year `y - 1` are due to IFADAP by 30 June of year `y`. -/
def fiscalCopyDue (y : Nat) (repayableOutstanding : Bool) : Option Date :=
  if repayableOutstanding then some (passaFim ⟨y, 6, 30⟩) else none

/-- 30 June 2024 is a Sunday. -/
example : fiscalCopyDue 2024 true = some ⟨2024, 7, 1⟩ := by decide +kernel

end Law.Acts.Portaria_1071_2000.P007
