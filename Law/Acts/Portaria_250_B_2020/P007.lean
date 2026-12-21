import Law.Common

/-!
# Portaria 250-B/2020 (extraordinary social-protection support, 2020), batch 007

## Articles formalized
art. 2 (access: employees whose activity ceased because of the epidemic, independent workers with a drop of at least
40 % of usual services, independent workers already receiving a support of DL 10-A/2020 arts. 26, 28-A or 28-B below
1 IAS; residence in national territory required for all), 3 (1 IAS per month, July to December 2020, effects from
the request date), 4 (the five "desproteção económica e social" situations a) to e)), 7 (enrolment in the
independent-worker regime, declarative duty while paid and 30 months after, IAS as minimum monthly income from the
first quarterly declaration after the start, which months count for the 30-month enrolment, repayment of everything
on withdrawal within at most 12 months without interest, annulment after urgent inspection), 8 (one third of the
contributions during the support, remainder in at most 12 equal monthly instalments from the month after the support
ends without interest, late start when the support replaces DL 10-A/2020 arts. 26 / 28-A, sanctions of n.os 6 and 7),
11 (n.º 4: workers who started activity less than three months before are notified to name the employer),
14 (n.º 3: three-year retention of evidence; n.º 4: urgent inspection exactly in the cases of art. 11 n.º 4),
16 (entry into force the day after publication, 2020-10-24; requests delivered until 2020-09-30 may take effect on
2020-07-01).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`; the IAS is a parameter. Months are absolute indices `year * 12 + (month - 1)` (`monthIx`).
* Art. 2: the three access routes of n.os 1 to 3 are alternatives; n.º 4 (residence) applies to all of them.
  Art. 2 n.º 3 also requires "as condições previstas no presente diploma", kept as a `Bool` input.
* Art. 4 n.º 1: each alínea opens with "Quando", so it is read as a list of alternative situations in which the
  desproteção is deemed verified (`desprotecao`). Alínea c) is a procedural step (a certified declaration of the
  drop of b)); it is encoded as making the certified drop the value tested under b). Under the opposite, cumulative
  reading a) and b) could never hold together for a worker who did not cease activity; `art4_cumulative_stricter`
  shows the readings differ.
* Art. 4 n.º 1 b): "pelo menos 40 %" is tested as `100 * last ≤ 60 * reference` on the declared incomes.
* Art. 3 n.º 1 + art. 16 n.º 2: the support is due for the months from the effect month to December 2020, never
  before July 2020; the effect date is the request date (art. 3 n.º 2) or, by option, 2020-07-01 for a request
  delivered until 2020-09-30.
* Art. 8 n.º 1 "um terço": the statute does not say how to round; we take the integer third (`due / 3`, rounding
  down) and the remainder as deferred, so the two always add up to what is due.
* Art. 7 n.º 4 says which enrolment is relevant "para efeitos de aplicação da redução do período de 30 meses", but
  the size of the reduction is not stated in this article; it is left as a parameter (`reductionMonths`).
* Art. 14 n.º 3 gives no starting point for the three years; the start date is a parameter.

## Findings
* Art. 8 n.º 7: only the reference is wrong. On default the instalments fall due at once, «bem como
  a cessação da isenção de juros prevista no n.º 1», but n.º 1 grants no exemption; it is in n.º 3
  («sem que haja lugar ao pagamento de juros de mora»). The words «isenção de juros» show which rule
  is meant, so the exemption does cease. `art8_7_literal_keeps_exemption` and
  `art8_7_readings_differ` only show what the number cited would give if taken to the letter.

## Notes (not findings)
* Art. 14 n.º 4 sends the urgent inspection to the cases of art. 11 n.º 4 and speaks of "conteúdo da denúncia",
  but art. 11 n.º 4 only provides for a notification to name the employer; no denúncia is mentioned there.
* Art. 16 n.º 1 dates the effects from those of Lei 27-A/2020; that date is outside this batch and is a parameter.
* Art. 8 n.º 5 applies DL 213/2012 art. 8 to the instalment agreements; that regime is not read or encoded here.

## Left out
Art. 4 n.º 2 (means of proof), art. 7 n.os 1, 7, 9 (effects with nothing to compute beyond Bool
flags), art. 11 n.os 1-3, 5 and art. 14 n.os 1-2 (competence and procedure).
-/

namespace Law.Acts.Portaria_250_B_2020.P007

open Law

/-- Absolute month index: `year * 12 + (month - 1)`. -/
def monthIx (y m : Nat) : Nat := y * 12 + (m - 1)

/-! ## Art. 2 — access -/

/-- Facts relevant to access to the support. -/
structure Applicant where
  /-- in "situação de desproteção económica e social" (art. 4) -/
  unprotected : Bool
  /-- ceased activity as an employee (including domestic service) because of the epidemic -/
  employeeCeasedByEpidemic : Bool
  /-- independent worker covered by the independent-worker social security regime -/
  independentCovered : Bool
  /-- independent worker (n.º 3 route does not require current coverage) -/
  independent : Bool
  /-- drop of usual services caused by stoppage, reduction or suspension due to the epidemic, in milli-percent -/
  servicesDrop : Rate
  /-- beneficiary of a support of DL 10-A/2020 art. 26, 28-A or 28-B -/
  otherSupportBeneficiary : Bool
  /-- monthly amount of that other support -/
  otherSupportAmount : Cents
  /-- meets the remaining conditions of the Portaria (art. 2 n.º 3, judgment) -/
  meetsDiplomaConditions : Bool
  /-- resident in national territory -/
  resident : Bool

/-- Source: Portaria 250-B/2020 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Employee route. -/
def route1 (a : Applicant) : Bool := a.unprotected && a.employeeCeasedByEpidemic

/-- Source: Portaria 250-B/2020 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Independent route: drop ≥ 40 %. -/
def route2 (a : Applicant) : Bool :=
  a.unprotected && a.independentCovered && decide (40000 ≤ a.servicesDrop)

/-- Source: Portaria 250-B/2020 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Top-up route: other support below 1 IAS. -/
def route3 (ias : Cents) (a : Applicant) : Bool :=
  a.unprotected && a.independent && a.otherSupportBeneficiary &&
    decide (a.otherSupportAmount < ias) && a.meetsDiplomaConditions

/-- Source: Portaria 250-B/2020 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Access: one route, and resident. -/
def eligible (ias : Cents) (a : Applicant) : Bool :=
  a.resident && (route1 a || route2 a || route3 ias a)

/-- Non-residents never have access, whatever route they meet. -/
theorem nonresident_excluded (ias : Cents) (a : Applicant) (h : a.resident = false) :
    eligible ias a = false := by simp [eligible, h]

/-- Every route requires the desproteção situation. -/
theorem eligible_needs_unprotected (ias : Cents) (a : Applicant) (h : eligible ias a = true) :
    a.unprotected = true := by
  cases hu : a.unprotected <;> simp_all [eligible, route1, route2, route3]

/-! ## Art. 3 and art. 16 — amount, duration, effect date -/

/-- Source: Portaria 250-B/2020 [corpo] art. 16 n.º 1 (vigor 1900-01-01). In force the day after publication
(published 2020-10-23). -/
def entryIntoForce : Date := Date.addDays ⟨2020, 10, 23⟩ 1

example : entryIntoForce = ⟨2020, 10, 24⟩ := by decide

/-- Source: Portaria 250-B/2020 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Requests delivered until this date may
take effect on 2020-07-01. -/
def retroDeadline : Date := ⟨2020, 9, 30⟩

/-- Source: Portaria 250-B/2020 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Effect date: the request date, or
2020-07-01 when the applicant uses art. 16 n.º 2 for a request delivered until 2020-09-30. -/
def effectDate (request : Date) (useRetro : Bool) : Date :=
  if useRetro && decide (request ≤ retroDeadline) then ⟨2020, 7, 1⟩ else request

/-- Source: Portaria 250-B/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Month of 2020 is in the support window
(July to December 2020), counted from the effect month. -/
def monthDue (effect : Date) (y m : Nat) : Bool :=
  y == 2020 && 7 ≤ m && m ≤ 12 && decide (monthIx effect.y effect.m ≤ monthIx y m)

/-- Source: Portaria 250-B/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Number of monthly payments of 1 IAS. -/
def monthsDue (effect : Date) : Nat :=
  ((List.range 6).map (· + 7)).countP (fun m => monthDue effect 2020 m)

/-- Source: Portaria 250-B/2020 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Total support: 1 IAS per month due. -/
def totalSupport (ias : Cents) (effect : Date) : Cents := (monthsDue effect : Int) * ias

/-- The support never exceeds six IAS. -/
theorem monthsDue_le_six (e : Date) : monthsDue e ≤ 6 := by
  unfold monthsDue
  have := List.countP_le_length (p := fun m => monthDue e 2020 m) (l := (List.range 6).map (· + 7))
  simpa using this

/-- A request delivered on 2020-09-30 earns six months with the art. 16 n.º 2 option, four without. -/
theorem retro_option_value :
    monthsDue (effectDate ⟨2020, 9, 30⟩ true) = 6 ∧ monthsDue (effectDate ⟨2020, 9, 30⟩ false) = 4 := by
  decide

/-- Cliff: one day later (2020-10-01) the option is gone and only three months remain (from six). -/
theorem retro_cliff : monthsDue (effectDate ⟨2020, 10, 1⟩ true) = 3 := by decide

/-- A request made once the Portaria is in force (from 2020-10-24) earns at most three months. -/
theorem after_entry_at_most_three (d : Nat) (h1 : 24 ≤ d) (h2 : d ≤ 31) :
    monthsDue (effectDate ⟨2020, 10, d⟩ true) = 3 := by
  have : d ∈ [24, 25, 26, 27, 28, 29, 30, 31] := by
    simp only [List.mem_cons, List.mem_nil_iff, or_false]; omega
  simp only [List.mem_cons, List.mem_nil_iff, or_false] at this
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

/-! ## Art. 4 — desproteção económica e social -/

/-- Facts for art. 4 n.º 1. Months are absolute indices (`monthIx`). -/
structure Situation where
  /-- ceased activity (employee or independent) -/
  ceased : Bool
  /-- month in which activity ceased -/
  ceasedMonth : Nat
  /-- guarantee period for unemployment benefits fulfilled -/
  guaranteePeriodMet : Bool
  /-- is an independent worker -/
  independent : Bool
  /-- income in the last quarterly declaration delivered at the request date -/
  lastDeclared : Cents
  /-- average declared income of 2019, or of the activity period when started less than 12 months ago -/
  referenceAverage : Cents
  /-- art. 4 n.º 1 c) case: organised accounts, exempt from contributions, or no quarterly declaration -/
  cCase : Bool
  /-- income stated in the accountant's certified declaration (c) -/
  certifiedDeclared : Cents
  /-- active enrolment in a social-security or other mandatory regime up to June 2020 -/
  activeEnrolmentToJune2020 : Bool
  /-- income of the month before the request, or mensualised stable income of the last IRS assessment, excluding
  work income -/
  relevantIncome : Cents

/-- Source: Portaria 250-B/2020 [corpo] art. 4 n.º 1 a) (vigor 1900-01-01). Ceased between March and July 2020
without the unemployment guarantee period. -/
def sitA (s : Situation) : Bool :=
  s.ceased && decide (monthIx 2020 3 ≤ s.ceasedMonth) && decide (s.ceasedMonth ≤ monthIx 2020 7) &&
    !s.guaranteePeriodMet

/-- Source: Portaria 250-B/2020 [corpo] art. 4 n.º 1 b) (vigor 1900-01-01). Drop of at least 40 % of declared
income against the reference average; c) substitutes the accountant-certified figure. -/
def sitB (s : Situation) : Bool :=
  let last := if s.cCase then s.certifiedDeclared else s.lastDeclared
  s.independent && decide (100 * last ≤ 60 * s.referenceAverage)

/-- Source: Portaria 250-B/2020 [corpo] art. 4 n.º 1 d) (vigor 1900-01-01). No active enrolment up to June 2020. -/
def sitD (s : Situation) : Bool := !s.activeEnrolmentToJune2020

/-- Source: Portaria 250-B/2020 [corpo] art. 4 n.º 1 e) (vigor 1900-01-01). Income below the support (1 IAS). -/
def sitE (ias : Cents) (s : Situation) : Bool := decide (s.relevantIncome < ias)

/-- Source: Portaria 250-B/2020 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Adopted reading: any listed situation. -/
def desprotecao (ias : Cents) (s : Situation) : Bool := sitA s || sitB s || sitD s || sitE ias s

/-- Cumulative reading (not adopted): every situation at once. -/
def desprotecaoCumulative (ias : Cents) (s : Situation) : Bool := sitA s && sitB s && sitD s && sitE ias s

/-- The cumulative reading implies the adopted one, and is strictly narrower. -/
theorem art4_cumulative_stricter (ias : Cents) :
    (∀ s, desprotecaoCumulative ias s = true → desprotecao ias s = true) ∧
    ∃ s, desprotecao ias s = true ∧ desprotecaoCumulative ias s = false := by
  refine ⟨fun s h => ?_, ?_⟩
  · simp only [desprotecaoCumulative, Bool.and_eq_true] at h
    simp [desprotecao, h.1.1.1]
  · refine ⟨⟨false, 0, false, false, 0, 0, false, 0, false, 0⟩, ?_, ?_⟩ <;>
      simp [desprotecao, desprotecaoCumulative, sitA, sitB, sitD]

/-- The 40 % threshold in b): exactly 40 % counts, 39,99 % (in cents) does not. -/
theorem sitB_threshold :
    sitB ⟨false, 0, false, true, 6000, 10000, false, 0, true, 0⟩ = true ∧
    sitB ⟨false, 0, false, true, 6001, 10000, false, 0, true, 0⟩ = false := by decide

/-! ## Art. 7 — obligations -/

/-- Source: Portaria 250-B/2020 [corpo] art. 7 n.º 2 (vigor 2020-10-24). The declarative duty lasts while the
support is paid and for the 30 following months: last month of the duty, reduced per n.º 4 by a parameter. -/
def declarativeDutyEnd (lastPaidMonth reductionMonths : Nat) : Nat := lastPaidMonth + (30 - reductionMonths)

/-- Source: Portaria 250-B/2020 [corpo] art. 7 n.º 3 (vigor 2020-10-24). Monthly service income relevant for the
declaration: at least 1 IAS, from the quarterly declaration right after the start of the support. -/
def relevantMonthlyIncome (ias declared : Cents) (fromFirstDeclAfterStart : Bool) : Cents :=
  if fromFirstDeclAfterStart then max declared ias else declared

theorem relevantMonthlyIncome_floor (ias d : Cents) : ias ≤ relevantMonthlyIncome ias d true := by
  simp only [relevantMonthlyIncome, if_true]; exact Int.le_max_right d ias

/-- Kind of enrolment in a given month. -/
inductive Enrolment
  | independent
  | generalEmployee
  | domestic (monthlyFullTime : Bool)
  | none
  deriving DecidableEq, Repr

/-- Source: Portaria 250-B/2020 [corpo] art. 7 n.º 5 (vigor 2020-10-24). A month counts towards the 30-month
enrolment in TI, the general employee regime, or domestic service; per n.º 6 domestic only under a monthly
full-time contract. -/
def monthCounts : Enrolment → Bool
  | .independent => true
  | .generalEmployee => true
  | .domestic ft => ft
  | .none => false

/-- Source: Portaria 250-B/2020 [corpo] art. 7 n.º 5 (vigor 2020-10-24). The 30 months are verified only without
interruption: every month of the run counts and the run is at least 30 months. -/
def thirtyMonthsVerified (run : List Enrolment) : Bool := decide (30 ≤ run.length) && run.all monthCounts

/-- One interrupted month (or one part-time domestic month) breaks the 30-month enrolment. -/
theorem interruption_breaks (pre post : List Enrolment) (e : Enrolment) (he : monthCounts e = false) :
    thirtyMonthsVerified (pre ++ e :: post) = false := by
  simp [thirtyMonthsVerified, List.all_append, he]

/-- Source: Portaria 250-B/2020 [corpo] art. 7 n.º 8 (vigor 2020-10-24). Withdrawal during the support: repay the
whole amount paid, within at most 12 months, without default interest. -/
structure Repayment where
  amount : Cents
  maxMonths : Nat
  interest : Cents

/-- Source: Portaria 250-B/2020 [corpo] art. 7 n.º 8 (vigor 2020-10-24). Repayment after withdrawal. -/
def withdrawalRepayment (totalPaid : Cents) : Repayment := ⟨totalPaid, 12, 0⟩

/-- Source: Portaria 250-B/2020 [corpo] art. 7 n.º 10 (vigor 2020-10-24). The n.º 1 enrolment is annulled when the
urgent inspection finds prior employment. -/
def enrolmentAnnulled (urgentInspectionDone priorEmploymentFound : Bool) : Bool :=
  urgentInspectionDone && priorEmploymentFound

/-! ## Art. 8 — deferred contributions -/

/-- Source: Portaria 250-B/2020 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Paid during the support: one third of the
contributions due (rounded down; the statute is silent). -/
def paidDuring (due : Cents) : Cents := due / 3

/-- Source: Portaria 250-B/2020 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Deferred remainder. -/
def deferred (due : Cents) : Cents := due - paidDuring due

theorem paid_plus_deferred (due : Cents) : paidDuring due + deferred due = due := by
  simp only [deferred]; unfold Cents at *; omega

/-- Source: Portaria 250-B/2020 [corpo] art. 8 n.º 2 (vigor 1900-01-01). First month in which the one-third rule
applies: the first support month, or the month after the overlap ends when the support replaces DL 10-A/2020
art. 26 / 28-A. -/
def oneThirdFrom (firstSupportMonth : Nat) (overlapEndMonth : Option Nat) : Nat :=
  match overlapEndMonth with
  | some e => e + 1
  | none => firstSupportMonth

/-- Source: Portaria 250-B/2020 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Instalment plan: starts the month after
the support ends; 1 to 12 equal monthly instalments, no default interest; n.º 4 allows paying in full (n = 1). -/
def planValid (cessationMonth startMonth n : Nat) : Bool :=
  startMonth == cessationMonth + 1 && 1 ≤ n && n ≤ 12

/-- Source: Portaria 250-B/2020 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Last month of a valid plan. -/
def planLastMonth (cessationMonth n : Nat) : Nat := cessationMonth + n

theorem plan_ends_within_12 (c s n : Nat) (h : planValid c s n = true) : planLastMonth c n ≤ c + 12 := by
  simp [planValid] at h; simp [planLastMonth]; omega

/-- Source: Portaria 250-B/2020 [corpo] art. 8 n.º 6 (vigor 1900-01-01). Failure to pay the one third during the
support: the support ends at once and the support received must be returned. -/
def supportToReturnOnOneThirdDefault (paidOneThird : Bool) (supportReceived : Cents) : Cents :=
  if paidOneThird then 0 else supportReceived

/-- How the reference "isenção de juros prevista no n.º 1" in art. 8 n.º 7 is read. -/
inductive Art8_7Reading
  /-- literal: n.º 1, which grants no interest exemption -/
  | literal
  /-- corrective: the exemption of n.º 3 -/
  | corrective
  deriving DecidableEq, Repr

/-- Which numbers of art. 8 grant an interest exemption (only n.º 3). -/
def grantsInterestExemption (n : Nat) : Bool := n == 3

/-- Source: Portaria 250-B/2020 [corpo] art. 8 n.º 7 (vigor 1900-01-01). On default of an instalment the whole
outstanding amount falls due at once and the interest exemption "prevista no n.º 1" ceases. Returns (amount due
now, interest exemption still applies). -/
def onInstalmentDefault (rd : Art8_7Reading) (outstanding : Cents) : Cents × Bool :=
  let referenced := match rd with
    | .literal => 1
    | .corrective => 3
  -- the n.º 3 exemption survives unless the referenced number is the one that grants it
  (outstanding, !(grantsInterestExemption referenced) && grantsInterestExemption 3)

/-- Finding, only as to the reference: the «n.º 1» cited by art. 8 n.º 7 grants no interest
exemption, so taken to the letter it would end none. The exemption of n.º 3 does cease: it is the
only one n.º 7 can mean. -/
theorem art8_7_literal_keeps_exemption (o : Cents) : (onInstalmentDefault .literal o).2 = true := by
  simp [onInstalmentDefault, grantsInterestExemption]

/-- Taking the number cited to the letter or as n.º 3 gives the same accelerated amount but differs
on interest. -/
theorem art8_7_readings_differ (o : Cents) :
    (onInstalmentDefault .literal o).1 = (onInstalmentDefault .corrective o).1 ∧
    (onInstalmentDefault .literal o).2 ≠ (onInstalmentDefault .corrective o).2 := by
  simp [onInstalmentDefault, grantsInterestExemption]

/-! ## Art. 11 n.º 4 and art. 14 -/

/-- Source: Portaria 250-B/2020 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Workers who started activity less than
three months before are notified to name the employer. -/
def mustNameEmployer (monthsSinceStart : Nat) : Bool := decide (monthsSinceStart < 3)

/-- Source: Portaria 250-B/2020 [corpo] art. 14 n.º 4 (vigor 2020-10-24). ACT and ISS start an urgent inspection in
the cases of art. 11 n.º 4. -/
def urgentInspection (monthsSinceStart : Nat) : Bool := mustNameEmployer monthsSinceStart

/-- Art. 7 n.º 9 suspension and n.º 10 annulment are only reachable for workers with under three months of
activity, since only they trigger the urgent inspection. -/
theorem annulment_only_recent_starters (k : Nat) (found : Bool) (h : enrolmentAnnulled (urgentInspection k) found) :
    k < 3 := by
  simp [enrolmentAnnulled, urgentInspection, mustNameEmployer] at h; exact h.1

/-- Source: Portaria 250-B/2020 [corpo] art. 14 n.º 3 (vigor 2020-10-24). Evidence must be kept for three years from
a start date the statute does not fix. -/
def retentionUntil (start : Date) : Date := ⟨start.y + 3, start.m, start.d⟩

end Law.Acts.Portaria_250_B_2020.P007
