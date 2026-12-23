import Law.Common
import Law.Prazos.Counting

/-!
# DL 161/2019 (Fundo Revive Natureza), batch 007

## Articles formalized
Decree: art. 5 (initial 30-year term, extendable), 10 (eligibility of the managing company: 100 000 000 € /
500 000 000 € ceilings, leverage, 30-day cure period; n.os 4 and 5 left out),
14-B (exclusion of properties:
ground, return to the owner, 10-day notification, certificate suffices for registry).
Annex I (Regulamento do Fundo): art. 3 (composition of the conselho geral, 15 % holders), 6 (three-year renewable
unpaid mandates), 8 (10 working days' notice, quorum, absolute majority of votes cast, casting vote, written
unanimous resolution, proxies), 10 (1,25 % a year management fee, quarterly in arrears, net asset value), 11
(n.º 2 n) 15 March submission, o) 30 days to the minister; the other alíneas are competences), 12 (ROC: three
years, renewable once), 14 (civil-year exercise, approval by 31 March), 15 (100 000 units, Turismo de Portugal
5 000 000 € in cash, 60-day valuation, unit value), 18 (sale of assets: binding opinions, two appraisers,
six-month reference date, mean floor, 20 % divergence, third appraisal), 19 (monthly unit value).
Nothing triaged.

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent. Percent comparisons are done by cross-multiplication. Appraisal
  means are kept doubled (sum of the two values) so nothing is rounded.
* Day periods are calendar days (`Date.addDays`) except art. 8 n.º 2, which says "dias úteis": working days are
  Monday–Friday that are not in a `holiday` predicate (parameter), counted strictly between the convocation day and
  the meeting day.
* Periods in years (arts. 5, 6 and 12) keep the calendar day.
* Judgment facts are `Bool` inputs: "motivos ambientais ou de ordenamento do território" (14-B), "de forma não
  temporária" (art. 10 n.º 3, defined in Reg. Delegado (UE) 231/2013 art. 4, not in the DB), the leverage methods of
  art. 10 n.º 2, the favourable binding opinions of art. 18 n.º 1.
* Art. 10 n.º 1: "no total" is read on the aggregate of the OII managed (directly or through linked companies);
  a) applies when any portfolio uses leverage, b) when none does and none has redemption rights within five years.
* Art. 10 (annex): the 1,25 % is applied to a NAV input per quarter, divided by four, floored in 10⁻⁵ cent; the
  statute does not say which NAV or how to round.
* Arts. 15 n.º 5 and 19 n.º 1: unit value = capital (resp. NAV) / number of units, floored to the cent; rounding is
  not stated.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `art10_unleveraged_redeemable_uncapped`, `art10_readings_differ`: depends on the reading. Decree
  art. 10 n.º 1 admits the companies whose portfolios «não excedam, no total, os seguintes limiares:
  a) (euro) 100 000 000, quando as carteiras incluam ativos adquiridos através do recurso ao efeito
  de alavancagem; b) (euro) 500 000 000, quando as carteiras não incluam […] e em relação às quais
  não existam direitos de reembolso que possam ser exercidos durante um período de cinco anos». A
  non-leveraged aggregate with redemption rights within five years falls under neither alínea.
  - with no applicable threshold nothing is exceeded: that company is eligible with no ceiling at
    all, while a leveraged one is capped at 100 000 000 €;
  - the aggregate must fit one of the two alíneas: that company is not eligible, whatever the
    amount. No defect.
* `art18_third_appraisal_undetermined`, `art18_third_appraisal_undetermined_high`: [anexo] art. 18
  n.º 7 values the property «pela média simples dos dois valores de avaliação que sejam mais
  próximos entre si ou pelo valor da terceira avaliação caso corresponda à média das anteriores». It
  settles the tie in which the third value is the mean of the others, and has no criterion for any
  other tie between two pairs. Where the ties fall depends on how closeness is measured, which n.º 7
  does not say. The theorems take the absolute difference, so they find the ties at c = 2a − b
  (whenever n.º 6 triggers) and c = 2b − a (for every a < b); with a percentage of the lower value,
  as in n.º 6, they would be elsewhere.

## Notes (not findings)
* Anexo art. 3 n.º 2: "qualquer detentor" of ≥ 15 % includes the founding subscribers already represented under
  n.º 1 (DGTF/State, ICNF, Turismo de Portugal); read literally they get a second seat. Turismo de Portugal's
  5 000 000 € is ≥ 15 % of initial capital iff the in-kind valuation is ≤ 28 333 333,33 €
  (`turismo_15pct_iff`). At most six holders can reach 15 %, so the council has at most 11 members plus the
  afetatária representatives of n.º 4 (`holders15_le_six`, `council_le_eleven`).
* Anexo art. 18 n.º 5 sets the floor at the mean of "os dois peritos"; when a third appraisal occurs the n.º 7 value
  can differ from that mean in either direction (`art18_n5_vs_n7_differ`); n.º 7 is read as the valuation that then
  governs, but the text does not say so expressly.
* Anexo art. 11 n.º 2 n) (submission by 15 March) and art. 14 n.º 3 (approval by 31 March) leave the council a
  16-day window; ministerial presentation within 30 days of approval ends by 30 April at the latest.
* Anexo art. 12: the ROC can serve at most 6 years (`roc_max_six_years`); council mandates (art. 6) have no
  renewal limit.

## Left out
* Decree art. 10 n.os 4 and 5 (matters left to the regulation; designation of the manager by portaria) and anexo
  art. 11 n.os 1, 2 a)–m), p), 3 are competences and standards of diligence with nothing to compute.
-/

namespace Law.Acts.DL_161_2019.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Decree art. 5 — term of the Fund -/

/-- Source: DL 161/2019 [decreto] art. 5 (vigor 1900-01-01). The Fund lasts an initial 30 years from its
constitution, plus any extension (in years) granted under the regulation in annex I. -/
def termEnd (constitution : Date) (extensionYears : Nat) : Date :=
  ⟨constitution.y + 30 + extensionYears, constitution.m, constitution.d⟩

/-! ## Decree art. 10 — eligibility of the managing company -/

/-- Source: DL 161/2019 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Leverage exists when the exposure of the OII is
increased by any method: cash or securities borrowing, derivative positions or any other means. -/
def leveraged (borrowing derivatives otherMeans : Bool) : Bool := borrowing || derivatives || otherMeans

/-- Aggregate of the real-estate OII managed directly or through linked companies (art. 10 n.º 1 "no total"). -/
structure Aggregate where
  aum : Cents
  anyLeverage : Bool
  anyRedemptionWithin5y : Bool

/-- Source: DL 161/2019 [decreto] art. 10 n.º 1 a), b) (vigor 1900-01-01). The applicable ceiling:
100 000 000 € with leverage, 500 000 000 € without leverage and without redemption rights in five years;
`none` when neither alínea applies. -/
def ceiling (g : Aggregate) : Option Cents :=
  if g.anyLeverage then some 10000000000
  else if !g.anyRedemptionWithin5y then some 50000000000
  else none

/-- Source: DL 161/2019 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Literal reading: eligible when the
managed total does not exceed the applicable threshold; with no applicable threshold nothing is exceeded. -/
def eligibleLiteral (g : Aggregate) : Bool :=
  match ceiling g with
  | some c => decide (g.aum ≤ c)
  | none => true

/-- Source: DL 161/2019 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Strict reading: the aggregate must fit one
of the alíneas a) or b) and stay within it. -/
def eligibleStrict (g : Aggregate) : Bool :=
  match ceiling g with
  | some c => decide (g.aum ≤ c)
  | none => false

/-- Source: DL 161/2019 [decreto] art. 10 n.º 3 (vigor 1900-01-01). After a non-temporary excess (Reg. Delegado
(UE) 231/2013 art. 4, an input) the company has 30 days from the day the threshold was exceeded to reduce. -/
def cureDeadline (exceededOn : Date) : Date := exceededOn.addDays 30

/-- Source: DL 161/2019 [decreto] art. 10 n.os 1, 3 (vigor 1900-01-01). Still compliant after an excess: a
temporary excess does not count; a non-temporary one is cured if the total is back within the ceiling by the
deadline. -/
def compliantAfterExcess (nonTemporary : Bool) (exceededOn : Date) (reducedOn : Option Date) : Bool :=
  !nonTemporary ||
    match reducedOn with
    | some r => decide (r ≤ cureDeadline exceededOn)
    | none => false

/-- Finding that depends on the reading: if the lack of a threshold means that nothing is exceeded,
a non-leveraged aggregate with early redemption rights has no ceiling, while a leveraged one is
capped at 100 000 000 €. No defect if the aggregate must fit one of the two alíneas
(`eligibleStrict`). -/
theorem art10_unleveraged_redeemable_uncapped (x : Cents) :
    eligibleLiteral ⟨x, false, true⟩ = true ∧
    (x > 10000000000 → eligibleLiteral ⟨x, true, false⟩ = false ∧
                       eligibleLiteral ⟨x, true, true⟩ = false) := by
  refine ⟨rfl, fun h => ?_⟩
  simp [eligibleLiteral, ceiling]; omega

/-- The two readings differ exactly on the case that neither alínea covers, even with 1 € under
management. -/
theorem art10_readings_differ (g : Aggregate) :
    eligibleLiteral g ≠ eligibleStrict g ↔ (g.anyLeverage = false ∧ g.anyRedemptionWithin5y = true) := by
  cases g with
  | mk a l r => cases l <;> cases r <;> simp [eligibleLiteral, eligibleStrict, ceiling]

example : eligibleStrict ⟨100, false, true⟩ = false := rfl

/-! ## Decree art. 14-B — exclusion of properties -/

/-- Source: DL 161/2019 [decreto] art. 14-B n.os 1, 2 (vigor 2024-10-13). The conselho geral may exclude a property
only on the ground that its purposes cannot be achieved for environmental or land-planning reasons; the excluded
property then returns to its owner's management. -/
def exclusionValid (deliberated impossibleForEnvOrPlanning : Bool) : Bool :=
  deliberated && impossibleForEnvOrPlanning

/-- Source: DL 161/2019 [decreto] art. 14-B n.º 2 (vigor 2024-10-13). The owners are notified of the exclusion
within 10 days of the deliberation. -/
def exclusionNoticeDeadline (deliberation : Date) : Date := deliberation.addDays 10

/-- Source: DL 161/2019 [decreto] art. 14-B n.º 3 (vigor 2024-10-13). The certificate of a valid exclusion
deliberation suffices to cancel the registration and extinguish the rights granted over the property. -/
def certificateSufficesForCancellation (deliberated impossibleForEnvOrPlanning : Bool) : Bool :=
  exclusionValid deliberated impossibleForEnvOrPlanning

/-! ## Annex art. 3 — composition of the conselho geral -/

/-- Source: DL 161/2019 [anexo] art. 3 n.º 2 (vigor 1900-01-01). A holder of at least 15 % of the units may
appoint a representative. -/
def holds15 (total units : Nat) : Bool := decide (15 * total ≤ 100 * units)

/-- Source: DL 161/2019 [anexo] art. 3 n.os 1–4 (vigor 1900-01-01). Members: president, DGTF, ICNF and Turismo de
Portugal (4), one per holder of ≥ 15 % of the units, one representative of the manager, plus the afetatária
representatives taking part in deliberations on their properties. -/
def councilSize (total : Nat) (holders : List Nat) (afetatariaReps : Nat) : Nat :=
  4 + holders.countP (fun u => holds15 total u) + 1 + afetatariaReps

theorem countP_mul_le (p : Nat → Bool) (c : Nat) :
    ∀ l : List Nat, (∀ u ∈ l, p u = true → c ≤ 100 * u) → l.countP p * c ≤ 100 * l.sum := by
  intro l
  induction l with
  | nil => intro _; simp
  | cons x xs ih =>
    intro h
    have ih' := ih (fun u hu hp => h u (List.mem_cons_of_mem x hu) hp)
    simp only [List.countP_cons, List.sum_cons]
    by_cases hx : p x = true
    · have := h x List.mem_cons_self hx
      simp only [hx, if_true]
      rw [Nat.add_mul]; omega
    · simp only [hx]; simp; omega

/-- At most six holders can reach 15 % of the units (holdings cannot sum above the total). -/
theorem holders15_le_six (total : Nat) (holders : List Nat) (hpos : 0 < total)
    (hsum : holders.sum ≤ total) : holders.countP (fun u => holds15 total u) ≤ 6 := by
  have h := countP_mul_le (fun u => holds15 total u) (15 * total) holders
    (fun u _ hp => by simpa [holds15] using hp)
  have h2 : holders.countP (fun u => holds15 total u) * (15 * total) ≤ 100 * total :=
    Nat.le_trans h (Nat.mul_le_mul_left _ hsum)
  generalize holders.countP (fun u => holds15 total u) = k at h2 ⊢
  rw [← Nat.mul_assoc, Nat.mul_comm k 15] at h2
  have : 15 * k ≤ 100 := Nat.le_of_mul_le_mul_right (by omega) hpos
  · omega

theorem council_le_eleven (total : Nat) (holders : List Nat) (hpos : 0 < total)
    (hsum : holders.sum ≤ total) : councilSize total holders 0 ≤ 11 := by
  have := holders15_le_six total holders hpos hsum
  unfold councilSize; omega

/-! ## Annex arts. 6 and 12 — mandates -/

/-- Source: DL 161/2019 [anexo] art. 6 n.os 1, 2 (vigor 1900-01-01). Council mandates last three years and are
renewable without limit; the office is unpaid. Years served after `renewals` renewals. -/
def councilYears (renewals : Nat) : Nat := 3 * (1 + renewals)

/-- Source: DL 161/2019 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Remuneration of a council member. -/
def councilRemuneration : Cents := 0

/-- Source: DL 161/2019 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The ROC mandate lasts three years and is
renewable once only. -/
def rocRenewalAllowed (renewals : Nat) : Bool := decide (renewals ≤ 1)

/-- Source: DL 161/2019 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Years served by the ROC. -/
def rocYears (renewals : Nat) : Nat := 3 * (1 + renewals)

theorem roc_max_six_years (r : Nat) (h : rocRenewalAllowed r = true) : rocYears r ≤ 6 := by
  simp [rocRenewalAllowed, rocYears] at *; omega

/-! ## Annex art. 8 — meetings -/

/-- Working days strictly between `a` and `b` (Mon–Fri, not a holiday). -/
def workingDaysBetween (holiday : Date → Bool) (a b : Date) : Nat :=
  (List.range (b.toDays - a.toDays - 1)).countP fun i =>
    let t := Date.ofDays (a.toDays + 1 + i)
    decide (Date.weekday t < 5) && !holiday t

/-- Source: DL 161/2019 [anexo] art. 8 n.os 1–3 (vigor 1900-01-01). A regular convocation: by the manager, in
writing, stating the ordinary/extraordinary nature and the agenda, at least 10 working days before the meeting. -/
def convocationValid (holiday : Date → Bool) (byManager inWriting statesNatureAndAgenda : Bool)
    (sent meeting : Date) : Bool :=
  byManager && inWriting && statesNatureAndAgenda && decide (10 ≤ workingDaysBetween holiday sent meeting)

/-- Source: DL 161/2019 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Quorum: a majority of the members present or
represented (a proxy under n.º 7 must be another member, for that meeting only). -/
def quorum (members presentOrRepresented : Nat) : Bool := decide (members < 2 * presentOrRepresented)

/-- Source: DL 161/2019 [anexo] art. 8 n.os 4–6 (vigor 1900-01-01). A resolution passes by unanimous written
resolution, or, with quorum, by an absolute majority of the votes cast, the president (or substitute) having a
casting vote in a tie. -/
def passes (unanimousWritten : Bool) (members presentOrRepresented votesFor votesAgainst : Nat)
    (presidentVotesFor : Bool) : Bool :=
  unanimousWritten ||
    (quorum members presentOrRepresented &&
      (decide (votesFor > votesAgainst) || (decide (votesFor = votesAgainst) && presidentVotesFor)))

/-- The casting vote only decides ties. -/
theorem casting_vote_only_in_ties (m p f a : Nat) (h : f ≠ a) :
    passes false m p f a true = passes false m p f a false := by
  simp [passes, h]

example : workingDaysBetween (fun _ => false) ⟨2026, 12, 1⟩ ⟨2026, 12, 15⟩ = 9 := by decide

/-! ## Annex art. 10 — management fee -/

/-- Source: DL 161/2019 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Net asset value: the sum of the assets less the
commissions and charges borne up to the valuation. -/
def netAssetValue (assets feesAndCharges : Cents) : Cents := assets - feesAndCharges

/-- Source: DL 161/2019 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Management fee of 1,25 % a year on the NAV,
paid quarterly in arrears by the Fund: one quarter's instalment, in 10⁻⁵ cent. -/
def quarterlyFee (nav : Cents) : Int := scaled nav 1250 / 4

/-! ## Annex arts. 11 and 14 — accounts calendar -/

/-- Source: DL 161/2019 [anexo] art. 14 n.º 1 (vigor 1900-01-01). The exercise is the civil year. -/
def exerciseOf (d : Date) : Nat := d.y

/-- Source: DL 161/2019 [anexo] art. 11 n.º 2 n) (vigor 1900-01-01). The manager submits the reports and accounts
of year `y`, with the ROC report, to the conselho geral by 15 March of the next year. -/
def submissionOnTime (y : Nat) (withRocReport : Bool) (submitted : Date) : Bool :=
  withRocReport && decide (submitted ≤ ⟨y + 1, 3, 15⟩)

/-- Source: DL 161/2019 [anexo] art. 14 n.os 2, 3 (vigor 1900-01-01). The accounts, certified by a ROC, are
approved by the conselho geral by 31 March of the next year. -/
def approvalOnTime (y : Nat) (certifiedByRoc : Bool) (approved : Date) : Bool :=
  certifiedByRoc && decide (approved ≤ ⟨y + 1, 3, 31⟩)

/-- Source: DL 161/2019 [anexo] art. 11 n.º 2 o) (vigor 1900-01-01). The approved reports and accounts go to the
tourism minister within 30 days of approval. -/
def ministerDeadline (approved : Date) : Date := approved.addDays 30

example : ministerDeadline ⟨2026, 3, 31⟩ = ⟨2026, 4, 30⟩ := by decide

/-! ## Annex art. 15 — initial capital -/

/-- Source: DL 161/2019 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Initial capital is split into 100 000 units. -/
def initialUnits : Nat := 100000

/-- Source: DL 161/2019 [anexo] art. 15 n.º 2 c) (vigor 1900-01-01). Turismo de Portugal subscribes 5 000 000 € in
cash. -/
def turismoCash : Cents := 500000000

/-- Source: DL 161/2019 [anexo] art. 15 n.º 3 (vigor 1900-01-01). The in-kind contributions are valued within 60
days of the publication of the Regulamento (published with the decree, DR of 2019-10-25). -/
def valuationDeadline : Date := (⟨2019, 10, 25⟩ : Date).addDays 60

example : valuationDeadline = ⟨2019, 12, 24⟩ := by decide

/-- Source: DL 161/2019 [anexo] art. 15 n.os 1, 5 (vigor 1900-01-01). Unit value: total subscribed capital (in-kind
valuation of the State and ICNF plus Turismo's cash) divided by 100 000 units, floored to the cent. -/
def initialUnitValue (inKindValuation : Cents) : Cents :=
  (inKindValuation + turismoCash) / (initialUnits : Int)

/-- Turismo de Portugal reaches the 15 % of annex art. 3 n.º 2 iff the in-kind valuation is at most
28 333 333,33 € (i.e. 85/15 of its 5 000 000 €). -/
theorem turismo_15pct_iff (v : Cents) (hv : 0 ≤ v) :
    15 * (v + turismoCash) ≤ 100 * turismoCash ↔ v ≤ 2833333333 := by
  unfold turismoCash Cents at *; omega

/-! ## Annex art. 18 — sale of assets -/

/-- Source: DL 161/2019 [anexo] art. 18 n.os 1–3 (vigor 1900-01-01). Sale of rights over private-domain properties
needs the favourable binding opinions of owner and afetatária, given at the meeting (in person with a mandate, or
in writing in time); other assets do not need them. -/
def opinionsOk (privateDomain ownerFavourable afetatariaFavourable : Bool) : Bool :=
  !privateDomain || (ownerFavourable && afetatariaFavourable)

/-- Source: DL 161/2019 [anexo] art. 18 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. At least two CMVM-registered appraisers, with a reference
date not more than six months before the contract fixing the price. -/
def appraisalsOk (appraisers : Nat) (reference contract : Date) : Bool :=
  decide (2 ≤ appraisers) && decide (mesesAntes contract 6 ≤ reference) &&
    decide (reference ≤ contract)

/-- Contract on 31 August: the reference date may be 28 February, not the 27th. -/
example :
    appraisalsOk 2 ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = true ∧
    appraisalsOk 2 ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = false := by decide

/-- Source: DL 161/2019 [anexo] art. 18 n.º 6 (vigor 1900-01-01). A third appraisal is needed when the two values
differ by more than 20 % of the lower one. -/
def needsThird (a b : Int) : Bool := decide (20 * min a b < 100 * (max a b - min a b))

/-- Source: DL 161/2019 [anexo] art. 18 n.º 5 (vigor 1900-01-01). Price floor: simple mean of the two appraisals
(returned doubled: `a + b`). -/
def floorTwice (a b : Int) : Int := a + b

/-- Source: DL 161/2019 [anexo] art. 18 n.º 7 (vigor 1900-01-01). Value after a third appraisal (doubled): the third
value if it equals the mean of the first two, else the mean of the closest pair; `none` if two pairs tie. -/
def thirdValueTwice (a b c : Int) : Option Int :=
  if 2 * c = a + b then some (2 * c)
  else
    let dab := (a - b).natAbs
    let dac := (a - c).natAbs
    let dbc := (b - c).natAbs
    if dab < dac ∧ dab < dbc then some (a + b)
    else if dac < dab ∧ dac < dbc then some (a + c)
    else if dbc < dab ∧ dbc < dac then some (b + c)
    else none

/-- Finding: art. 18 n.º 7 has no criterion for a tie. With closeness as the absolute difference,
for every pair a < b that triggers a third appraisal the third value c = 2a − b makes (a,b) and
(a,c) equally close, with different means. -/
theorem art18_third_appraisal_undetermined (a b : Int) (hab : a < b) (_h : needsThird a b = true) :
    thirdValueTwice a b (2 * a - b) = none := by
  unfold thirdValueTwice
  have h1 : ¬ (2 * (2 * a - b) = a + b) := by omega
  simp only [h1, if_false]
  have e1 : (a - b).natAbs = (a - (2 * a - b)).natAbs := by
    rw [show a - (2 * a - b) = b - a by omega, ← Int.natAbs_neg]; congr 1; omega
  simp only [e1, Nat.lt_irrefl, false_and, if_false]
  split
  · rename_i h; omega
  · rfl

/-- Finding, other side: again with the absolute difference, c = 2b − a ties (a,b) and (b,c). The
value c is always positive. -/
theorem art18_third_appraisal_undetermined_high (a b : Int) (hab : a < b) :
    thirdValueTwice a b (2 * b - a) = none := by
  unfold thirdValueTwice
  have h1 : ¬ (2 * (2 * b - a) = a + b) := by omega
  simp only [h1, if_false]
  have e1 : (a - b).natAbs = (b - (2 * b - a)).natAbs := by
    rw [show b - (2 * b - a) = a - b by omega]
  simp only [e1, Nat.lt_irrefl, and_false, if_false]
  split
  · rename_i h; omega
  · rfl

example : needsThird 10000000 13000000 = true ∧ thirdValueTwice 10000000 13000000 7000000 = none := by decide

/-- Note: n.º 5 (mean of the first two) and n.º 7 (value after the third appraisal) differ. -/
theorem art18_n5_vs_n7_differ :
    needsThird 10000000 15000000 = true ∧
    thirdValueTwice 10000000 15000000 14500000 = some 29500000 ∧
    floorTwice 10000000 15000000 = 25000000 := by decide

/-- Source: DL 161/2019 [anexo] art. 18 n.os 5–7 (vigor 1900-01-01). Sale price admissible: not below the governing
mean (n.º 5, or n.º 7 when a third appraisal was required); undetermined n.º 7 cases are rejected. -/
def priceOk (a b : Int) (third : Option Int) (price : Int) : Bool :=
  if needsThird a b then
    match third with
    | some c => match thirdValueTwice a b c with
      | some v => decide (v ≤ 2 * price)
      | none => false
    | none => false
  else decide (floorTwice a b ≤ 2 * price)

/-! ## Annex art. 19 — monthly unit value -/

/-- Source: DL 161/2019 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Reference date of the monthly valuation: the last
day of the month (18:00). -/
def valuationDay (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 161/2019 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Unit value: NAV divided by the number of units,
floored to the cent. -/
def unitValue (nav : Cents) (units : Nat) : Cents := nav / (units : Int)

/-- At launch (no fees yet) art. 19 gives the same unit value as art. 15 n.º 5. -/
theorem launch_unit_value_consistent (v : Cents) :
    unitValue (netAssetValue (v + turismoCash) 0) initialUnits = initialUnitValue v := by
  simp [unitValue, netAssetValue, initialUnitValue]

end Law.Acts.DL_161_2019.P007
