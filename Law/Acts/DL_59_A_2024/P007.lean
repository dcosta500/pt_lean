import Law.Common

/-!
# DL 59-A/2024 (support measures after the September 2024 rural fires), batch 007

## Articles formalized
* [corpo] 4: one-year minimum duration of the family supports, extension only on evaluation (n.º 4).
* [corpo] 6: total exemption of contributions for 6 months, extendable by at most 6 on evaluation (a)); 50 %
  reduction of the employer rate for 3 years for hires of workers made unemployed by the fires (b)); non-cumulation.
* [corpo] 10: 3-month incentive, extendable on evaluation; cap: normal gross pay minus the contribution, at most twice
  the RMMG, plus food and transport support; n.º 3 temporary change of functions.
* [corpo] 11: 3-month incentive to independent workers whose income was directly affected, extendable on evaluation.
* [corpo] 15: payment without surcharges of obligations whose term ends 15 Sep–31 Oct 2024 (n.º 1) or IMI instalments
  of CIMI art. 120 n.º 1 b)–c) ending in November 2024 (n.º 2), if paid by 31 Dec 2024 and invoked by residents (n.º 3).
* [corpo] 16: proof of ownership (n.º 4), registration by authentic document after edital and 90 days (n.º 5),
  reversion to the municipality (n.º 6), 2-year execution period (n.º 7), 100 % up to 250 000 € and 85 % above
  (n.º 8 a)–b), n.º 16), rent support (n.º 8 c), n.º 18 five-year limit), 50/40/10 payment tranches (n.º 9),
  10 % enlargement (n.º 11), equipment value (n.º 14), second homes (n.º 22).
* [corpo] 18: opening of calls (15 days after Lei 13/2025), analysis (15 days), contracts (3 days), 30 % advance within
  15 days, invoices up to 85 %, then receipts.
* [corpo] 20: one-off support up to 10 000 €, minimum eligible expense 100 €.
* [corpo] 21: baldios support up to 200 % (n.º 5), calls in 2025 (n.º 6), hunting-zone fee exemption for 2024–2025
  (n.º 9).
* [corpo] 22: FEM calls within 5 days of publication, 100 % central share.
* [corpo] 23-A: survey of burnt areas within 15 days of the publication of Lei 13/2025.
* [corpo] 26: applications until 31 March 2025.
* [corpo] 31: at least 3 invitees, ≤ 5 direct awards per contractor, ≤ 20 dwellings per direct award.
* [corpo] 32: 10-day opinion, 10-day tacit approvals, 40 000 000 € cap per governmental area.
* [corpo] 33: 10-day tacit approval of opinions absent opposition.
* [corpo] 37: regulation within 5 days of publication.

## Modelling choices and readings
* Money in `Cents`; percentages via `scaled` (units of 10⁻⁵ cent), exact (the text never says how to round).
* Publication date of DL 59-A/2024: 2024-09-27 (DR header shown by `show`); Lei 13/2025 "de 20 de fevereiro" is
  dated 2025-02-20 as written in arts. 18 and 23-A. All "prazo de N dias" are counted as calendar days from the trigger
  (`Date.addDays`); the text does not say otherwise. "2 anos" (16 n.º 7) is the same day and month two years later.
* Judgment facts ("mediante avaliação", "motivo atendível", "efetiva ligação", necessity of enlargement) are `Bool`.
* 10 n.º 2: "não podendo ultrapassar ... duas vezes a RMMG, acrescido de apoio à alimentação, de apoio ao transporte"
  is read with the food and transport support added on top of the 2 × RMMG cap (`art10Cap`); the other reading
  (allowances inside the cap) is `art10CapInside`; `art10_readings_differ`.
* 16 n.º 8 c): the rent to be co-funded is first limited to the municipal median, then the pre-fire rent is deducted.
* 16 n.º 14 adds the equipment value to a) and c); since every n.º 8 b) case also uses a) for its first 250 000 €,
  the model adds it to every housing support.
* 6 b): the employer rate due is kept exactly as twice the rate (`art6bRateTimes2`) to avoid halving odd rates.

## Findings
* `art16_short_works_revert`, `art16_opposition_reverts`: depends on the reading. The
  authentic-document route needs «um prazo de 90 dias a contar da data em que se inicie o
  procedimento» (16 n.º 5 b)), during which anyone interested may oppose in court «com efeito
  suspensivo». The procedure «decorre simultaneamente à execução da empreitada, devendo concluir-se
  até ao fim daquela, sob pena da habitação reverter a favor do município» (n.º 6).
  - the procedure cannot start before the works and must finish, the 90 days and the opposition
    included, before they end: if the works last less than 90 days, or an opposition outlasts them,
    the dwelling reverts whatever the beneficiary does;
  - the procedure may start before the works, or the suspensive effect of the opposition also
    suspends the period of n.º 6: it can be finished in time. No defect.

## Notes (not findings)
* 16 n.º 22: "pelo menos 50 %, até um máximo de 100 000 €" cannot both hold for a cost above 200 000 €
  (`art16_secondHome_conflict`); read with the cap prevailing, the rest via the credit line the same sentence offers.
* 16 n.º 3 refers to "nos termos do previsto no n.º 16" (relocation support); harmless.
* 37 b) and d) both assign art. 19 (to labour/social security and to agriculture); a joint competence, no rule changes.
* 37 sets a 5-day deadline counted from publication (2024-09-27) in a text in force since 2025-02-21.

## Left out (triaged)
* 21-B (report to Parliament, deadline without a stated trigger), 23-B (programmatic local development contracts).
-/

namespace Law.Acts.DL_59_A_2024.P007
open Law

/-- Publication of DL 59-A/2024 (DR n.º 188/2024, Suplemento, 2024-09-27), the trigger of arts. 22 and 37. -/
def publication : Date := ⟨2024, 9, 27⟩

/-- Lei 13/2025 "de 20 de fevereiro", the trigger of arts. 18 n.º 2 and 23-A n.º 1 (date as written there). -/
def lei13_2025 : Date := ⟨2025, 2, 20⟩

/-- A base period in months plus an extension; the extension needs an evaluation. `none` = not admissible. -/
def periodWithExtension (base ext : Nat) (evaluation : Bool) : Option Nat :=
  if ext = 0 || evaluation then some (base + ext) else none

/-! ## Art. 4 -/

/-- Source: DL 59-A/2024 [corpo] art. 4 n.º 4 (vigor 2025-02-21). Family supports last at least 12 months; any
extension beyond the granted period requires an evaluation of the beneficiaries' economic and social situation. -/
def art4DurationOk (grantedMonths extMonths : Nat) (evaluation : Bool) : Bool :=
  12 ≤ grantedMonths && (periodWithExtension grantedMonths extMonths evaluation).isSome

/-! ## Art. 6 -/

/-- Source: DL 59-A/2024 [corpo] art. 6 a) (vigor 1900-01-01). Total exemption: companies and independent workers
whose activity was directly affected, not cumulated with another measure for the same end; 6 months, extendable on
evaluation by at most an equal period. Returns the admissible exemption months, `none` if not admissible. -/
def art6aMonths (companyOrIndependent directlyAffected otherMeasureSameEnd : Bool)
    (extMonths : Nat) (evaluation : Bool) : Option Nat :=
  if companyOrIndependent && directlyAffected && !otherMeasureSameEnd && extMonths ≤ 6 then
    periodWithExtension 6 extMonths evaluation
  else none

theorem art6a_at_most_twelve (a b c : Bool) (e : Nat) (ev : Bool) (m : Nat)
    (h : art6aMonths a b c e ev = some m) : m ≤ 12 := by
  unfold art6aMonths periodWithExtension at h
  by_cases hc : (a && b && !c && decide (e ≤ 6)) = true
  · rw [if_pos hc] at h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    by_cases h2 : (decide (e = 0) || ev) = true
    · rw [if_pos h2] at h; simp at h; omega
    · rw [if_neg h2] at h; simp at h
  · rw [if_neg hc] at h; simp at h

/-- Source: DL 59-A/2024 [corpo] art. 6 b) (vigor 1900-01-01). Employer rate for a hired worker made unemployed
directly by the fires: 50 % of the employer rate during the first 36 months (not cumulated with another measure for
the same end). Returned as twice the rate due (exact). -/
def art6bRateTimes2 (employerRate : Rate) (unemployedByFires otherMeasureSameEnd : Bool)
    (monthsSinceHire : Nat) : Int :=
  if unemployedByFires && !otherMeasureSameEnd && monthsSinceHire < 36 then employerRate
  else 2 * employerRate

theorem art6b_halved_then_full (r : Rate) :
    art6bRateTimes2 r true false 35 = r ∧ art6bRateTimes2 r true false 36 = 2 * r := by
  simp [art6bRateTimes2]

/-! ## Arts. 10 and 11 -/

/-- Source: DL 59-A/2024 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Companies demonstrating the need to keep jobs whose
viability is expected to be affected by the fires: 3 months, extension on evaluation by the social security services. -/
def art10Months (needDemonstrated : Bool) (extMonths : Nat) (evaluation : Bool) : Option Nat :=
  if needDemonstrated then periodWithExtension 3 extMonths evaluation else none

/-- Source: DL 59-A/2024 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Monthly cap per worker: normal gross pay minus the
social security contribution, at most 2 × RMMG, plus food and transport support (allowances on top of the cap). -/
def art10Cap (grossPay contribution rmmg food transport : Cents) : Cents :=
  min (grossPay - contribution) (2 * rmmg) + food + transport

/-- Alternative reading of art. 10 n.º 2: the allowances count inside the 2 × RMMG ceiling. -/
def art10CapInside (grossPay contribution rmmg food transport : Cents) : Cents :=
  min (grossPay - contribution + food + transport) (2 * rmmg)

theorem art10_readings_differ :
    art10Cap 300000 33000 87000 15000 5000 ≠ art10CapInside 300000 33000 87000 15000 5000 := by decide

theorem art10Cap_le (g c r f t : Cents) : art10Cap g c r f t ≤ 2 * r + f + t := by
  unfold art10Cap; simp only [Cents] at *; omega

/-- Source: DL 59-A/2024 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The incentive does not suspend the contract; the
employer may assign other functions only to prevent or repair serious harm caused by the fires and without a
substantial change of the worker's position. -/
def art10OtherFunctionsAllowed (preventsSeriousHarmFromFires substantialChange : Bool) : Bool :=
  preventsSeriousHarmFromFires && !substantialChange

/-- Source: DL 59-A/2024 [corpo] art. 11 (vigor 1900-01-01). Independent workers whose income was directly affected:
3 months, extension on evaluation by the social security services. -/
def art11Months (incomeDirectlyAffected : Bool) (extMonths : Nat) (evaluation : Bool) : Option Nat :=
  if incomeDirectlyAffected then periodWithExtension 3 extMonths evaluation else none

/-! ## Art. 15 -/

/-- Source: DL 59-A/2024 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Applies to taxpayers (and their certified
accountants) resident or domiciled in the covered parishes who invoke it as "motivo atendível". -/
def art15Applies (residentInCoveredParish invoked : Bool) : Bool := residentInCoveredParish && invoked

/-- Source: DL 59-A/2024 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Contributory and tax obligations whose term ends
between 15 Sep and 31 Oct 2024 may be met without surcharge or penalty until 31 Dec 2024. -/
def art15n1NoSurcharge (termEnd paid : Date) (resident invoked : Bool) : Bool :=
  art15Applies resident invoked && decide (⟨2024, 9, 15⟩ ≤ termEnd) && decide (termEnd ≤ ⟨2024, 10, 31⟩) &&
    decide (paid ≤ ⟨2024, 12, 31⟩)

/-- Source: DL 59-A/2024 [corpo] art. 15 n.º 2 (vigor 1900-01-01). The IMI payment of CIMI art. 120 n.º 1 b)–c)
whose term ends in November 2024 may be met without surcharge until 31 Dec 2024. -/
def art15n2NoSurcharge (imiAlineaBorC : Bool) (termEnd paid : Date) (resident invoked : Bool) : Bool :=
  art15Applies resident invoked && imiAlineaBorC && termEnd.y == 2024 && termEnd.m == 11 &&
    decide (paid ≤ ⟨2024, 12, 31⟩)

/-- An obligation term ending on 5 November 2024 is relieved only if it is the IMI instalment of n.º 2. -/
theorem art15_november_only_imi :
    art15n1NoSurcharge ⟨2024, 11, 5⟩ ⟨2024, 12, 20⟩ true true = false ∧
    art15n2NoSurcharge true ⟨2024, 11, 5⟩ ⟨2024, 12, 20⟩ true true = true := by decide

/-! ## Art. 16 -/

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 4 (vigor 2025-02-21). Proof of ownership and permanent residence: the
register, or, failing it, at least 3 oral testimonies before a registrar or notary recorded in an authentic document. -/
def art16OwnershipProved (registered : Bool) (testimonies : Nat) (authenticDocument : Bool) : Bool :=
  registered || (3 ≤ testimonies && authenticDocument)

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 5 (vigor 2025-02-21). The authentic document suffices for registration
after an edital in the municipality and 90 days from the start of the procedure, with no pending judicial opposition
(which has suspensive effect). Days are day numbers. -/
def art16RegistrationAllowed (edital : Bool) (procStart today : Nat) (oppositionPending : Bool) : Bool :=
  edital && decide (procStart + 90 ≤ today) && !oppositionPending

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 6 (vigor 2025-02-21). The procedure runs alongside the works and must be
concluded by their end, otherwise the dwelling reverts to the municipality. -/
def art16Reverts (procConcluded worksEnd : Nat) : Bool := decide (worksEnd < procConcluded)

/-- Finding that depends on the reading: if the procedure cannot start before the works and these
last less than 90 days, every day on which registration becomes possible (16 n.º 5 b)) is after
their end: the dwelling reverts (n.º 6). No defect if the procedure may start earlier. -/
theorem art16_short_works_revert (e : Bool) (worksStart worksEnd procStart t : Nat)
    (hSim : worksStart ≤ procStart) (hShort : worksEnd < worksStart + 90)
    (hReg : art16RegistrationAllowed e procStart t false = true) : art16Reverts t worksEnd = true := by
  unfold art16RegistrationAllowed at hReg
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hReg
  unfold art16Reverts; simp; omega

/-- Finding that depends on the reading: if the opposition does not suspend the period of 16 n.º 6,
one pending until day `oppEnd`, after the end of the works, puts every admissible registration day
after them, so the dwelling reverts, however long the works were. No defect if it suspends that
period. -/
theorem art16_opposition_reverts (e : Bool) (procStart worksEnd oppEnd t : Nat) (hLate : worksEnd < oppEnd)
    (hReg : art16RegistrationAllowed e procStart t (decide (t < oppEnd)) = true) :
    art16Reverts t worksEnd = true := by
  unfold art16RegistrationAllowed at hReg
  simp only [Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true', decide_eq_false_iff_not] at hReg
  unfold art16Reverts; simp; omega

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 7 (vigor 2025-02-21). Works, acquisition or lease within 2 years of the
notification of approval by the CCDR, unless the failure is not attributable to the beneficiary. -/
def art16WithinTwoYears (notified done : Date) (attributable : Bool) : Bool :=
  decide (done ≤ ⟨notified.y + 2, notified.m, notified.d⟩) || !attributable

/-- 250 000 € in cents. -/
def art16FullBand : Cents := 25000000

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 8 a)-b) (vigor 2025-02-21). Support for an assessed value (art. 2 n.º 2):
100 % up to 250 000 €, 85 % of the excess; the same amount applies to relocation under n.º 16. Units 10⁻⁵ cent. -/
def art16HousingSupport (assessed : Cents) : Int :=
  if assessed ≤ art16FullBand then scaled assessed 100000
  else scaled art16FullBand 100000 + scaled (assessed - art16FullBand) 85000

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 14 (vigor 2025-02-21). The assessed equipment value (n.º 13) is added in
full to the housing support. Units 10⁻⁵ cent. -/
def art16SupportWithEquipment (assessed equipment : Cents) : Int :=
  art16HousingSupport assessed + scaled equipment 100000

theorem art16_support_bounds (a : Cents) (h : 0 ≤ a) :
    scaled a 85000 ≤ art16HousingSupport a ∧ art16HousingSupport a ≤ scaled a 100000 := by
  unfold art16HousingSupport scaled art16FullBand; simp only [Cents] at *; split <;> omega

theorem art16_support_mono (a b : Cents) (h : a ≤ b) : art16HousingSupport a ≤ art16HousingSupport b := by
  unfold art16HousingSupport scaled art16FullBand; simp only [Cents] at *; split <;> split <;> omega

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 8 c) (vigor 2025-02-21). Monthly rent support: 100 % of the difference
between the rent to be co-funded (limited to the municipal median of the previous quarter) and the pre-fire rent. -/
def art16RentSupport (preFireRent newRent median : Cents) : Cents :=
  max 0 (min newRent median - preFireRent)

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 18 (vigor 2025-02-21). The monthly rent support lasts at most 5 years. -/
def art16RentMonthsOk (months : Nat) : Bool := months ≤ 60

theorem art16_rent_le_median (p n m : Cents) (hp : 0 ≤ p) (hm : 0 ≤ m) : art16RentSupport p n m ≤ m := by
  unfold art16RentSupport; simp only [Cents] at *; omega

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 9 (vigor 2025-02-21). Tranche k (1, 2, 3) of the n.º 8 a)-b) support, in
milli-percent: 50 % on the contract, 40 % on receipts of expenses exceeding the first tranche, 10 % at the end of the
works with the joint CCDR/municipality report and proof of registration. -/
def art16TrancheShare : Nat → Rate
  | 1 => 50000
  | 2 => 40000
  | 3 => 10000
  | _ => 0

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 9 (vigor 2025-02-21). Condition for paying tranche k. -/
def art16TrancheDue (k : Nat) (contract receiptsExceedFirst worksDone jointReport registered : Bool) : Bool :=
  match k with
  | 1 => contract
  | 2 => contract && receiptsExceedFirst
  | 3 => contract && worksDone && jointReport && registered
  | _ => false

theorem art16_tranches_total :
    art16TrancheShare 1 + art16TrancheShare 2 + art16TrancheShare 3 = 100000 := by decide

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 11 (vigor 2025-02-21). Enlargement of the construction area and façade
height by at most 10 %, only if the project demonstrates it is needed for safety, health, thermal efficiency or
accessibility; otherwise no enlargement. -/
def art16EnlargementOk (origArea newArea origHeight newHeight : Nat) (needDemonstrated : Bool) : Bool :=
  if needDemonstrated then newArea * 10 ≤ origArea * 11 && newHeight * 10 ≤ origHeight * 11
  else newArea ≤ origArea && newHeight ≤ origHeight

/-- 100 000 € in cents. -/
def art16SecondHomeCap : Cents := 10000000

/-- Source: DL 59-A/2024 [corpo] art. 16 n.º 22 (vigor 2025-02-21). Second-home support to victims with an effective
link to the locality: at least 50 % of the cost, at most 100 000 €; the rest via a state-guaranteed credit line with
interest at most 3 % (rate in milli-percent). -/
def art16SecondHomeOk (effectiveLink : Bool) (cost support : Cents) (creditRate : Rate) : Bool :=
  effectiveLink && decide (2 * support ≥ cost) && decide (support ≤ art16SecondHomeCap) && decide (creditRate ≤ 3000)

/-- Note: above 200 000 € of cost, "pelo menos 50 %" and "até um máximo de 100 000 €" cannot both be met. -/
theorem art16_secondHome_conflict (cost s : Cents) (r : Rate) (h : 20000000 < cost) :
    art16SecondHomeOk true cost s r = false := by
  unfold art16SecondHomeOk art16SecondHomeCap
  simp only [Cents, Rate] at *
  by_cases h1 : 2 * s ≥ cost
  · have h2 : ¬ s ≤ 10000000 := by simp only [Cents] at *; omega
    simp [h1, h2]
  · simp [h1]

/-! ## Art. 18 -/

/-- Source: DL 59-A/2024 [corpo] art. 18 n.º 2 (vigor 2025-02-21). Calls open within 15 days of the publication of
Lei 13/2025; applications analysed within 15 days of submission. -/
def art18CallOpenOk (opened : Date) : Bool := decide (opened ≤ lei13_2025.addDays 15)

/-- Source: DL 59-A/2024 [corpo] art. 18 n.º 2 (vigor 2025-02-21). Analysis at most 15 days after submission. -/
def art18AnalysisOk (submitted analysed : Date) : Bool := decide (analysed ≤ submitted.addDays 15)

/-- Source: DL 59-A/2024 [corpo] art. 18 n.º 3 (vigor 2025-02-21). Final contracts made available at most 3 days after
the beneficiary accepts the decision. -/
def art18ContractOk (accepted available : Date) : Bool := decide (available ≤ accepted.addDays 3)

/-- Source: DL 59-A/2024 [corpo] art. 18 n.º 4 (vigor 2025-02-21). 30 % advance within 15 days of signing. Units
10⁻⁵ cent. -/
def art18Advance (total : Cents) : Int := scaled total 30000

/-- Source: DL 59-A/2024 [corpo] art. 18 n.º 4 (vigor 2025-02-21). The advance is due within 15 days of signing. -/
def art18AdvanceOnTime (signed paid : Date) : Bool := decide (paid ≤ signed.addDays 15)

/-- Basis of the next payment under art. 18 n.º 4. -/
inductive Art18Basis | invoices | receipts deriving DecidableEq, Repr

/-- Source: DL 59-A/2024 [corpo] art. 18 n.º 4 (vigor 2025-02-21). Payments go against invoices until 85 % of the
total has been paid, then against receipts for the remaining expenses. -/
def art18Basis (paidSoFar total : Cents) : Art18Basis :=
  if paidSoFar * 100 < total * 85 then .invoices else .receipts

theorem art18_after_advance_invoices (total : Cents) (h : 0 < total) :
    art18Basis (total * 30 / 100) total = .invoices := by
  unfold art18Basis; simp only [Cents] at *
  rw [if_pos (by omega)]

/-! ## Art. 20 -/

/-- Source: DL 59-A/2024 [corpo] art. 20 (vigor 2025-02-21). One-off support to farmers for losses (even undocumented)
to animals, crops, plantations, machinery, equipment and support spaces: the loss up to 10 000 €, nothing below the
100 € minimum eligible expense or if already received. -/
def art20Support (loss : Cents) (eligibleDamage alreadyReceived : Bool) : Cents :=
  if eligibleDamage && !alreadyReceived && 10000 ≤ loss then min loss 1000000 else 0

theorem art20_cliff : art20Support 9999 true false = 0 ∧ art20Support 10000 true false = 10000 := by decide

theorem art20_le_cap (l : Cents) (e r : Bool) : art20Support l e r ≤ 1000000 := by
  unfold art20Support; simp only [Cents] at *; split <;> omega

/-! ## Art. 21 -/

/-- Source: DL 59-A/2024 [corpo] art. 21 n.º 5 (vigor 2025-02-21). The baldios support (n.º 4), which may include
improvements, is limited to 200 % of the art. 2 n.º 2 assessment. -/
def art21BaldiosOk (support assessed : Cents) : Bool := decide (support ≤ 2 * assessed)

/-- Source: DL 59-A/2024 [corpo] art. 21 n.º 6 (vigor 2025-02-21). Reforestation calls are opened in 2025. -/
def art21CallYearOk (opened : Date) : Bool := opened.y == 2025

/-- Source: DL 59-A/2024 [corpo] art. 21 n.º 9 (vigor 2025-02-21). Hunting-zone managers whose territory was affected
are exempt from the annual fees of 2024 and 2025. -/
def art21HuntingFeeExempt (territoryAffected : Bool) (feeYear : Nat) : Bool :=
  territoryAffected && (feeYear == 2024 || feeYear == 2025)

/-! ## Arts. 22, 23-A, 26 -/

/-- Source: DL 59-A/2024 [corpo] art. 22 n.º 1 (vigor 2025-02-21). FEM applications opened within 5 days of the
publication of the decree-law. -/
def art22OpeningOk (opened : Date) : Bool := decide (opened ≤ publication.addDays 5)

/-- Source: DL 59-A/2024 [corpo] art. 22 n.º 2 (vigor 2025-02-21). Central administration share of the FEM contracts:
100 % (milli-percent), the n.º 3 of art. 6 of DL 384/87 limit not applying. -/
def art22CentralShare : Rate := 100000

/-- Source: DL 59-A/2024 [corpo] art. 23-A n.º 1 (vigor 2025-02-21). Survey of burnt areas within 15 days of the
publication of Lei 13/2025; n.º 3: producers may do it through applications under art. 9. -/
def art23aSurveyOk (done : Date) : Bool := decide (done ≤ lei13_2025.addDays 15)

/-- Source: DL 59-A/2024 [corpo] art. 26 (vigor 2025-02-11). Applications to any support until 31 March 2025. -/
def art26ApplicationOk (submitted : Date) : Bool := decide (submitted ≤ ⟨2025, 3, 31⟩)

/-! ## Arts. 31-33 -/

/-- Source: DL 59-A/2024 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Direct award and prior consultation: at least
three distinct entities invited. -/
def art31InviteesOk (invited : Nat) : Bool := 3 ≤ invited

/-- Source: DL 59-A/2024 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Public-works direct awards: at most 5 per contractor
for each contracting entity, at most 20 dwellings per award. -/
def art31WorksAwardsOk (awardsToContractor : Nat) (dwellingsPerAward : List Nat) : Bool :=
  awardsToContractor ≤ 5 && dwellingsPerAward.length = awardsToContractor && dwellingsPerAward.all (· ≤ 20)

theorem art31_max_dwellings (n : Nat) (ds : List Nat) (h : art31WorksAwardsOk n ds = true) :
    ds.sum ≤ 100 := by
  unfold art31WorksAwardsOk at h
  simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨⟨h5, hl⟩, hall⟩ := h
  have key : ∀ l : List Nat, (∀ x ∈ l, x ≤ 20) → l.sum ≤ 20 * l.length := by
    intro l hl
    induction l with
    | nil => simp
    | cons a t ih =>
      simp only [List.sum_cons, List.length_cons]
      have ha := hl a (List.mem_cons_self ..)
      have ht := ih (fun x hx => hl x (List.mem_cons_of_mem _ hx))
      omega
  have := key ds (fun x hx => by simpa using hall x hx)
  omega

/-- Source: DL 59-A/2024 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Tacit approval (a), c), e)) 10 days after
submission when no decision (for c), no refusal) was given. Also used for art. 32 n.º 1 (10-day opinion). -/
def tacitAfter10 (submitted today : Date) (decided : Bool) : Bool :=
  !decided && decide (submitted.addDays 10 ≤ today)

/-- Source: DL 59-A/2024 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Amounts under the exceptional regime: at most
40 000 000 € per governmental area. -/
def art32CapOk (amount : Cents) : Bool := decide (amount ≤ 4000000000)

/-- Source: DL 59-A/2024 [corpo] art. 33 b) (vigor 1900-01-01). Opinions needed for the decision to contract are
tacitly given 10 days after receipt by the competent entity when it does not oppose. -/
def art33OpinionTacit (received today : Date) (opposed : Bool) : Bool := tacitAfter10 received today opposed

/-! ## Art. 37 -/

/-- Source: DL 59-A/2024 [corpo] art. 37 (vigor 2025-02-21). Regulation by portaria or despacho within 5 days of the
publication of the decree-law. -/
def art37RegulationOk (issued : Date) : Bool := decide (issued ≤ publication.addDays 5)

theorem art37_deadline : publication.addDays 5 = ⟨2024, 10, 2⟩ := by decide +kernel

end Law.Acts.DL_59_A_2024.P007
