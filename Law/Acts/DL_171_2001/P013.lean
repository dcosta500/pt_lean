import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 171/2001 (Águas de Santo André, S. A. — concession of the Santo André water system) — batch 013

## Articles formalized
Decree (`[decreto]`, vigor 2026-02-17):
* **art. 5** capital 500 000 € in 100 000 class-A shares; class A ≥ 51 % of voting capital, held only by public
  entities / user municipalities; non-compliant transfer void; A→B conversion on request + favourable GA vote,
  within the 51 % floor.
* **art. 6** 30-year exclusive concession; fixed annual fee of 480 000,00 € to APA, HICP-updated, paid by 28 Feb;
  the contract lapses on the last day of the calendar year of the last concession year.
* **art. 6-C** objectives proposal at least three months before each five-year tariff submission.
* **art. 6-D** estimation regime (≤ 500 inhabitants or no meter, ≤ 180 days); readings at most two months apart;
  billed effluent capped at treated-and-discharged effluent; fallback estimation ladder (n.º 9 / n.º 10);
  monthly invoicing by the end of the following month, payment in 60 days from issue; 2-year prescription.
* **art. 6-F** five-yearly and two-yearly reports from the revision outorga; final report by 30 June of the last
  year; independent audit unless the asset-management system is certified; indicators published ≤ 60 days.
* **art. 7-A** tariff calendar: f)–i) update proposals by 31 July of the preceding year, decisions by 30 September,
  communication by 10 October; yearly HICP update between them (n.º 3).
* **art. 7-B** desvio de recuperação de gastos: annual difference, window up to half the remaining concession
  period, deficit / surplus nature, exclusion of inefficiency, one-year capitalisation.
* **art. 7-D** economic-financial rebalancing: 180-day decision period, ERSAR opinion, closed list of modalities
  plus agreed ones.
* **art. 8-A** prior authorisation: transfer / encumbrance of assets > 250 000,00 €, unplanned investment
  > 250 000,00 € (index-updated), budget deviation > 25 %; force-majeure exemption.
* **art. 8-B** caução = three months of average monthly billing (n.º 6); release of the investment
  guarantee (n.º 8); release ≤ 30 days after extinction.
* **art. 9, 10, 17** start-up timeline: entry into force the day after publication (2001-05-25 per the DB
  header), GA on the first business day after it, initial capital within 5 days, concession contract within 60
  days of the GA.
* **art. 13-A** sanctioning resolution: force majeure / accepted justification exclude it; 10 dias úteis reply;
  declaration if reasons or plan are not accepted; reversion without payment.
* **art. 14-A** valuation committee of three, majority conclusions within 45 days.
* **art. 15** one-year requisition then optional integration; 60-day opt-out from publication; bases
  of the deductions for who keeps the link to the CGA.
* **art. 16** early retirement: 25 y service / 50 y age + 20 y / 60 y age, within 180 days; request in 120 days;
  company opinion in 30 days; 20 % bonus capped at the 36-year pension; 10-year ban on paid public service.
Annex (statutes, `[anexo]`, vigor 1900-01-01):
* **art. 5** capital 500 000 € = 150 000 paid + 350 000 within two years, calls with ≥ 60 days notice; 100 000
  shares of 5 €.
* **art. 6** capital increases keep class A ≥ 51 %; pro-rata preferential subscription; ≥ 60 days to pay in.
* **art. 8** class-A transfer restrictions; preference: company 60 days, then class-A holders 30 days, pro rata.
* **art. 11** three-year terms counting the election year as complete.
* **art. 12** minority ≥ 10 % → one director; ≥ 49 % and a 5-member board → one more plus the GA vice-chair.
* **art. 13** shares registered / deposited until 10 days before the first-call date.
* **art. 15** GA on request of the board, the auditor, or holders of ≥ 5 %.

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Percent thresholds are cross-multiplied
  (`a * 100 ≥ 51 * b`), exactly as worded ("pelo menos" = ≥, "superior" = >).
* Days are `Date.toDays` numbers; "N dias" are continuous calendar days with the start day
  excluded; "dias úteis" and "1.º dia útil" use the national calendar `Law.Prazos.pt`; months /
  years use CC 279 c) `addMonths`. Notices are counted back from the act (`mesesAntes`, in
  `objectivesProposalOnTime`): the last day is the corresponding one, or the end of that month.
* Payments (art. 6 n.º 5, art. 6-D n.º 11, annex art. 5 n.º 1): the last day passes from a Sunday
  or holiday to the next working day (Código Civil, arts. 279 e) and 296, `passaFim`,
  `fimDoPrazo`). The other deadlines kept as day numbers (arts. 6-F n.º 6, 7-D, 8-B n.º 9, 10,
  14-A, 16) are given as the nominal day.
* Art. 6-D n.º 13: an end of the two years of prescription on a Sunday or holiday passes to the next
  working day (Código Civil, arts. 279 e) and 296, `passaFim`). Other readings: a prescription is a
  duration and its end does not pass; or, for a debt claimed in court, it passes also from the
  judicial holidays.
* All judgment calls (justified technical reasons, equity, ERSAR acceptance, force majeure, accepted
  justification, company interest) are `Bool` inputs. Index values (HICP, construction index) are parameters.
* B shares are assumed to carry one vote each, like A shares (the text speaks of "capital social com direito a
  voto" without giving B a different vote).
* Art. 16 n.º 4 "bonificação de 20 %" is read on the pension amount, capped by the pension for 36 years; the
  pension function itself (general law) is a parameter.
* Art. 7-A: "até ao dia 30 de setembro de cada ano de exploração" is read as 30 September of the year preceding
  the year of application.

## Theorems
* `initial_max_conversion`: with the initial 100 000 A shares, at most 49 000 can be converted to class B.
* `startup_timeline`: entry into force 2001-05-26 (Saturday), GA Monday 2001-05-28, capital by 2001-05-31,
  contract by 2001-07-27.
* `caducity_after_term`, `caducity_jan1_almost_31_years`: the n.º 6 lapse date never precedes the end of the 30
  years, and a concession starting on 1 January runs 30 years plus 364/365 days.
* `estimate_readings_differ`: art. 6-D n.º 2 is ambiguous on whether the 180-day cap governs the ≤ 500
  inhabitants case; the two readings differ (small metered infrastructure, day 200).
* `billed_effluent_le_treated`, `caucao_le`, `tariff_calendar_ordered`, `final_report_before_lapse`,
  `deviation_25_boundary`, `reply_at_least_12_days` (any calendar), `inefficiency_does_not_create_deficit`.
* `bonus_absorbed_at_30_years`: for a pension linear in service time, from 30 years of service on the 20 % bonus is
  wholly absorbed by the 36-year cap.
* `retirement_conditions_after_filing`: a worker who meets the art. 16 conditions only on days 121–180 must have
  filed the request before meeting them.
* `annex_capital_consistent`, `preference_total_le_90`, `prorata_le`, `term_spans_three_years`,
  `minority_threshold_gap`.

## Notes (not findings)
* Art. 8-B n.º 2 sends the caução base to "o investimento referido no n.º 5" of art. 8-A, which is about budget
  deviations; the manifestação-de-interesse investment is the one in n.º 3. `caucaoInvestment` takes the
  investment value as an input, so it fits either reading; flagged as a likely slip, not a finding.
* Art. 16 n.ºs 2–3: the 180-day window for meeting the conditions outlasts the 120-day filing window
  (`retirement_conditions_after_filing`); coherent only if a request may be filed before the conditions are met.
* Art. 13-A n.º 6 literally declares resolution if either the reasons or the plan is not accepted.
* Art. 7-B n.ºs 8–9 are asymmetric: deficits "podem" be recovered, surpluses "devem" be passed on in full.
* Art. 6 n.º 5 updates by "variação média anual" of the HICP: a negative variation lowers the fee
  (`fee_falls_with_deflation`).
* Art. 9, 10, 15 n.º 3, 16 n.ºs 2–3 and 17 are spent start-up rules (2001); they are formalized with their dates.
* Annex art. 15 n.º 1 only refers to the CSC; the n.º 2 request rule is encoded.

## Findings
None.

## Left out
Numbers that no definition cites: ownership, scope of the concession and duties with no figure or
condition of their own. Decreto: 5 n.º 1; 6 n.ºs 2 to 4; 6-C n.ºs 1 to 3; 6-D n.ºs 1, 3, 4, 12, 14
and 15; 6-F n.º 1; 7-A n.ºs 1 and 7; 7-B n.ºs 2, 4 to 6 and 10; 8-A n.ºs 3, 4 and 9 to 11; 8-B
n.ºs 1, 4, 5 and 7; 10 n.º 2; 13-A n.ºs 4 and 7; 14-A n.ºs 1 and 4 to 6; 15 n.º 1; 16
n.º 7; 17 n.º 3. Annex: 6 n.º 4 (who may hold class A shares), 8 n.ºs 4 and 6, 11 n.º 1, 13 n.º 2.
One does have a condition of its own, and is left out for another reason:
* Annex, 8 n.º 6: the preference over class B shares, «a sociedade primeiro e depois todos os
  accionistas», follows the conditions of n.ºs 3 to 5 «com as devidas adaptações», which the text
  does not say.
-/

namespace Law.Acts.DL_171_2001.P013

open Law Law.Prazos

/-! ## Art. 5 (decree) and annex arts. 5, 6, 8 — capital and shares -/

/-- Source: DL 171/2001 [decreto] art. 5 n.º 2 (vigor 2026-02-17). Share capital 500 000 € (cents). -/
def capitalSocial : Cents := 50000000

/-- Source: DL 171/2001 [decreto] art. 5 n.º 2 (vigor 2026-02-17). Number of class-A shares at incorporation. -/
def initialClassA : Nat := 100000

/-- Who may hold class-A shares. -/
inductive Holder
  | publicEntity        -- "entes públicos" (Lei 71/88 art. 1 n.º 2 e), not read here)
  | userMunicipality    -- municipality using a system the company operates
  | other
  deriving DecidableEq, Repr

/-- Source: DL 171/2001 [decreto] art. 5 n.º 3 (vigor 2026-02-17). Eligible holders of class-A shares. -/
def eligibleA : Holder → Bool
  | .publicEntity => true
  | .userMunicipality => true
  | .other => false

/-- Source: DL 171/2001 [decreto] art. 5 n.º 3 (vigor 2026-02-17). Class A is at least 51 % of the voting
capital (votes counted per share; `b` = voting class-B shares). -/
def classAFloorOk (a b : Nat) : Bool := decide (a * 100 ≥ 51 * (a + b))

/-- Source: DL 171/2001 [decreto] art. 5 n.º 4 (vigor 2026-02-17). A transfer of class-A shares to an
ineligible holder is void. -/
def transferAValid (to : Holder) : Bool := eligibleA to

/-- Source: DL 171/2001 [decreto] art. 5 n.º 5 (vigor 2026-02-17). Conversion of `k` class-A shares into class
B: on the holder's request, with a prior favourable GA vote, and keeping the 51 % floor ("sem prejuízo do n.º 3"). -/
def conversionAllowed (requested gaFavourable : Bool) (a b k : Nat) : Bool :=
  requested && gaFavourable && decide (k ≤ a) && classAFloorOk (a - k) (b + k)

/-- At incorporation 49 000 shares can be converted, 49 001 cannot. -/
theorem initial_max_conversion :
    conversionAllowed true true initialClassA 0 49000 = true ∧
    conversionAllowed true true initialClassA 0 49001 = false := by decide

/-- Source: DL 171/2001 [anexo] art. 5 n.º 1–2 (vigor 1900-01-01). Paid-in capital at incorporation, the
remainder, and the nominal value per share (cents). -/
def paidIn : Cents := 15000000
def remainder : Cents := 35000000
def nominal : Cents := 500

theorem annex_capital_consistent :
    paidIn + remainder = capitalSocial ∧ (initialClassA : Int) * nominal = capitalSocial := by decide

/-- Source: DL 171/2001 [anexo] art. 5 n.º 1 (vigor 1900-01-01). A capital call is valid if made in writing by
registered letter with receipt, at least 60 days before the payment date, and the payment date is within two years
of incorporation, the end passed from a Sunday or holiday (days are `Date.toDays`). -/
def capitalCallValid (registeredLetter : Bool) (incorporation : Date) (callDay payDay : Nat) : Bool :=
  registeredLetter && decide (callDay + 60 ≤ payDay) &&
    decide (payDay ≤ (passaFim (addMonths incorporation 24)).toDays)

/-- Incorporated on 8 March 2024, the two years end on Sunday, 8 March 2026: a payment date of the
9th is valid. -/
example : capitalCallValid true ⟨2024, 3, 8⟩ (Date.toDays ⟨2026, 1, 2⟩)
    (Date.toDays ⟨2026, 3, 9⟩) = true := by
  decide +kernel

/-- Source: DL 171/2001 [anexo] art. 6 n.º 1, 5, 7 (vigor 1900-01-01). A capital increase issuing `na` A shares
and `nb` B shares is lawful if class A stays ≥ 51 % of voting capital and the paying-in period for preferential
holders is at least 60 days; n.º 5: if the ratio drops, an A-share increase is owed immediately. -/
def increaseValid (a b na nb periodDays : Nat) : Bool :=
  classAFloorOk (a + na) (b + nb) && decide (60 ≤ periodDays)

def increaseOwed (a b : Nat) : Bool := !classAFloorOk a b

/-- Source: DL 171/2001 [anexo] art. 6 n.º 2–3 (vigor 1900-01-01). Pro-rata entitlement of a class-A holder
with `held` of the `totalA` shares to the `newA` new class-A shares (rounded down). -/
def subscriptionEntitlement (newA held totalA : Nat) : Nat := newA * held / totalA

/-- Source: DL 171/2001 [anexo] art. 6 n.º 6 (vigor 1900-01-01). Conversion under the statutes: request, prior GA
vote, without exceeding the 51 % limit. Same rule as the decree's. -/
def conversionAllowedStatutes (requested gaVote : Bool) (a b k : Nat) : Bool :=
  conversionAllowed requested gaVote a b k

/-- Transferees of class-A shares under the statutes. -/
inductive Transferee
  | classAHolder
  | eligibleEntity (h : Holder)
  | mergerOrSplitSuccessor (h : Holder)
  | other

/-- Source: DL 171/2001 [anexo] art. 8 n.º 1–2 (vigor 1900-01-01). Valid class-A transfers: to class-A holders,
to eligible entities, or to merger / split successors, always subject to eligibility; otherwise void. -/
def transferAValidStatutes : Transferee → Bool
  | .classAHolder => true
  | .eligibleEntity h => eligibleA h
  | .mergerOrSplitSuccessor h => eligibleA h
  | .other => false

/-- Source: DL 171/2001 [anexo] art. 8 n.º 3, 5 (vigor 1900-01-01). Preference deadlines: the company decides
within 60 days of receipt of the notice; class-A holders then have 30 days from receipt of the company's
communication. Returns (company deadline, holders' deadline). -/
def preferenceDeadlines (noticeReceipt communicationReceipt : Nat) : Nat × Nat :=
  (noticeReceipt + 60, communicationReceipt + 30)

theorem preference_total_le_90 (r c : Nat) (hc : c ≤ (preferenceDeadlines r c).1) :
    (preferenceDeadlines r c).2 ≤ r + 90 := by
  simp [preferenceDeadlines] at *; omega

/-- Source: DL 171/2001 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Shares sold split among the preferring holders in
proportion to their holdings (rounded down). -/
def prorataShare (sold part totalParts : Nat) : Nat := sold * part / totalParts

theorem prorata_le (sold part total : Nat) (h : part ≤ total) : prorataShare sold part total ≤ sold := by
  unfold prorataShare
  rcases Nat.eq_zero_or_pos total with h0 | hpos
  · simp [h0]
  · apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm total]; exact Nat.mul_le_mul_left sold h

/-! ## Art. 6 — concession term, fee and lapse -/

/-- Source: DL 171/2001 [decreto] art. 6 n.º 1 (vigor 2026-02-17). Concession term in years. -/
def concessionYears : Nat := 30

/-- Source: DL 171/2001 [decreto] art. 6 n.º 5 (vigor 2026-02-17). Base annual fee 480 000,00 € (cents). -/
def baseFee : Cents := 48000000

/-- Source: DL 171/2001 [decreto] art. 6 n.º 5 (vigor 2026-02-17). One annual HICP update of the fee, `v` the
average annual variation in milli-percent; exact, in units of 10⁻⁵ cent. -/
def feeUpdated (prev : Cents) (v : Rate) : Int := prev * (100000 + v)

theorem fee_falls_with_deflation (prev : Cents) (v : Rate) (hp : 0 < prev) (hv : v < 0) :
    feeUpdated prev v < prev * 100000 := by
  unfold feeUpdated; unfold Cents Rate at *
  have : prev * v < 0 := Int.mul_neg_of_pos_of_neg hp hv
  rw [Int.mul_add]; omega

/-- Source: DL 171/2001 [decreto] art. 6 n.º 5 (vigor 2026-02-17). The fee for year `y` is paid on time if paid by
28 February of `y`, passed from a Sunday or holiday. -/
def feePaidOnTime (y : Nat) (paid : Date) : Bool := decide (paid ≤ passaFim ⟨y, 2, 28⟩)

/-- 28 February 2027 is a Sunday. -/
example : feePaidOnTime 2027 ⟨2027, 3, 1⟩ = true := by decide +kernel

/-- Source: DL 171/2001 [decreto] art. 6 n.º 1, 6 (vigor 2026-02-17). End of the 30 years (CC 279 c)) and lapse of
the contract on 31 December of the calendar year of that last concession year, whatever the start day. -/
def termEnd (start : Date) : Date := addMonths start (12 * concessionYears)
def lapseDate (start : Date) : Date := ⟨(termEnd start).y, 12, 31⟩

theorem le_dec31 (t : Date) (hm : t.m ≤ 12) (hd : t.d ≤ 31) : t ≤ ⟨t.y, 12, 31⟩ := by
  show t.key ≤ Date.key ⟨t.y, 12, 31⟩
  simp only [Date.key]; omega

theorem caducity_after_term (start : Date) (h : start.d ≤ 31) : termEnd start ≤ lapseDate start := by
  show termEnd start ≤ ⟨(termEnd start).y, 12, 31⟩
  apply le_dec31
  · simp only [termEnd, addMonths]; omega
  · simp only [termEnd, addMonths]; exact Nat.le_trans (Nat.min_le_left _ _) h

theorem caducity_jan1_almost_31_years :
    (lapseDate ⟨2001, 1, 1⟩).toDays - (termEnd ⟨2001, 1, 1⟩).toDays = 364 ∧
    (lapseDate ⟨2001, 1, 1⟩) = ⟨2031, 12, 31⟩ := by decide

/-! ## Art. 6-C — objectives proposal -/

/-- Source: DL 171/2001 [decreto] art. 6-C n.º 4 (vigor 2026-02-17); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The objectives-and-targets proposal is on time if made at least
three months before the submission of the five-year tariff project. -/
def objectivesProposalOnTime (proposal submission : Date) : Bool :=
  decide (proposal ≤ mesesAntes submission 3)

/-- Proposal on 30 November for 28 February: the last day was 28 November. -/
example : objectivesProposalOnTime ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## Art. 6-D — metering and billing -/

/-- Inputs of the estimation regime of art. 6-D n.º 2. -/
structure EstimationCase where
  justified : Bool          -- "motivos justificados do ponto de vista técnico e económico"
  equity : Bool             -- equal treatment of users of the same nature
  agreement : Bool          -- agreement company–user
  ersarAccepted : Bool
  population : Nat          -- inhabitants or inhabitant-equivalents served
  hasMeter : Bool
  daysSinceContract : Nat

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 2 (vigor 2026-02-17). Estimation allowed, reading R1: the 180-day
cap applies to both cases (≤ 500 inhabitants, or no meter). -/
def estimationAllowedR1 (e : EstimationCase) : Bool :=
  e.justified && e.equity && e.agreement && e.ersarAccepted &&
    (decide (e.population ≤ 500) || !e.hasMeter) && decide (e.daysSinceContract ≤ 180)

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 2 (vigor 2026-02-17). Reading R2: the 180-day cap governs only the
case of infrastructures still without meter. -/
def estimationAllowedR2 (e : EstimationCase) : Bool :=
  e.justified && e.equity && e.agreement && e.ersarAccepted &&
    (decide (e.population ≤ 500) || (!e.hasMeter && decide (e.daysSinceContract ≤ 180)))

theorem estimate_readings_differ :
    let e : EstimationCase := ⟨true, true, true, true, 400, true, 200⟩
    estimationAllowedR1 e = false ∧ estimationAllowedR2 e = true := by decide

theorem estimate_R1_le_R2 (e : EstimationCase) :
    estimationAllowedR1 e = true → estimationAllowedR2 e = true := by
  cases e; simp [estimationAllowedR1, estimationAllowedR2]; intros; simp_all

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 6 (vigor 2026-02-17). Two consecutive meter readings may not be
more than two months apart. -/
def readingIntervalOk (prev next : Date) : Bool := decide (next ≤ addMonths prev 2)

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 5 (vigor 2026-02-17). Abstraction never above the TURH maximum. -/
def abstractionOk (abstracted turhMax : Nat) : Bool := decide (abstracted ≤ turhMax)

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 7–8 (vigor 2026-02-17). Billable effluent volume (m³): the measured
volume adjusted for rain and undue inflows under the contract, never above the effluent actually treated and
discharged. -/
def billableEffluent (adjustedMeasured treatedDischarged : Nat) : Nat := min adjustedMeasured treatedDischarged

theorem billed_effluent_le_treated (m t : Nat) : billableEffluent m t ≤ t := Nat.min_le_right _ _

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 9 (vigor 2026-02-17). Volume when measurement fails: same month of
the last year with real readings plus the growth estimate for the year; failing that, the previous month's
average; or an agreed estimate (`none` when nothing is available). -/
def fallbackVolume (homologousWithGrowth previousMonth agreed : Option Nat) : Option Nat :=
  match homologousWithGrowth with
  | some v => some v
  | none => match previousMonth with
    | some v => some v
    | none => agreed

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 10 (vigor 2026-02-17). Connections without meter: the n.º 2
estimate if agreed, otherwise the annual volume of the concession contract. -/
def unmeteredAnnualVolume (agreedEstimate : Option Nat) (contractVolume : Nat) : Nat :=
  agreedEstimate.getD contractVolume

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 11 (vigor 2026-02-17). Invoice for services of month `m` of year `y`
is due by the last day of the following month; payment is due 60 days after issue. -/
def invoiceDeadline (y m : Nat) : Date :=
  let y' := if m = 12 then y + 1 else y
  let m' := if m = 12 then 1 else m + 1
  ⟨y', m', Date.daysInMonth y' m'⟩

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 11 (vigor 2026-02-17). Last day to pay: 60 days from
the issue of the invoice, the end passed from a Sunday or holiday. -/
def paymentDue (issue : Date) : Date := fimDoPrazo issue 60

/-- Issued on 7 January 2026: the 60 days end on Sunday, 8 March, and pass to the 9th. -/
example : paymentDue ⟨2026, 1, 7⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: DL 171/2001 [decreto] art. 6-D n.º 13 (vigor 2026-02-17). Debts prescribe two years after the invoice is
issued, the end passed from a Sunday or holiday (outside the regime for final users that the article
reserves). -/
def prescribed (issue today : Date) (finalUserSpecialRegime : Bool) : Bool :=
  !finalUserSpecialRegime && decide (passaFim (addMonths issue 24) < today)

/-- Invoice of 8 March 2024: 8 March 2026 is a Sunday, and Monday the 9th is still in time. -/
example : [9, 10].map (fun d => prescribed ⟨2024, 3, 8⟩ ⟨2026, 3, d⟩ false) = [false, true] := by
  decide +kernel

/-! ## Art. 6-F — information duties -/

/-- Source: DL 171/2001 [decreto] art. 6-F n.º 2, 5 (vigor 2026-02-17). The k-th five-yearly technical report and the
k-th two-yearly performance document fall due at k·5 and k·2 years from the outorga of the revised contract. -/
def technicalReportDue (outorga : Date) (k : Nat) : Date := addMonths outorga (60 * k)
def performanceDocDue (outorga : Date) (k : Nat) : Date := addMonths outorga (24 * k)

/-- Source: DL 171/2001 [decreto] art. 6-F n.º 3 (vigor 2026-02-17). Final technical report by 30 June of the last
year of the concession. -/
def finalReportDeadline (lastYear : Nat) : Date := ⟨lastYear, 6, 30⟩

theorem final_report_before_lapse (start : Date) :
    finalReportDeadline (termEnd start).y < lapseDate start := by
  show Date.key ⟨(termEnd start).y, 6, 30⟩ < Date.key ⟨(termEnd start).y, 12, 31⟩
  simp only [Date.key]; omega

/-- Source: DL 171/2001 [decreto] art. 6-F n.º 4 (vigor 2026-02-17). Independent audit required iff the company's
asset-management system is not certified. -/
def auditRequired (certified : Bool) : Bool := !certified

/-- Source: DL 171/2001 [decreto] art. 6-F n.º 6 (vigor 2026-02-17). Indicators published within 60 days of their
determination or knowledge. -/
def indicatorsOnTime (determined published : Nat) : Bool := decide (published ≤ determined + 60)

/-! ## Art. 7-A — tariff calendar and yearly update -/

/-- Source: DL 171/2001 [decreto] art. 7-A n.º 3 (vigor 2026-02-17). Tariff of an intermediate
year of the five-year period, `v` the average annual variation of the HICP in milli-percent;
exact, in units of 10⁻⁵ cent. What the concession contract adds («conforme estabelecido no
contrato») is not here. -/
def tarifaAtualizada (anterior : Cents) (v : Rate) : Int := anterior * (100000 + v)

/-- Source: DL 171/2001 [decreto] art. 7-A n.º 2, 4, 5, 6 (vigor 2026-02-17). For tariffs applying in year `y`:
proposal (alíneas f)–i)) by 31 July of `y-1`, decision by 30 September, communication to users by 10 October. -/
def proposalDeadline (y : Nat) : Date := ⟨y - 1, 7, 31⟩
def decisionDeadline (y : Nat) : Date := ⟨y - 1, 9, 30⟩
def communicationDeadline (y : Nat) : Date := ⟨y - 1, 10, 10⟩

theorem tariff_calendar_ordered (y : Nat) (hy : 1 ≤ y) :
    proposalDeadline y < decisionDeadline y ∧ decisionDeadline y < communicationDeadline y ∧
    communicationDeadline y < ⟨y, 1, 1⟩ := by
  refine ⟨?_, ?_, ?_⟩
  · show Date.key ⟨y - 1, 7, 31⟩ < Date.key ⟨y - 1, 9, 30⟩
    simp only [Date.key]; omega
  · show Date.key ⟨y - 1, 9, 30⟩ < Date.key ⟨y - 1, 10, 10⟩
    simp only [Date.key]; omega
  · show Date.key ⟨y - 1, 10, 10⟩ < Date.key ⟨y, 1, 1⟩
    simp only [Date.key]; omega

/-! ## Art. 7-B — cost-recovery deviations -/

/-- Source: DL 171/2001 [decreto] art. 7-B n.º 1 (vigor 2026-02-17). A year counts for the regime if it starts no
later than the midpoint between the start of effects of the revised contract and the end of the concession (days). -/
def inDeviationWindow (effectsStart concessionEnd yearStart : Nat) : Bool :=
  decide (effectsStart ≤ yearStart) && decide (2 * yearStart ≤ effectsStart + concessionEnd)

/-- Source: DL 171/2001 [decreto] art. 7-B n.º 1, 7 (vigor 2026-02-17). Annual deviation (cents): actual net result
minus the tariff-rule net result, neutralising the gap between incurred costs and efficient admissible costs. -/
def annualDeviation (actualNet tariffRuleNet incurredCosts efficientCosts : Cents) : Int :=
  (actualNet + (incurredCosts - efficientCosts)) - tariffRuleNet

inductive Nature | deficit | surplus | none
  deriving DecidableEq, Repr

/-- Source: DL 171/2001 [decreto] art. 7-B n.º 3 (vigor 2026-02-17). Nature of the accumulated deviation against
the contractual remuneration of invested capital. -/
def nature (accumulatedNet entitledRemuneration : Cents) : Nature :=
  if accumulatedNet < entitledRemuneration then .deficit
  else if accumulatedNet > entitledRemuneration then .surplus else .none

/-- Source: DL 171/2001 [decreto] art. 7-B n.º 8–9 (vigor 2026-02-17). One year of capitalisation at the 10-year OT
rate `r` (milli-percent), exact in 10⁻⁵ cent. -/
def capitalised (d : Cents) (r : Rate) : Int := d * (100000 + r)

theorem inefficiency_does_not_create_deficit (a t c e : Cents) (h : e ≤ c) :
    annualDeviation a t c e ≥ a - t := by
  unfold annualDeviation; unfold Cents at *; omega

/-! ## Art. 7-D — rebalancing -/

/-- Source: DL 171/2001 [decreto] art. 7-D n.º 3 (vigor 2026-02-17). Rebalancing modalities. -/
inductive Modality | tariffRevision | directCompensation | investmentPlanChange | termExtension | agreedOther

/-- Source: DL 171/2001 [decreto] art. 7-D n.º 1, 2, 4 (vigor 2026-02-17). A rebalancing decision is lawful if the
change is significant and proven, the ERSAR opinion preceded it, it uses at least one modality, and it is given
within 180 days of the request. -/
def rebalancingDecisionOk (significantProven ersarOpinion : Bool) (mods : List Modality)
    (request decision : Nat) : Bool :=
  significantProven && ersarOpinion && !mods.isEmpty && decide (decision ≤ request + 180)

/-! ## Art. 8-A — powers of the grantor -/

/-- Source: DL 171/2001 [decreto] art. 8-A n.º 1 b) (vigor 2026-02-17). Asset transfers / encumbrances need prior
authorisation above 250 000,00 € net book value. -/
def assetThreshold : Cents := 25000000
def assetTransferNeedsAuth (netBookValue : Cents) : Bool := decide (netBookValue > assetThreshold)

/-- Source: DL 171/2001 [decreto] art. 8-A n.º 2, 7 (vigor 2026-02-17). An investment needs prior authorisation as
"não previsto" if absent from the current five-year tariff project and its estimated value exceeds 250 000,00 €
updated by the construction index (`updatedThreshold`, cents); not in force-majeure cases. -/
def unplannedNeedsAuth (inTariffProject forceMajeure : Bool) (value updatedThreshold : Cents) : Bool :=
  !forceMajeure && !inTariffProject && decide (value > updatedThreshold)

/-- Source: DL 171/2001 [decreto] art. 8-A n.º 5, 7, 8 (vigor 2026-02-17). A planned or authorised investment whose
estimate exceeds the authorised amount by more than 25 % needs authorisation, except in force majeure;
maintenance up to the tariff-project limit counts as planned. -/
def deviationNeedsAuth (forceMajeure : Bool) (authorised estimate : Cents) : Bool :=
  !forceMajeure && decide (estimate * 100 > authorised * 125)

theorem deviation_25_boundary :
    deviationNeedsAuth false 100000 125000 = false ∧ deviationNeedsAuth false 100000 125001 = true := by decide

/-- Source: DL 171/2001 [decreto] art. 8-A n.º 6 (vigor 2026-02-17). Bringing forward planned investments is free if
the approved five-year total does not change. -/
def anticipationFree (approvedTotal newTotal : Cents) : Bool := decide (newTotal = approvedTotal)

/-! ## Art. 8-B — guarantees -/

/-- Source: DL 171/2001 [decreto] art. 8-B n.º 6 (vigor 2026-02-17). Guarantee for final-user contracts: three
months of average monthly billing. -/
def caucaoFinalUser (avgMonthlyBilling : Cents) : Cents := 3 * avgMonthlyBilling

theorem caucao_le (a b : Cents) (h : a ≤ b) : caucaoFinalUser a ≤ caucaoFinalUser b := by
  unfold caucaoFinalUser; unfold Cents at *; omega

/-- Source: DL 171/2001 [decreto] art. 8-B n.º 2–3 (vigor 2026-02-17). Investment guarantee: the investment value in
proportion of the user's contracted annual volume to the installation's total capacity (sum of contracted volumes),
exact as a pair (numerator, denominator). -/
def caucaoInvestment (investment : Cents) (userVolume : Nat) (volumes : List Nat) : Int × Nat :=
  (investment * userVolume, volumes.foldl (· + ·) 0)

/-- Source: DL 171/2001 [decreto] art. 8-B n.º 8 (vigor 2026-02-17). The investment guarantee of
n.º 2 is released once the construction is over and the contract of art. 7 n.º 10 is signed. -/
def caucaoInvestimentoLiberada (construcaoConcluida contratoFormalizado : Bool) : Bool :=
  construcaoConcluida && contratoFormalizado

/-- Source: DL 171/2001 [decreto] art. 8-B n.º 9 (vigor 2026-02-17). After the contract ends with no credits owed,
the guarantee is released within 30 days. -/
def releaseOnTime (credits : Bool) (extinction release : Nat) : Bool :=
  credits || decide (release ≤ extinction + 30)

/-! ## Arts. 9, 10, 17 — start-up timeline -/

/-- Publication date of DL 171/2001 (DB header: "Série I-A de 2001-05-25"). -/
def publication : Date := ⟨2001, 5, 25⟩

/-- Source: DL 171/2001 [decreto] art. 17 n.º 1–2 (vigor 2026-02-17). In force the day after publication; GA deemed
convened for the first business day after entry into force, at 17 h. -/
def entryIntoForce : Nat := publication.toDays + 1
def gaDay : Nat := addC pt.biz entryIntoForce 1

/-- Source: DL 171/2001 [decreto] art. 9 (vigor 2026-02-17). Initial capital paid within five days of entry into
force. -/
def capitalDeadline : Nat := entryIntoForce + 5

/-- Source: DL 171/2001 [decreto] art. 10 n.º 1 (vigor 2026-02-17). Contract may be signed only after capital is
paid in and the GA held, and within 60 days after the GA. -/
def contractOk (capitalPaid gaHeld : Bool) (signed : Nat) : Bool :=
  capitalPaid && gaHeld && decide (gaDay ≤ signed) && decide (signed ≤ gaDay + 60)

theorem startup_timeline :
    Date.ofDays entryIntoForce = ⟨2001, 5, 26⟩ ∧ Date.weekday ⟨2001, 5, 26⟩ = 5 ∧
    Date.ofDays gaDay = ⟨2001, 5, 28⟩ ∧ Date.ofDays capitalDeadline = ⟨2001, 5, 31⟩ ∧
    Date.ofDays (gaDay + 60) = ⟨2001, 7, 27⟩ := by decide +kernel

/-! ## Art. 13-A — sanctioning resolution -/

/-- Source: DL 171/2001 [decreto] art. 13-A n.º 1–2, 6 (vigor 2026-02-17). Resolution is declared if a cause exists
that is neither force majeure nor accepted as justified, and the reply's reasons or the recovery plan are not
accepted. -/
def resolutionDeclared (cause forceMajeure justified reasonsAccepted planAccepted : Bool) : Bool :=
  cause && !forceMajeure && !justified && (!reasonsAccepted || !planAccepted)

/-- Source: DL 171/2001 [decreto] art. 13-A n.º 5 (vigor 2026-02-17). Reply deadline: 10 dias úteis after receipt
of the registered letter. -/
def replyDeadline (C : Cal) (receipt : Nat) : Nat := addC C.biz receipt 10

/-- Source: DL 171/2001 [decreto] art. 13-A n.º 3 (vigor 2026-02-17). Amount owed to the company on reversion. -/
def reversionPayment : Cents := 0

/-- Whatever the holiday calendar, the 10 dias úteis never end before 12 calendar days. -/
theorem reply_at_least_12_days (C : Cal) (receipt : Nat) : receipt + 12 ≤ replyDeadline C receipt := by
  have := (bizW_bounds receipt 10 (by decide)).1
  have := addC_sub C.biz bizW (biz_sub_bizW C) receipt 10
  unfold replyDeadline; omega

/-! ## Art. 14-A — valuation committee -/

/-- Source: DL 171/2001 [decreto] art. 14-A n.º 2–3 (vigor 2026-02-17). Three-member committee; conclusions approved
by majority (≥ 2 of 3 votes) within 45 days of its constitution. -/
def committeeConclusionsOk (votesFor : Nat) (constituted issued : Nat) : Bool :=
  decide (2 * votesFor > 3) && decide (votesFor ≤ 3) && decide (issued ≤ constituted + 45)

/-! ## Art. 15 — staff transfer -/

/-- Source: DL 171/2001 [decreto] art. 15 n.º 2–4 (vigor 2026-02-17). After one year of requisition the worker is
integrated if the company is interested (and the worker joins); otherwise the worker leaves and keeps the public
link. -/
def integrated (companyInterest workerAccepts : Bool) : Bool := companyInterest && workerAccepts

def requisitionEnd (start : Date) : Date := addMonths start 12

/-- Source: DL 171/2001 [decreto] art. 15 n.º 3 (vigor 2026-02-17). Opt-out within 60 days of publication. -/
def optOutDeadline : Nat := publication.toDays + 60

/-- Base of the deductions to the CGA, for a worker integrated for good who chooses to keep that
link (`none` for the others). `vencimentoCategoria` is an input: the salary of the category held on
the date of the choice, with the career progressions already in it.

Source: DL 171/2001 [decreto] art. 15 n.º 5 (vigor 2026-02-17), «de acordo com o vencimento da
categoria do trabalhador à data da opção». -/
def baseDescontosCGA (integrado mantemCGA : Bool) (vencimentoCategoria : Cents) : Option Cents :=
  if integrado && mantemCGA then some vencimentoCategoria else none

/-- Base of the deductions of the same worker to the social security; zero if the pay is not above
the salary of the category.

Source: DL 171/2001 [decreto] art. 15 n.º 6 (vigor 2026-02-17), «sobre o eventual diferencial para a
remuneração efectivamente auferida pelo trabalhador». -/
def baseDescontosSegurancaSocial (integrado mantemCGA : Bool)
    (vencimentoCategoria remuneracao : Cents) : Option Cents :=
  if integrado && mantemCGA then some (max 0 (remuneracao - vencimentoCategoria)) else none

/-- Paid 2 000 € with a category of 1 500 €: 1 500 € for the CGA and 500 € for the social security.
-/
example :
    baseDescontosCGA true true 150000 = some 150000 ∧
    baseDescontosSegurancaSocial true true 150000 200000 = some 50000 ∧
    baseDescontosSegurancaSocial true true 150000 140000 = some 0 := by decide

/-! ## Art. 16 — early retirement -/

/-- Source: DL 171/2001 [decreto] art. 16 n.º 1 (vigor 2026-02-17). Any of: 25+ years of service; age 50+ and 20+
years of service; age 60+. -/
def retirementConditions (age service : Nat) : Bool :=
  decide (25 ≤ service) || (decide (50 ≤ age) && decide (20 ≤ service)) || decide (60 ≤ age)

/-- Source: DL 171/2001 [decreto] art. 16 n.º 1–3 (vigor 2026-02-17). Eligible if in effective service, the
conditions hold on a day within 180 days after publication, the request is filed within 120 days of publication,
and the company's opinion (due 30 days after filing) was given. -/
def retirementEligible (inService : Bool) (age service : Nat) (conditionsDay filed : Nat) (opinion : Bool) : Bool :=
  inService && retirementConditions age service &&
    decide (conditionsDay ≤ publication.toDays + 180) && decide (filed ≤ publication.toDays + 120) && opinion

def opinionDeadline (filed : Nat) : Nat := filed + 30

theorem retirement_conditions_after_filing :
    retirementEligible true 50 20 (publication.toDays + 150) (publication.toDays + 120) true = true ∧
    retirementEligible true 50 20 (publication.toDays + 150) (publication.toDays + 121) true = false := by
  decide

/-- Source: DL 171/2001 [decreto] art. 16 n.º 4 (vigor 2026-02-17). Pension with the 20 % bonus, capped at the
pension for 36 years (432 months); `p` is the general-law pension by months of service; result in cents × 100. -/
def bonusPension (p : Nat → Nat) (months : Nat) : Nat := min (p months * 120) (p 432 * 100)

theorem bonus_absorbed_at_30_years (k months : Nat) (h : 360 ≤ months) :
    bonusPension (fun m => k * m) months = k * 432 * 100 := by
  unfold bonusPension
  have : k * 432 * 100 ≤ k * months * 120 := by
    have := Nat.mul_le_mul_left k h
    calc k * 432 * 100 = k * 360 * 120 := by omega
      _ ≤ k * months * 120 := Nat.mul_le_mul_right 120 this
  exact Nat.min_eq_right this

/-- Source: DL 171/2001 [decreto] art. 16 n.º 5 (vigor 2026-02-17). No permanent paid service to the State or local
authorities in the 10 years after leaving the public administration. -/
def publicServiceBarred (left today : Date) : Bool := decide (today ≤ addMonths left 120)

/-- Source: DL 171/2001 [decreto] art. 16 n.º 6 (vigor 2026-02-17). Monthly contribution to CGA: the quotas of the
retired staff, up to the bonus amount. -/
def cgaContribution (quotas bonus : Cents) : Cents := min quotas bonus

/-! ## Annex arts. 11, 12, 13, 15 — corporate bodies and general meeting -/

/-- Source: DL 171/2001 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Three-year terms, the election year counting as
complete: elected in year `y`, the term covers `y`, `y+1`, `y+2`. -/
def termLastYear (electionYear : Nat) : Nat := electionYear + 2

theorem term_spans_three_years (y : Nat) : termLastYear y - y + 1 = 3 := by
  unfold termLastYear; omega

/-- Source: DL 171/2001 [anexo] art. 12 n.º 1–2 (vigor 1900-01-01). Directors designated by a minority that voted
against the winning list (`minority` out of `total` capital units): one if ≥ 10 %; one more if ≥ 49 % and
the board has five members (also designating the GA vice-chair). -/
def minorityDirectors (votedAgainst : Bool) (minority total boardSize : Nat) : Nat :=
  if !votedAgainst || minority * 100 < 10 * total then 0
  else if minority * 100 ≥ 49 * total && boardSize = 5 then 2 else 1

def minorityVicePresident (votedAgainst : Bool) (minority total : Nat) : Bool :=
  votedAgainst && decide (minority * 100 ≥ 49 * total)

theorem minority_threshold_gap :
    minorityDirectors true 9 100 5 = 0 ∧ minorityDirectors true 10 100 5 = 1 ∧
    minorityDirectors true 49 100 5 = 2 ∧ minorityDirectors true 49 100 3 = 1 := by decide

/-- Source: DL 171/2001 [anexo] art. 13 n.º 1 (vigor 1900-01-01). A voting shareholder may attend if the shares are
registered (or, if bearer, deposited) until 10 days before the first-call date. -/
def mayAttend (votingRights : Bool) (registeredOrDeposited : Nat) (firstCall : Nat) : Bool :=
  votingRights && decide (registeredOrDeposited + 10 ≤ firstCall)

/-- Who may require a GA. -/
inductive Requester | board | auditor | shareholders (share total : Nat)

/-- Source: DL 171/2001 [anexo] art. 15 n.º 2–3 (vigor 1900-01-01). The GA must meet when required in writing,
with a precise agenda and justification, by the board, the auditor, or shareholders holding ≥ 5 % of the capital. -/
def gaRequestValid (r : Requester) (written agenda justified : Bool) : Bool :=
  written && agenda && justified &&
    match r with
    | .board => true
    | .auditor => true
    | .shareholders s t => decide (s * 100 ≥ 5 * t)

end Law.Acts.DL_171_2001.P013
