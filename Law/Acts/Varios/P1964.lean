import Law.Common
import Law.Prazos.Counting

/-!
# Varios 1964: CGA convergence (Lei 60/2005 as republished by Lei 11/2008), Terceira social supports
# (Lei 9/2016), Casa do Douro regularization (Lei 19/2016), EBF extensions (Lei 21/2021), generic
# medicine price cut (Portaria 1016-A/2008), firefighters' insurance (Portaria 123/2014), electronic
# rent receipts (Portaria 98-A/2015)

## Validity
The annex of Lei 11/2008 republishes Lei 60/2005. Lei 66-B/2012 art. 81 n.º 2 g) revoked art. 3 of
Lei 60/2005 and its annexes I and II, from 2013-01-01 (art. 265), for the subscribers who did not
yet meet the retirement conditions on 2005-12-31. It applies only to requests made after that date
(n.º 5). The DB does not mark this in the republication. For art. 3 and the two annexes this
module formalizes the text before the revocation.

## Articles formalized
* Lei 11/2008 [decreto] art. 2: option for the original Lei 53/2006 regime (started after the
  extinction diploma, before entry into force); licence request in the 60 days after 1 Jan 2008
  (last day 1 Mar 2008, `licence_last_day`); subsidy base = pay at placement.
* Lei 11/2008 [anexo] art. 3 with anexos I and II: retirement age 60,5 → 65 (2006–2015), service
  time 36 → 17 years (2008–2014); n.º 3 route at 65 + RGSS prazo de garantia.
* [anexo] art. 5 with anexo III: P = FS × (P1 + P2), P1 = R·T1/C with R ≤ 12 IAS and T1 ≤ C,
  P2 = RR·T2·N, FS = EMV2006 / EMV(i−1); n.º 4 post-1993 subscribers go to the RGSS formula.
* [anexo] art. 6: survivor pension = 50 % of P1 + RGSS rules applied to P2; post-1993 → RGSS.
* [anexo] art. 7: safeguard of 36 years of service (and 60 of age) at 31 Dec 2005; penalty age from
  anexo I; the n.º 3 "more favourable" alternative until 2014; n.º 5 floor on the full-pension age.
* Lei 9/2016 arts. 3, 4, 6, 7, 8: guarantee periods 180 / 90 days, +20 % unemployment benefits (no
  reduction), +25 % abono de família, +20 % RSI, regulation within 60 days of publication; scope
  (art. 2: residents of Praia da Vitória and Angra do Heroísmo at publication) and end of vigência
  1 Jan 2022 (art. 10) are encoded as the window `lei9Applies`.
* Lei 19/2016 arts. 5 (90-day inventory report; payment by rank), 7 (interest remission and cap
  for public creditors other than Social Security; 30-year instalment plans), 8 (accounts by 31
  March), 9 (30 + 30 days), 11 (workers' credits, 90-day application, prescription from entry into
  force, priority of compensations).
* Lei 21/2021 arts. 2 (EBF extensions to 2025 / 2033 / 2021) and 8 (effects dates; old art. 28 EBF
  for contracts up to 31 Dec 2020).
* Portaria 1016-A/2008 arts. 1 (−30 %, under-5-euro exception, 50 % floor, reference-price
  calendar) and 2 (18 Sep / 1 Oct 2008; corrected prices within 5 business days).
* Portaria 123/2014 art. 3: minimum capitals 280 / 280 RMMG, 0,15 RMMG per day, 110 RMMG.
* Portaria 98-A/2015 arts. 5 (who must issue electronic rent receipts, exemptions, opt-in), 7
  (4-year consultation, 2 years immediate, annulment deadline, notice channel), 10 (presentation
  dates; 30-day correction window for modelo 44).

## Modelling choices and readings
* Money in cents and day counts as `Nat` (all amounts here are non-negative); dates as
  `Date.toDays` numbers; rates in milli-percent. Divisions are floor divisions: none of these texts
  says how to round.
* Lei 60/2005 art. 3: the age (anexo I) and service time (anexo II) are read as cumulative
  conditions; before 2008 the service time is the 36 years named in n.º 2; anexo I has no row
  before 2006 (`none`). Anexo III (C) is in half-years, frozen at 40 from 2013.
* art. 5: T1 is months up to 31 Dec 2005 capped at C (in months, 6·C half-years); N is capped so
  that N plus the years registered up to 2005 do not exceed C (floor in whole years).
* art. 7 n.º 3–4 refer to "a modalidade de redução referida no n.º 2 do artigo 4.º", but art. 4 is
  "(Revogado.)" (revoked by Lei 11/2008 [decreto] art. 11 a), read in this session). The
  alternative is therefore encoded as an `Option` that is `none` in the current text
  (`art7_n3_inert`). Not reported as a finding: EA art. 37-A n.º 4 a) as rewritten by Lei 11/2008
  [decreto] art. 4 carries an alternative reduction "até 31 de Dezembro de 2014", which appears to
  be where that modality went; the reference is stale rather than removing a rule.
* Lei 9/2016 art. 3 and 4 n.º 2 point to DL 220/2006 art. 22 n.º 2 and art. 28 n.º 2, both
  "[Revogado.]"/"(Revogado)" in the current DB text (read this session); the law itself ceased on
  1 Jan 2022, so this is noted only. The base benefit amounts are parameters.
* Portaria 1016-A/2008 art. 1 n.º 3 (50 % floor) is read as limiting the cut, never raising a price
  already below 50 % of the reference (`floorReading` vs `literalFloor`, `floor_readings_differ`).
  n.º 2 is per medicine: exempt only if every presentation is under 5 euros.
* Portaria 98-A/2015 art. 5 n.º 2 b): the forecast test applies only when the previous year's
  category-F income was zero.

## Findings
None.

## Notes (not findings)
* `price_cliff` (Portaria 1016-A/2008 art. 1 n.º 2): a generic at 5,00 € is cut to 3,50 € while one
  at 4,99 € keeps its price; inherent in a threshold exception.
* `receipt_test_backward` (Portaria 98-A/2015 art. 5 n.º 2 b)): one cent of rent last year makes the
  forecast irrelevant, so a landlord expecting large rents can still be exempt; a design choice.
* Portaria 123/2014 art. 3 n.º 2 c)–d) say "até" inside a list of minimums ("não inferiores"): read
  as the per-claim indemnity the policy must cover; only c) uses the "mais elevada" RMMG.
* Lei 60/2005 art. 6 n.º 1 takes 50 % of P1 before the sustainability factor of art. 5 n.º 1.
* Lei 21/2021 art. 8 n.º 2 speaks of "alterações introduzidas pelo artigo anterior"; art. 7 is the
  revocation article. At the DB snapshot only the art. 33 n.º 4–20 extension is still running
  (`only_33_running_at_snapshot`).

## Left out
Portaria 220-A/2010 art. 2 (triaged: organisational). The content of the Lei 53/2006 regimes, the
RGSS formulas, the RGSS prazo de garantia, the OT 10-year yield, IAS, RMMG, the CPPT deadline and the
IRS return deadline are parameters. The competences in Lei 19/2016 art. 5 n.º 1 and 4 are
organisational.
-/

namespace Law.Acts.Varios.P1964

open Law Law.Prazos

/-! ## Lei 11/2008 [decreto] art. 2 -/

/-- Source: Lei 11/2008 [decreto] art. 13 (vigor 1900-01-01). The law produces effects on 1 Jan 2008. -/
def lei11Effects : Date := ⟨2008, 1, 1⟩

/-- Source: Lei 11/2008 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Staff of Lei 53/2006 art. 12 n.º 6 /
art. 13 n.º 9 who started those functions after the extinction diploma was published and by the entry
into force of this law may opt for the original Lei 53/2006 regime. -/
def mayOptOriginalRegime (inGroup : Bool) (startDay extinctionPubDay entryIntoForceDay : Nat) : Bool :=
  inGroup && decide (extinctionPubDay < startDay) && decide (startDay ≤ entryIntoForceDay)

/-- Source: Lei 11/2008 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The licence of Lei 53/2006 art. 32 n.º 12
reaches staff on a nominative list already approved or published (voluntarily or not). -/
def licenceScope (onApprovedOrPublishedList : Bool) : Bool := onApprovedOrPublishedList

/-- Source: Lei 11/2008 [decreto] art. 2 n.º 3 (vigor 1900-01-01). The request is timely in the 60 days
following the production of effects. -/
def licenceRequestTimely (requestDay : Nat) : Bool :=
  decide (lei11Effects.toDays < requestDay) && decide (requestDay ≤ lei11Effects.toDays + 60)

/-- Source: Lei 11/2008 [decreto] art. 2 n.º 3 (vigor 1900-01-01). The subsidy is computed on the gross pay
earned at the date of placement in special mobility. -/
def subsidyBase (grossPayAt : Nat → Nat) (placementDay : Nat) : Nat := grossPayAt placementDay

/-- The last timely day is 1 March 2008 (2008 is a leap year). -/
theorem licence_last_day :
    licenceRequestTimely (Date.toDays ⟨2008, 3, 1⟩) = true ∧
    licenceRequestTimely (Date.toDays ⟨2008, 3, 2⟩) = false := by decide

/-- Later pay changes do not move the subsidy base. -/
theorem subsidy_ignores_later_pay (f g : Nat → Nat) (p : Nat) (h : f p = g p) :
    subsidyBase f p = subsidyBase g p := h

/-! ## Lei 11/2008 [anexo] (Lei 60/2005 republished) art. 3 and annexes -/

/-- Source: Lei 11/2008 [anexo2] art. Anexo I (vigor 1900-01-01). Retirement age in months by year
(none before 2006). Also: Lei 11/2008 [anexo] art. 3 n.º 1 (vigor 1900-01-01). -/
def retirementAgeMonths (y : Nat) : Option Nat :=
  if y < 2006 then none
  else if y ≥ 2015 then some 780
  else some (720 + 6 * (y - 2005))

/-- Source: Lei 11/2008 [anexo3] art. Anexo II (vigor 1900-01-01). Service time in years by year; 36 before
2008 per Lei 11/2008 [anexo] art. 3 n.º 2 (vigor 1900-01-01). -/
def serviceYearsRequired (y : Nat) : Nat :=
  if y < 2008 then 36 else if y = 2008 then 33 else if y = 2009 then 30 else if y = 2010 then 25
  else if y = 2011 then 23 else if y = 2012 then 21 else if y = 2013 then 19 else 17

/-- Source: Lei 11/2008 [anexo4] art. Anexo III (vigor 1900-01-01). C in half-years by year (none before
2006): 36,5 in 2006 rising by 0,5 to 40 in 2013. -/
def cHalfYears (y : Nat) : Option Nat :=
  if y < 2006 then none
  else if y ≥ 2013 then some 80
  else some (73 + (y - 2006))

/-- Source: Lei 11/2008 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Ordinary retirement under the adjusted
age (anexo I) and service time (anexo II), read cumulatively. -/
def ordinaryEligible (y ageMonths serviceYears : Nat) : Bool :=
  match retirementAgeMonths y with
  | none => false
  | some a => decide (a ≤ ageMonths) && decide (serviceYearsRequired y ≤ serviceYears)

/-- Source: Lei 11/2008 [anexo] art. 3 n.º 3 (vigor 1900-01-01). At least 65 years of age and the RGSS
prazo de garantia (parameter `garantia`, in years). -/
def eligibleAt65 (ageMonths contribYears garantia : Nat) : Bool :=
  decide (780 ≤ ageMonths) && decide (garantia ≤ contribYears)

theorem annexI_values :
    retirementAgeMonths 2006 = some 726 ∧ retirementAgeMonths 2010 = some 750 ∧
    retirementAgeMonths 2014 = some 774 ∧ retirementAgeMonths 2015 = some 780 := by decide

theorem annexIII_values : cHalfYears 2006 = some 73 ∧ cHalfYears 2013 = some 80 := by decide

/-- The service requirement never rises (anexo II). -/
theorem service_antitone (y y' : Nat) (h : y ≤ y') :
    serviceYearsRequired y' ≤ serviceYearsRequired y := by
  have le36 : ∀ z, serviceYearsRequired z ≤ 36 := by
    intro z; unfold serviceYearsRequired; repeat' (first | omega | split)
  have ge17 : ∀ z, 17 ≤ serviceYearsRequired z := by
    intro z; unfold serviceYearsRequired; repeat' (first | omega | split)
  by_cases a : y < 2008
  · have : serviceYearsRequired y = 36 := by simp [serviceYearsRequired, a]
    rw [this]; exact le36 y'
  by_cases b : 2014 ≤ y'
  · have : serviceYearsRequired y' = 17 := by
      unfold serviceYearsRequired; repeat' (first | omega | split)
    rw [this]; exact ge17 y
  have hy : y = 2008 ∨ y = 2009 ∨ y = 2010 ∨ y = 2011 ∨ y = 2012 ∨ y = 2013 := by omega
  have hy' : y' = 2008 ∨ y' = 2009 ∨ y' = 2010 ∨ y' = 2011 ∨ y' = 2012 ∨ y' = 2013 := by omega
  rcases hy with rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hy' with rfl | rfl | rfl | rfl | rfl | rfl <;> first | decide | omega

/-- From 2015 on, if the RGSS garantia is at most 17 years, everyone eligible under n.º 1–2 is eligible
under n.º 3 too (with service = contribution years); n.º 3 is the wider route. -/
theorem n3_wider (y a s g : Nat) (hy : 2015 ≤ y) (hg : g ≤ 17) (h : ordinaryEligible y a s = true) :
    eligibleAt65 a s g = true := by
  have hr : retirementAgeMonths y = some 780 := by
    unfold retirementAgeMonths; rw [if_neg (by omega), if_pos hy]
  have hs : serviceYearsRequired y = 17 := by
    unfold serviceYearsRequired; repeat' (first | omega | split)
  simp [ordinaryEligible, hr, hs] at h
  simp [eligibleAt65]; omega

/-! ## art. 5: pension of subscribers enrolled up to 31 Aug 1993 -/

/-- Source: Lei 11/2008 [anexo] art. 5 n.º 1 a) (vigor 1900-01-01). R: relevant pay net of the quota
(milli-percent), capped at 12 IAS. -/
def relevantPay (pay quotaRate ias : Nat) : Nat := min (pay - pay * quotaRate / 100000) (12 * ias)

/-- Source: Lei 11/2008 [anexo] art. 5 n.º 1 a) (vigor 1900-01-01). P1 = R × T1 / C, T1 = months to
31 Dec 2005 capped at C; with C in half-years, T1/C = months / (6·C). -/
def p1 (pay quotaRate ias monthsTo2005 cHalf : Nat) : Nat :=
  relevantPay pay quotaRate ias * min monthsTo2005 (6 * cHalf) / (6 * cHalf)

/-- Source: Lei 11/2008 [anexo] art. 5 n.º 1 b) (vigor 1900-01-01). N: calendar years from 2006 with at
least 120 days of registered pay, capped so that with the years registered to 2005 they reach C. -/
def nYears (densities : List Nat) (yearsTo2005 cHalf : Nat) : Nat :=
  min (densities.filter (fun d => decide (120 ≤ d))).length ((cHalf - 2 * yearsTo2005) / 2)

/-- Source: Lei 11/2008 [anexo] art. 5 n.º 1 b) (vigor 1900-01-01). P2 = RR × T2 × N, no minimum or
maximum (T2 in milli-percent). -/
def p2 (rr t2 n : Nat) : Nat := rr * t2 * n / 100000

/-- Source: Lei 11/2008 [anexo] art. 5 n.º 1-2 (vigor 1900-01-01). P = FS × (P1 + P2), FS =
EMV(2006) / EMV(year before retirement); n.º 3: the year of the determining fact (input). -/
def pensionP (p1v p2v emv2006 emvPrev : Nat) : Nat := (p1v + p2v) * emv2006 / emvPrev

/-- Source: Lei 11/2008 [anexo] art. 5 n.º 1 (vigor 1900-01-01) and n.º 4: the formula applies to those
enrolled up to 31 Aug 1993; later enrolments use the RGSS rules (parameter). -/
def pensionFor (enrolled : Date) (formula rgss : Nat) : Nat :=
  if enrolled ≤ ⟨1993, 8, 31⟩ then formula else rgss

/-- P1 never exceeds 12 IAS, whatever the pay and career. -/
theorem p1_le_12ias (pay q ias m c : Nat) : p1 pay q ias m c ≤ 12 * ias := by
  unfold p1
  have h1 : relevantPay pay q ias ≤ 12 * ias := Nat.min_le_right _ _
  have h2 : min m (6 * c) ≤ 6 * c := Nat.min_le_right _ _
  have h3 : relevantPay pay q ias * min m (6 * c) / (6 * c) ≤ relevantPay pay q ias := by
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm]; exact Nat.mul_le_mul_right _ h2
  omega

/-- When life expectancy at 65 has not fallen since 2006, the factor can only reduce the pension. -/
theorem fs_reduces (a b e0 e : Nat) (h : e0 ≤ e) : pensionP a b e0 e ≤ a + b := by
  unfold pensionP
  apply Nat.div_le_of_le_mul
  rw [Nat.mul_comm e]; exact Nat.mul_le_mul_left _ h

/-! ## art. 6: survivor pension -/

/-- Source: Lei 11/2008 [anexo] art. 6 n.º 1-2 (vigor 1900-01-01). Death after 31 Dec 2005 of a
subscriber (or of a pensioner retired from 2006 under art. 5 n.º 1) enrolled up to 31 Aug 1993:
50 % of P1 plus the RGSS rules applied to P2 (`rgssOnP2`); otherwise the RGSS rules (`rgss`). -/
def survivorPension (enrolled death : Date) (p1v p2v : Nat) (rgssOnP2 : Nat → Nat) (rgss : Nat) : Option Nat :=
  if enrolled ≤ ⟨1993, 8, 31⟩ then
    (if (⟨2005, 12, 31⟩ : Date) < death then some (p1v / 2 + rgssOnP2 p2v) else none)
  else some rgss

/-! ## art. 7: safeguard -/

/-- Source: Lei 11/2008 [anexo] art. 7 n.º 1 (vigor 1900-01-01). 36 years of service and 60 of age by
31 Dec 2005: the regime of that date, whenever retirement is requested. -/
def safeguardN1 (service2005 age2005 : Nat) : Bool := decide (36 ≤ service2005) && decide (60 ≤ age2005)

/-- Source: Lei 11/2008 [anexo] art. 7 n.º 2 (vigor 1900-01-01). 36 years by 31 Dec 2005: early retirement
under EA art. 37-A in the regime of that date, penalties computed on the anexo I age of the year. -/
def safeguardN2 (service2005 : Nat) : Bool := decide (36 ≤ service2005)

/-- Source: Lei 11/2008 [anexo] art. 7 n.º 2 (vigor 1900-01-01). The penalty age is the anexo I age. -/
def safeguardPenaltyAge (y : Nat) : Option Nat := retirementAgeMonths y

/-- Source: Lei 11/2008 [anexo] art. 4 (vigor 1900-01-01). "(Revogado.)": the reduction modality of its
n.º 2 is absent from the current text. -/
def art4n2Modality : Option (Nat → Nat) := none

/-- Source: Lei 11/2008 [anexo] art. 7 n.º 3-4 (vigor 1900-01-01). Early retirement up to 31 Dec 2014:
the art. 4 n.º 2 modality (computed per art. 5 n.º 1 with anexos I and III) when more favourable. -/
def safeguardEarlyPension (retYear ea37A : Nat) (alt : Option (Nat → Nat)) (base : Nat) : Nat :=
  if retYear ≤ 2014 then
    match alt with
    | some f => max ea37A (f base)
    | none => ea37A
  else ea37A

/-- Source: Lei 11/2008 [anexo] art. 7 n.º 5 (vigor 1900-01-01). The full-pension age under n.º 3–4 is
never below the one under the regime in force on 31 Dec 2005. -/
def fullPensionAge (ageN34 age2005regime : Nat) : Nat := max ageN34 age2005regime

theorem n1_imp_n2 (s a : Nat) (h : safeguardN1 s a = true) : safeguardN2 s = true := by
  simp [safeguardN1, safeguardN2] at *; omega

/-- The n.º 3 alternative is never worse when it exists, and inert in the current text. -/
theorem art7_n3_inert (y p b : Nat) : safeguardEarlyPension y p art4n2Modality b = p := by
  unfold safeguardEarlyPension art4n2Modality; split <;> rfl

theorem art7_n3_never_worse (y p b : Nat) (f : Nat → Nat) : p ≤ safeguardEarlyPension y p (some f) b := by
  unfold safeguardEarlyPension; split
  · exact Nat.le_max_left _ _
  · exact Nat.le_refl _

/-! ## Lei 9/2016 (Praia da Vitória and Angra do Heroísmo) -/

/-- Source: Lei 9/2016 [corpo] art. 10 (vigor 2021-01-01). The law ceases on 1 Jan 2022; with art. 2 (residents
at publication) and art. 9 (in force with the OE 2016, parameter). -/
def lei9Applies (residentAtPublication : Bool) (oe2016Start day : Nat) : Bool :=
  residentAtPublication && decide (oe2016Start ≤ day) && decide (day < Date.toDays ⟨2022, 1, 1⟩)

/-- Source: Lei 9/2016 [corpo] art. 3 (vigor 1900-01-01). Guarantee periods of DL 220/2006 art. 22 n.º 1
and n.º 2 reduced to 180 and 90 days (`first` selects n.º 1). -/
def guaranteeDays (first : Bool) : Nat := if first then 180 else 90

/-- Source: Lei 9/2016 [corpo] art. 4 n.º 1-2 (vigor 1900-01-01). Benefits of DL 220/2006 arts. 28 and 30
+20 %, computed on the amount before the art. 28 n.º 2 reduction (which does not apply). -/
def unemploymentBenefit (unreduced : Nat) : Nat := unreduced * 120 / 100

/-- Source: Lei 9/2016 [corpo] art. 6 (vigor 1900-01-01). Abono de família a)-b) +25 %. -/
def abonoFamilia (base : Nat) : Nat := base * 125 / 100

/-- Source: Lei 9/2016 [corpo] art. 7 (vigor 1900-01-01). RSI value +20 %. -/
def rsiValue (base : Nat) : Nat := base * 120 / 100

/-- Source: Lei 9/2016 [corpo] art. 8 (vigor 1900-01-01). Regulation within 60 days of publication
(4 Apr 2016, DR header). -/
def regulationDeadline : Date := Date.addDays ⟨2016, 4, 4⟩ 60

theorem regulation_by_june_3 : regulationDeadline = ⟨2016, 6, 3⟩ := by decide

/-! ## Lei 19/2016 (Casa do Douro) -/

/-- Source: Lei 19/2016 [corpo] art. 16 (vigor 1900-01-01). In force the day after publication (24 Jun
2016, DR header). -/
def lei19Entry : Nat := Date.toDays ⟨2016, 6, 25⟩

/-- Source: Lei 19/2016 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Inventory report with independent audit
within 90 days of the commission's designation. -/
def inventoryReportTimely (designationDay reportDay : Nat) : Bool := decide (reportDay ≤ designationDay + 90)

/-- Source: Lei 19/2016 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Credits are paid by nature: privileged
credits on the proceeds of their encumbered assets before common ones. -/
def paidBefore (aPrivilegedOnAsset bPrivilegedOnAsset : Bool) : Bool := aPrivilegedOnAsset && !bPrivilegedOnAsset

inductive Creditor | socialSecurity | otherPublic | privateParty
  deriving DecidableEq

/-- Source: Lei 19/2016 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Overdue interest of public creditors is
remitted, except Social Security. -/
def overdueInterestDue (c : Creditor) (interest : Nat) : Nat :=
  if c = .otherPublic then 0 else interest

/-- Source: Lei 19/2016 [corpo] art. 7 n.º 2 (vigor 1900-01-01). From entry into force to the end of the
process, future interest of public creditors (except Social Security) is capped at the 10-year OT yield. -/
def futureRate (c : Creditor) (inProcess : Bool) (rate ot10 : Nat) : Nat :=
  if c = .otherPublic && inProcess then min rate ot10 else rate

/-- Source: Lei 19/2016 [corpo] art. 7 n.º 3 a) (vigor 1900-01-01). Instalment agreements of at most
30 years with real guarantees. -/
def instalmentPlanAllowed (years : Nat) (realGuarantee : Bool) : Bool := decide (years ≤ 30) && realGuarantee

theorem social_security_untouched (i r o : Nat) (p : Bool) :
    overdueInterestDue .socialSecurity i = i ∧ futureRate .socialSecurity p r o = r := by
  simp [overdueInterestDue, futureRate]

/-- Source: Lei 19/2016 [corpo] art. 8 (vigor 2020-07-17). Accounts for year y−1 by 31 March of year y. -/
def accountsTimely (y : Nat) (submitted : Date) : Bool := submitted ≤ ⟨y, 3, 31⟩

/-- Source: Lei 19/2016 [corpo] art. 9 n.º 1-2 (vigor 2020-07-17). Final report 30 days after the end of
the process; the fiscal único's opinion and certification within 30 days of receiving it. -/
def finalReportDue (endDay : Nat) : Nat := endDay + 30
def fiscalOpinionDue (receiptDay : Nat) : Nat := receiptDay + 30

/-- With the report delivered on its last day, the whole closing takes at most 60 days. -/
theorem closing_60 (e : Nat) : fiscalOpinionDue (finalReportDue e) = e + 60 := by
  simp [fiscalOpinionDue, finalReportDue]

/-- Source: Lei 19/2016 [corpo] art. 11 n.º 1 c) (vigor 1900-01-01). Application for unemployment benefit
within 90 days (read as counted from the law's entry into force), unless already made. -/
def unemploymentApplicationTimely (alreadyApplied : Bool) (day : Nat) : Bool :=
  alreadyApplied || decide (day ≤ lei19Entry + 90)

/-- Source: Lei 19/2016 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Prescription of the workers' credits runs
from the entry into force, whatever the date of cessation (period: parameter). -/
def prescriptionEnd (_cessationDay period : Nat) : Nat := lei19Entry + period

/-- Source: Lei 19/2016 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Workers' compensations are paid with
priority (general movable and immovable privilege). -/
def workersFirst (isWorkerCompensation : Bool) : Nat := if isWorkerCompensation then 0 else 1

theorem prescription_not_before_entry (c p : Nat) : lei19Entry ≤ prescriptionEnd c p := by
  simp [prescriptionEnd]

/-! ## Lei 21/2021 -/

/-- Source: Lei 21/2021 [corpo] art. 2 n.º 1-3 (vigor 2026-01-01). End of the extended vigência of EBF
provisions (`"33(4-20)"` is art. 33 n.º 4–20 for art. 36-A n.º 13). -/
def ebfExtendedUntil (p : String) : Option Date :=
  if p ∈ ["28", "29", "30", "31", "32-B", "32-C", "52", "53", "54", "55", "59", "63", "64"] then
    some ⟨2025, 12, 31⟩
  else if p = "33(4-20)" then some ⟨2033, 12, 31⟩
  else if p = "58" then some ⟨2021, 12, 31⟩
  else none

def ebfExtendedOn (p : String) (d : Date) : Bool :=
  match ebfExtendedUntil p with
  | some e => decide (d ≤ e)
  | none => false

theorem only_33_running_at_snapshot :
    ebfExtendedOn "33(4-20)" snapshot = true ∧ ebfExtendedOn "28" snapshot = false ∧
    ebfExtendedOn "58" snapshot = false := by decide

/-- Source: Lei 21/2021 [corpo] art. 8 n.º 1-2 (vigor 2023-05-18). Effects date: 1 Jan 2020 for the art. 58
extension and art. 6; 1 Jul 2021 for art. 7; 1 Jan 2021 otherwise. -/
inductive Lei21Part | art2n3 | art6 | art7 | other

def lei21EffectsFrom : Lei21Part → Date
  | .art2n3 => ⟨2020, 1, 1⟩
  | .art6 => ⟨2020, 1, 1⟩
  | .art7 => ⟨2021, 7, 1⟩
  | .other => ⟨2021, 1, 1⟩

/-- Source: Lei 21/2021 [corpo] art. 8 n.º 3 (vigor 2023-05-18). The former art. 28 EBF applies to
contracts concluded by 31 Dec 2020 (even if the request comes later, within the CPPT art. 65 n.º 3 a)
deadline), except to contract changes after 1 Jan 2021. -/
def oldArt28Applies (contract : Date) (requestWithinCppt changeAfter2021 : Bool) : Bool :=
  decide (contract ≤ ⟨2020, 12, 31⟩) && requestWithinCppt && !changeAfter2021

/-! ## Portaria 1016-A/2008 -/

/-- Source: Portaria 1016-A/2008 [corpo] art. 1 n.º 1-3 (vigor 2010-05-26). New PVP in hundredths of a
cent: −30 % for generics approved by 31 Mar 2008 unless every presentation is under 5 euros; the cut
stops at 50 % of the reference price (never raising a price already below it). -/
def floorReading (approved : Date) (presentations : List Nat) (pvp refPrice : Nat) : Nat :=
  if approved ≤ ⟨2008, 3, 31⟩ && !(presentations.all (fun p => decide (p < 500))) then
    max (70 * pvp) (min (100 * pvp) (50 * refPrice))
  else 100 * pvp

/-- Literal n.º 3: never below 50 % of the reference, even if that is above the current PVP. -/
def literalFloor (approved : Date) (presentations : List Nat) (pvp refPrice : Nat) : Nat :=
  if approved ≤ ⟨2008, 3, 31⟩ && !(presentations.all (fun p => decide (p < 500))) then
    max (70 * pvp) (50 * refPrice)
  else 100 * pvp

theorem floor_reading_no_increase (a : Date) (ps : List Nat) (p r : Nat) :
    floorReading a ps p r ≤ 100 * p := by
  unfold floorReading; split <;> omega

theorem floor_readings_differ :
    floorReading ⟨2007, 1, 1⟩ [1000] 1000 3000 = 100000 ∧
    literalFloor ⟨2007, 1, 1⟩ [1000] 1000 3000 = 150000 := by decide

/-- A 5,00 € generic ends at 3,50 €, one at 4,99 € stays at 4,99 €. -/
theorem price_cliff :
    floorReading ⟨2007, 1, 1⟩ [500] 500 0 = 35000 ∧
    floorReading ⟨2007, 1, 1⟩ [499] 499 0 = 49900 := by decide

/-- Source: Portaria 1016-A/2008 [corpo] art. 1 n.º 5 (vigor 2010-05-26). Reference prices approved by
these dates for these entries are not affected. -/
def referenceCalendar : List (Date × Date) :=
  [(⟨2008, 9, 15⟩, ⟨2008, 10, 1⟩), (⟨2008, 12, 15⟩, ⟨2009, 1, 1⟩), (⟨2009, 3, 15⟩, ⟨2009, 4, 1⟩),
   (⟨2009, 6, 15⟩, ⟨2009, 7, 1⟩), (⟨2009, 9, 15⟩, ⟨2009, 10, 1⟩), (⟨2009, 12, 15⟩, ⟨2010, 1, 1⟩),
   (⟨2010, 3, 15⟩, ⟨2010, 4, 1⟩)]

def referencePriceUnaffected (approval entry : Date) : Bool :=
  referenceCalendar.any (fun (a, e) => decide (approval ≤ a) && decide (entry = e))

/-- Source: Portaria 1016-A/2008 [corpo] art. 2 n.º 1-3 (vigor 1900-01-01). Price lists by 18 Sep 2008,
in force by 1 Oct 2008; prices corrected by DGAE in force within 5 business days of receipt. -/
def listTimely (d : Date) : Bool := d ≤ ⟨2008, 9, 18⟩
def listPricesInForceBy : Date := ⟨2008, 10, 1⟩
def correctedPriceDeadline (C : Cal) (receiptDay : Nat) : Nat := addC C.biz receiptDay 5

theorem corrected_at_least_a_week (C : Cal) (r : Nat) : r + 5 ≤ correctedPriceDeadline C r :=
  addC_ge _ _ _

/-! ## Portaria 123/2014 -/

/-- Source: Portaria 123/2014 [corpo] art. 3 n.º 2 (vigor 2025-01-01). Minimum insured capitals per
person: death and permanent invalidity 280 RMMG, temporary incapacity 0,15 × the highest RMMG per
day, treatment 110 RMMG. -/
structure Policy where
  death : Nat
  invalidity : Nat
  dailyIncapacity : Nat
  treatment : Nat

def policyCompliant (pol : Policy) (rmmg rmmgHighest : Nat) : Bool :=
  decide (280 * rmmg ≤ pol.death) && decide (280 * rmmg ≤ pol.invalidity) &&
  decide (15 * rmmgHighest ≤ 100 * pol.dailyIncapacity) && decide (110 * rmmg ≤ pol.treatment)

/-! ## Portaria 98-A/2015 -/

/-- Source: Portaria 98-A/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Holders of category-F rents
(CIRS art. 8 n.º 2 a)-e)) not opting for category B must issue electronic receipts. -/
def receiptObliged (categoryF optedB : Bool) : Bool := categoryF && !optedB

/-- Source: Portaria 98-A/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Exempt when, cumulatively, no
electronic mailbox (held or required) and previous-year F income ≤ 2 IAS (or, with none, forecast
≤ 2 IAS). -/
def exemptN2 (hasMailbox mailboxRequired : Bool) (prevIncome forecast ias : Nat) : Bool :=
  !hasMailbox && !mailboxRequired &&
  (if prevIncome = 0 then decide (forecast ≤ 2 * ias) else decide (prevIncome ≤ 2 * ias))

/-- Source: Portaria 98-A/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Exempt: rural leases, or age
≥ 65 on 31 Dec of the previous year. -/
def exemptN3 (ruralLease : Bool) (ageOn31DecPrev : Nat) : Bool := ruralLease || decide (65 ≤ ageOn31DecPrev)

/-- Source: Portaria 98-A/2015 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Exempt holders may opt in; after
the first receipt they follow the general rules (back receipts for the earlier months of the year). -/
def mustIssue (obliged exempt issuedOnce : Bool) : Bool := obliged && (!exempt || issuedOnce)

theorem receipt_test_backward :
    exemptN2 false false 1 10000000 50000 = true ∧ exemptN2 false false 0 100001 50000 = false := by decide

theorem opt_in_binds (o e : Bool) : mustIssue o e true = o := by cases o <;> cases e <;> rfl

/-- Source: Portaria 98-A/2015 [decreto] art. 7 n.º 1-2 (vigor 1900-01-01). Receipts are consultable for 4
years: immediately for the last two, on request otherwise. -/
inductive Access | immediate | onRequest | unavailable
  deriving DecidableEq

def receiptAccess (yearsOld : Nat) : Access :=
  if yearsOld < 2 then .immediate else if yearsOld < 4 then .onRequest else .unavailable

/-- Source: Portaria 98-A/2015 [decreto] art. 7 n.º 3-6 (vigor 1900-01-01). Annulment on the issuer's
request by the IRS return deadline; the payer is notified electronically if it has a mailbox or
authorized e-mail, by post otherwise. -/
def annulmentTimely (requestDay irsDeadline : Nat) : Bool := decide (requestDay ≤ irsDeadline)
def noticeByElectronic (hasMailboxOrEmail : Bool) : Bool := hasMailboxOrEmail

/-- Source: Portaria 98-A/2015 [decreto] art. 10 n.º 2-4 (vigor 2015-12-05). Modelo 2 is presented on
validation-and-submission; modelo 44 on submission, provided validation errors are corrected within
30 days, otherwise it is not presented. -/
def modelo2Presented (validatedAndSubmitted : Option Nat) : Option Nat := validatedAndSubmitted

def modelo44Presented (submitDay : Nat) (hasErrors : Bool) (corrected : Option Nat) : Option Nat :=
  if !hasErrors then some submitDay else
  match corrected with
  | some c => if c ≤ submitDay + 30 then some submitDay else none
  | none => none

theorem modelo44_cliff (s : Nat) :
    modelo44Presented s true (some (s + 30)) = some s ∧ modelo44Presented s true (some (s + 31)) = none := by
  simp [modelo44Presented]

end Law.Acts.Varios.P1964
