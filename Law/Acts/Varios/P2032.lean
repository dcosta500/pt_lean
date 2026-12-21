import Law.Common

/-!
# Miscellaneous acts, batch Varios_2032

Articles from Portaria 215/2023 (Navy TS-class recruitment), Portaria 104/2024 (remuneration of proximity
dispensing of hospital medicines), Portaria 12-A/2026 (platform for the social mobility subsidy, SSM),
Regulamento 717/2026 (AMT taxi tariff regulation), RAR 89/2020 (asset-sharing agreement), DLR 23/1996/M
(Madeira assembly and European integration), DLR 21/2008/A (Azores wine DO/IG) and DLR 17/2009/M.

## Articles formalized
* Portaria 215/2023 [anexo] art. 14: hearing on the provisional final ranking, 10 working days.
* Portaria 104/2024 [corpo] art. 2 (11,96 € per dispensing episode, independent of quantity; nothing on loss or
  deterioration; same amount for return logistics when dispensing fails for a hospital / patient cause), art. 3
  (57,07 / 25,37 / 17,56 % split), art. 6 (entry into force 60 days after publication, 2024-03-14).
* Portaria 12-A/2026 [corpo] art. 2 n.º 4 c) (anonymise / delete 24 months after the process closes), art. 6 b)
  (fiscal residence for more than six months), art. 10 (eligibility valid ≤ 6 months after last authentication),
  art. 15 (keep documents two years), art. 18 (reversal on ineligibility / no-show, 10 working-day hearing, DUC,
  suspension of new payments), art. 20 (exclusive in-person support by the former provider until 2027-06-30).
* Regulamento 717/2026 [decreto] art. 6 (price = bandeirada + Prç/km × distance + Ptempo × duration × Fajuste +
  tolls; day/night periods), art. 7 (0,80 € booking supplement), art. 10 and art. 11 (AMT opinion in 10 working
  days, silence does not block; passenger option at hubs; mandatory platform information), art. 15 (deadline for
  additional information ≥ 15 days save urgency; quarterly indicators), art. 16 (2026 cap 9 %, 0,58 €/km and
  0,28 €/min; conditions for later updates; reporting periodicity and the 10th-working-day deadline), art. 20
  (entry into force 70 days after publication; taximeters adapted within 70 more days).
* RAR 89/2020 [decreto] art. 5 (request within one year of knowledge), art. 6 (40 000 € floor, equal shares in the
  common case, interest / external expenses, victims' precedence and its two exceptions), art. 14 (cessation 180
  days after receipt of the denunciation).
* DLR 23/1996/M [corpo] art. 3: plenary debate within 90 days of the delivery of the annual report.
* DLR 21/2008/A [corpo] art. 2 (IG: at least 85 % of grapes from the Region, vinification in the Region; DO: grapes
  and vinification in the delimited area), art. 15 (10 / 10 / 20 / 60 % split of the coima proceeds).
* DLR 17/2009/M [decreto] art. 5: entry into force seven days after publication (2009-06-30).

## Modelling choices and readings
* Money in cents; rates in milli-percent (`Law.Rate`); Fajuste in hundredths (1,25 = `125`); distances in metres,
  durations in seconds. The taxi price is returned exactly in units of 1/6000 cent (no rounding: the regulation
  bills in fractions, Anexo II, which is not encoded beyond the per-km check below).
* Working days = Monday–Friday minus a holiday predicate (input). Months are added with the day clamped to the
  end of the month. "90 dias" (DLR 23/1996/M), "180 dias" (RAR 89/2020) and "60 / 70 / sete dias" counted as
  calendar days.
* Regulamento 717/2026 art. 6 n.º 9: "entre as 7:00 e as 22:00" and "entre as 22:00 e as 7:00" both contain the
  instants 7:00 and 22:00; read as day = [7:00, 22:00). The Fajuste values (1,00 / 1,25 / 1,50 / 1,75), the
  bandeirada (2,00 € / 4,00 €) and the per-km prices (0,73 € / 1,46 €) are taken from Anexo I (outside the batch,
  cited). The time component is a list of segments, each with its own tariff class (the regulation computes in real
  time, n.º 5).
* Portaria 104/2024 art. 2 n.ºs 4 and 5: when a loss occurs *and* the dispensing then fails for a hospital or
  patient cause, n.º 4 (no payment) and n.º 5 (payment) both read on the facts; both readings encoded
  (`p104_loss_and_cause_readings_differ`). Note, not a finding.
* Portaria 12-A/2026 art. 18 n.º 5: "no prazo de 30 dias úteis a contar da notificação referida no n.º 3" is read as
  the time to regularise, counted from the hearing notification. Art. 18 sets no deadline for the decision of n.º 4,
  so a late decision can leave little or no time (`ssm_duc_deadline_from_notification`). Ambiguous wording; note.
* Portaria 12-A/2026 art. 15: the two years run from submission (start not stated; input).
* RAR 89/2020 art. 6: the proportion is a discretionary input (n.º 1 a)); n.º 3 is encoded as a default of 50 %
  when the decision was obtained mainly through the other Party's efforts and no n.º 4 extraordinary effort is
  invoked. The 40 000 € floor is tested on the value of the assets, before n.º 5 additions and deductions.

## Findings
* Regulamento 717/2026 [decreto] art. 16 n.º 1 vs art. 6 n.ºs 4–5 and Anexos I–II (depends on the
  reading): art. 16 caps the first year (2026) at «um preço final de 0,58 EUR/km e 0,28 EUR/min»,
  while Anexo I has 0,73 €/km and 0,34 €/min, and the Anexo II fractions (0,10 € per 136,79 m) give
  more than 0,73 €/km (`anexo_tariff_exceeds_2026_cap`).
  - If the Anexos apply from the entry into force, they exceed the cap of art. 16 in 2026. Art. 6
    n.º 5 («nos termos dos Anexos I e II») and art. 20 n.º 2, by which taximeters are adapted to the
    «novo tarifário» still within 2026 (`taximeter_adaptation_in_2026`), can be read this way.
  - If the Anexos are only the «tarifa de referência» of art. 6 n.º 2, and art. 16, as the
    transitional rule, sets the prices of 2026, the defect disappears. Art. 20 n.º 2 does not say
    which tariff is the new one, and the regulation gives no table for 2026.
  - The theorems only compare the values; no definition says which tariff applies in 2026.

## Notes (not findings)
* Portaria 104/2024 art. 3 n.º 4: the three percentages add up to 100 % exactly (`p104_shares_sum`), and the shares
  of 11,96 € rounded to the cent (6,83 + 3,03 + 2,10) still total 11,96 € (`p104_rounded_shares_total`).
* Anexo I lists 0,34 €/min with Fajuste 1,50 shown as 0,50 €/min (0,34 × 1,5 = 0,51); the Anexo II fractions
  (0,10 € per 17,84 s / 11,89 s) imply a base of about 0,336 €/min, which explains the table. Rounding only.
* Regulamento 717/2026 art. 20 carries vigor 2026-06-20 in the DB while its text puts entry into force 70 days after
  publication (2026-06-09 → 2026-08-18, `r717_entry_into_force`). DB artefact.
* DLR 21/2008/A art. 15: the four percentages add up to 100 % (`dlr21_coima_split_sum`).
* Regulamento 717/2026 art. 16 is limited by its own text to the first year (2026) for n.ºs 1 and 5.

## Left out
DL 101/2023, DL 45/2017, DL 78/2014 art. 40 (only pointed to by art. 16 n.º 6), CT art. 234 (holidays: input), CPA,
DL 138/2023, the Estatutos da AMT, Anexo III indicators, Regulamento 717/2026 arts. 8–9, 12–14.
-/

namespace Law.Acts.Varios.P2032

open Law

/-! ### Shared helpers -/

/-- Monday–Friday and not a holiday (`weekday` 0 = Monday). -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- The `n`-th working day after `t` (searching at most `fuel` calendar days). -/
def addBusinessDays (hol : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | fuel + 1, t, n =>
    if n = 0 then t else
    let u := t.addDays 1
    if isBusinessDay hol u then addBusinessDays hol fuel u (n - 1) else addBusinessDays hol fuel u n

/-- Working-day deadline with a generous search bound. -/
def wd (hol : Date → Bool) (t : Date) (n : Nat) : Date := addBusinessDays hol (7 * n + 60) t n

/-- Add `k` months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def noHol : Date → Bool := fun _ => false

/-! ## Portaria 215/2023 — hearing on the final ranking -/

/-- Source: Portaria 215/2023 [anexo] art. 14 (vigor 1900-01-01). After the provisional final ranking, candidates
are notified for the hearing (CPA) and may reply in writing within 10 working days of notification. -/
def p215RankingHearingDeadline (hol : Date → Bool) (notified : Date) : Date := wd hol notified 10

example : p215RankingHearingDeadline noHol ⟨2025, 3, 3⟩ = ⟨2025, 3, 17⟩ := by decide +kernel

/-! ## Portaria 104/2024 — proximity dispensing of hospital medicines -/

/-- Source: Portaria 104/2024 [corpo] art. 2 n.º 2 (vigor 2026-01-21). Fixed remuneration per dispensing episode:
11,96 €, VAT-exempt, covering storage, transport and dispensing. -/
def p104Fee : Cents := 1196

/-- Facts about one dispensing episode (a prescription, whatever the quantity: art. 2 n.º 3). -/
structure Episode where
  validEPrescription : Bool   -- n.º 1: valid electronic prescription, recorded in the system
  dispensed : Bool
  lossOrDeterioration : Bool  -- n.º 4: during central storage, transport or storage at the pharmacy
  hospitalOrPatientCause : Bool -- n.º 5: cause imputable to the hospital, or supervening fact about the patient
  units : Nat                 -- quantity dispensed (irrelevant, n.ºs 2 and 3)

/-- Source: Portaria 104/2024 [corpo] art. 2 n.ºs 1 a 5 (vigor 2026-01-21). Remuneration for one episode, reading
n.º 4 first: loss or deterioration → nothing; dispensed → 11,96 €; not dispensed for a hospital/patient cause →
the same amount for return logistics; otherwise nothing. -/
def p104Pay (e : Episode) : Cents :=
  if !e.validEPrescription then 0
  else if e.lossOrDeterioration then 0
  else if e.dispensed then p104Fee
  else if e.hospitalOrPatientCause then p104Fee
  else 0

/-- Source: Portaria 104/2024 [corpo] art. 2 n.ºs 4 e 5 (vigor 2026-01-21). Alternative reading giving n.º 5
priority when dispensing fails for a hospital/patient cause even after a loss. -/
def p104PayCauseFirst (e : Episode) : Cents :=
  if !e.validEPrescription then 0
  else if !e.dispensed && e.hospitalOrPatientCause then p104Fee
  else if e.lossOrDeterioration then 0
  else if e.dispensed then p104Fee
  else 0

/-- The fee does not depend on the quantity dispensed (n.ºs 2 and 3). -/
theorem p104_units_irrelevant (e : Episode) (n : Nat) : p104Pay { e with units := n } = p104Pay e := rfl

/-- The fee is either 0 or 11,96 €. -/
theorem p104_pay_values (e : Episode) : p104Pay e = 0 ∨ p104Pay e = 1196 := by
  unfold p104Pay p104Fee; split <;> (try split) <;> (try split) <;> (try split) <;> simp

theorem p104_loss_and_cause_readings_differ :
    let e : Episode := ⟨true, false, true, true, 3⟩
    p104Pay e = 0 ∧ p104PayCauseFirst e = 1196 := by decide

/-- Source: Portaria 104/2024 [corpo] art. 3 n.º 4 (vigor 2026-01-21). Shares of the n.º 2 amount (milli-percent):
pharmacy chosen by the patient 57,07 %, wholesaler 25,37 %, central warehouse 17,56 %. -/
def p104Shares : Rate × Rate × Rate := (57070, 25370, 17560)

/-- Source: Portaria 104/2024 [corpo] art. 3 n.ºs 1 e 3 (vigor 2026-01-21). Payment of n.ºs 2 and 5 is made to the
pharmacy, which pays the wholesaler, which pays the warehouse; result = exact amounts (10⁻⁵ cent) received net by
(pharmacy, wholesaler, warehouse). -/
def p104Split (amount : Cents) : Int × Int × Int :=
  (scaled amount p104Shares.1, scaled amount p104Shares.2.1, scaled amount p104Shares.2.2)

theorem p104_shares_sum : p104Shares.1 + p104Shares.2.1 + p104Shares.2.2 = 100000 := by decide

/-- The split is exhaustive for any amount. -/
theorem p104_split_exhaustive (a : Cents) :
    (p104Split a).1 + (p104Split a).2.1 + (p104Split a).2.2 = a * 100000 := by
  simp only [p104Split, scaled, p104Shares]; omega

/-- Each share of 11,96 € rounded half up to the cent: 6,83 + 3,03 + 2,10 = 11,96 €. -/
theorem p104_rounded_shares_total :
    (2 * (p104Split 1196).1 + 100000) / 200000 + (2 * (p104Split 1196).2.1 + 100000) / 200000
      + (2 * (p104Split 1196).2.2 + 100000) / 200000 = 1196 := by decide

/-- Source: Portaria 104/2024 [corpo] art. 6 (vigor 1900-01-01). Entry into force 60 days after publication
(DR n.º 53/2024 of 2024-03-14). -/
def p104EntryIntoForce : Date := (⟨2024, 3, 14⟩ : Date).addDays 60

theorem p104_entry_into_force : p104EntryIntoForce = ⟨2024, 5, 13⟩ := by decide

/-! ## Portaria 12-A/2026 — SSM payment platform -/

/-- Source: Portaria 12-A/2026 [corpo] art. 2 n.º 4 c) (vigor 1900-01-01). Personal data are anonymised or deleted
24 months after the process closes, unless a legal provision says otherwise (then that date, input). -/
def ssmDataDeletion (closed : Date) (otherLegalRule : Option Date) : Date :=
  match otherLegalRule with
  | some d => d
  | none => addMonths closed 24

/-- Source: Portaria 12-A/2026 [corpo] art. 6 b) (vigor 1900-01-01). AT validates, with the beneficiary's consent,
fiscal residence for more than six months before the application date. -/
def ssmResidenceOk (consent : Bool) (residenceSince application : Date) : Bool :=
  consent && decide (addMonths residenceSince 6 < application)

/-- Source: Portaria 12-A/2026 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Eligibility status valid for at most six
months after the last successful authentication. -/
def ssmEligibilityValid (lastAuth t : Date) : Bool :=
  decide (lastAuth ≤ t) && decide (t ≤ addMonths lastAuth 6)

/-- Source: Portaria 12-A/2026 [corpo] art. 15 (vigor 1900-01-01). Beneficiaries keep the submitted documents for
two years (physical or digital); `true` while the duty lasts. -/
def ssmMustKeepDocs (submitted t : Date) : Bool := decide (t ≤ addMonths submitted 24)

/-- Source: Portaria 12-A/2026 [corpo] art. 18 n.º 1 (vigor 1900-01-01). The advance is reversed when on the travel
date the passenger is not eligible or did not show up for the subsidised trip. -/
def ssmReversal (eligibleOnTravel showedUp : Bool) : Bool := !eligibleOnTravel || !showedUp

/-- Source: Portaria 12-A/2026 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Prior hearing: 10 working days from the
notification of the reversal. -/
def ssmHearingDeadline (hol : Date → Bool) (notified : Date) : Date := wd hol notified 10

/-- Source: Portaria 12-A/2026 [corpo] art. 18 n.ºs 4 e 5 (vigor 1900-01-01). Without a valid justification (none
submitted, or rejected by the Entidade Gestora), a DUC is issued for regularisation within 30 working days counted
from the n.º 3 notification; `none` when the reversal is cancelled. -/
def ssmDucDeadline (hol : Date → Bool) (notified : Date) (justificationAccepted : Bool) : Option Date :=
  if justificationAccepted then none else some (wd hol notified 30)

/-- Source: Portaria 12-A/2026 [corpo] art. 18 n.º 6 (vigor 1900-01-01). New SSM payments are suspended while the
beneficiary has amounts to regularise. -/
def ssmPaymentAllowed (outstanding : Cents) : Bool := decide (outstanding ≤ 0)

/-- The regularisation deadline runs from the hearing notification, so 20 working days after the end of the
hearing period, whatever the date of the decision. -/
theorem ssm_duc_deadline_from_notification :
    ssmHearingDeadline noHol ⟨2026, 3, 2⟩ = ⟨2026, 3, 16⟩ ∧
    ssmDucDeadline noHol ⟨2026, 3, 2⟩ false = some ⟨2026, 4, 13⟩ := by decide +kernel

/-- Source: Portaria 12-A/2026 [corpo] art. 20 n.º 1 (vigor 2026-06-30). Until 2027-06-30 in-person support is
assured exclusively by the provider responsible on 2025-12-31. -/
def ssmFormerProviderExclusive (t : Date) : Bool := decide (t ≤ ⟨2027, 6, 30⟩)

/-- Source: Portaria 12-A/2026 [corpo] art. 20 n.º 2 (vigor 2026-06-30). Conditions for eSPap to take over the
in-person support must be created by 2027-06-30. -/
def ssmEspapTakeoverBy : Date := ⟨2027, 6, 30⟩

theorem ssm_residence_strict :
    ssmResidenceOk true ⟨2025, 1, 10⟩ ⟨2025, 7, 10⟩ = false ∧
    ssmResidenceOk true ⟨2025, 1, 10⟩ ⟨2025, 7, 11⟩ = true := by decide

/-! ## Regulamento 717/2026 — taxi tariffs -/

/-- Source: Regulamento 717/2026 [decreto] art. 6 n.º 9 a) e b) (vigor 1900-01-01). Day period 7:00–22:00, night
22:00–7:00 (read as [7:00, 22:00) for the day); `minute` = minute of the day (0–1439). -/
def isDayPeriod (minute : Nat) : Bool := 420 ≤ minute && minute < 1320

/-- Source: Regulamento 717/2026 [decreto] art. 6 n.º 9 c) (vigor 1900-01-01). Working day vs weekend / holiday
(holidays of CT art. 234 n.º 1: input). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := isBusinessDay hol t

/-- Source: Regulamento 717/2026 [anexo] art. Anexo I (vigor 1900-01-01). Fajuste in hundredths: working day/day
1,00, working day/night 1,25, weekend-holiday/day 1,50, weekend-holiday/night 1,75. -/
def fajuste (workingDay day : Bool) : Nat :=
  match workingDay, day with
  | true, true => 100
  | true, false => 125
  | false, true => 150
  | false, false => 175

inductive Vehicle | upTo4 | moreThan4
  deriving DecidableEq, Repr

/-- Source: Regulamento 717/2026 [anexo] art. Anexo I (vigor 1900-01-01). Bandeirada: 2,00 € (up to 4 passengers),
4,00 € (more than 4). -/
def bandeirada : Vehicle → Cents
  | .upTo4 => 200
  | .moreThan4 => 400

/-- Source: Regulamento 717/2026 [anexo] art. Anexo I (vigor 1900-01-01). Price per km: 0,73 € / 1,46 €. -/
def pricePerKm : Vehicle → Cents
  | .upTo4 => 73
  | .moreThan4 => 146

/-- Source: Regulamento 717/2026 [anexo] art. Anexo I (vigor 1900-01-01). Standard price per minute (working day,
day period): 0,34 € for both vehicle types. -/
def pricePerMin : Cents := 34

/-- A time segment of the trip: seconds elapsed and the Fajuste of its period. -/
structure Segment where
  seconds : Nat
  faj : Nat

/-- Source: Regulamento 717/2026 [decreto] art. 6 n.ºs 3 a 8 (vigor 1900-01-01). Taximeter amount, exact, in units
of 1/6000 cent: bandeirada + Prç/km × distance + Σ Ptempo × duration × Fajuste. The per-km price is single
(n.º 6); Fajuste only multiplies the time component (n.º 8). -/
def taxiMeter (band pkm pmin : Cents) (metres : Nat) (segs : List Segment) : Int :=
  band * 6000 + pkm * metres * 6 + (segs.map (fun s => pmin * s.seconds * s.faj)).foldl (· + ·) 0

/-- Source: Regulamento 717/2026 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Booking supplement (phone call or
advance booking through a central or app): 0,80 €. -/
def bookingSupplement (booked : Bool) : Cents := if booked then 80 else 0

/-- Source: Regulamento 717/2026 [decreto] art. 6 n.º 10 e art. 7 n.º 1 (vigor 1900-01-01). Total to pay, in
1/6000 cent: taximeter + booking supplement + tolls (borne by the client, added to the taximeter). -/
def taxiTotal (v : Vehicle) (metres : Nat) (segs : List Segment) (booked : Bool) (tolls : Cents) : Int :=
  taxiMeter (bandeirada v) (pricePerKm v) pricePerMin metres segs + (bookingSupplement booked + tolls) * 6000

/-- 10 km and 20 minutes on a working day by day: 2,00 + 7,30 + 6,80 = 16,10 €. -/
example : taxiTotal .upTo4 10000 [⟨1200, 100⟩] false 0 = 1610 * 6000 := by decide

/-- Every Fajuste is at least 1,00: a night or weekend trip is never cheaper than the same trip by day. -/
theorem fajuste_ge_standard (w d : Bool) : 100 ≤ fajuste w d := by
  cases w <;> cases d <;> decide

/-- Longer distance never lowers the taximeter amount. -/
theorem taxiMeter_mono_distance (band pkm pmin : Cents) (hp : 0 ≤ pkm) (m₁ m₂ : Nat) (h : m₁ ≤ m₂)
    (segs : List Segment) : taxiMeter band pkm pmin m₁ segs ≤ taxiMeter band pkm pmin m₂ segs := by
  unfold taxiMeter
  have h1 : pkm * (m₁ : Int) ≤ pkm * (m₂ : Int) := Int.mul_le_mul_of_nonneg_left (by omega) hp
  have h2 : pkm * (m₁ : Int) * 6 ≤ pkm * (m₂ : Int) * 6 := Int.mul_le_mul_of_nonneg_right h1 (by decide)
  exact Int.add_le_add_right (Int.add_le_add_left h2 _) _

/-- Source: Regulamento 717/2026 [decreto] art. 10 n.ºs 7 e 8 (vigor 1900-01-01). The tariff regulation of a
transport authority goes to AMT for an opinion within 10 working days; with no opinion by then the procedure may
proceed. -/
def amtOpinionDeadline (hol : Date → Bool) (sent : Date) : Date := wd hol sent 10

/-- Source: Regulamento 717/2026 [decreto] art. 10 n.º 8 e art. 11 n.º 4 (vigor 1900-01-01). May the final decision
be taken at `t`? Yes once the opinion is issued, or once the 10 working days have passed. -/
def mayProceed (hol : Date → Bool) (sent t : Date) (opinionIssued : Bool) : Bool :=
  opinionIssued || decide (amtOpinionDeadline hol sent < t)

/-- Source: Regulamento 717/2026 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Digital tariffs: the promoter's draft
goes to AMT for an opinion within 10 working days (same rule as art. 10 n.º 7). -/
def digitalTariffOpinionDeadline (hol : Date → Bool) (sent : Date) : Date := amtOpinionDeadline hol sent

/-- Source: Regulamento 717/2026 [decreto] art. 10 n.º 3 b) e n.º 6 (vigor 1900-01-01). At major hubs with fixed
tariffs, the passenger may opt for the taximeter (posted at the pick-up point, told to the driver before departure);
with a specific tariff the taximeter is locked at "a pagar". Returns whether the taximeter applies. -/
def hubTaximeterApplies (fixedTariffExists passengerOpted toldBeforeStart : Bool) : Bool :=
  !fixedTariffExists || (passengerOpted && toldBeforeStart)

/-- Source: Regulamento 717/2026 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Tariff reductions by transport
authorities need a ground (e.g. lower operating costs) and the result of the public consultation. -/
def reductionAllowed (grounded consulted : Bool) : Bool := grounded && consulted

/-- Mandatory information of art. 11 n.º 5 a) to i), before and during each trip. -/
structure PlatformInfo where
  terms : Bool
  price : Bool
  liveMap : Bool
  ratingButton : Bool
  driverId : Bool
  vehicleId : Bool
  eInvoiceTerms : Bool
  complaintsButton : Bool
  adrInfo : Bool

/-- Source: Regulamento 717/2026 [decreto] art. 11 n.º 5 (vigor 1900-01-01). A platform complies only if it shows
all nine items a) to i). -/
def platformCompliant (p : PlatformInfo) : Bool :=
  p.terms && p.price && p.liveMap && p.ratingButton && p.driverId && p.vehicleId && p.eInvoiceTerms &&
  p.complaintsButton && p.adrInfo

/-- Source: Regulamento 717/2026 [decreto] art. 15 n.º 2 (vigor 1900-01-01). A deadline set for additional
information must be at least 15 days, save atendible urgency (judgment input). -/
def infoRequestDeadlineValid (days : Nat) (urgent : Bool) : Bool := urgent || 15 ≤ days

/-- Source: Regulamento 717/2026 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Anexo III indicators are sent to AMT
every quarter (months between reports). -/
def indicatorPeriodMonths : Nat := 3

/-- Source: Regulamento 717/2026 [decreto] art. 16 n.º 1 (vigor 1900-01-01). First year (2026): maximum increase 9 %
over the tariff in force (milli-percent). -/
def maxIncrease2026 : Rate := 9000

/-- Source: Regulamento 717/2026 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Resulting final price for 2026:
0,58 €/km and 0,28 €/min. -/
def cap2026PerKm : Cents := 58
/-- Source: Regulamento 717/2026 [decreto] art. 16 n.º 1 (vigor 1900-01-01). 2026 final price per minute. -/
def cap2026PerMin : Cents := 28

/-- Source: Regulamento 717/2026 [decreto] art. 16 n.º 1 (vigor 1900-01-01). A 2026 price respects the cap if it
does not exceed the old price by more than 9 % (exact comparison). -/
def increaseWithinCap (old new : Cents) : Bool := decide (new * 100000 ≤ old * (100000 + maxIncrease2026))

/-- Source: Regulamento 717/2026 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Annual updates after 2026, by the AMT
board, require evidence of cost evolution and full, timely reporting. -/
def updateAfter2026Allowed (year : Nat) (costEvolution fullReporting : Bool) : Bool :=
  2026 < year && costEvolution && fullReporting

/-- Source: Regulamento 717/2026 [decreto] art. 16 n.ºs 4 e 5 (vigor 1900-01-01). Reporting period in months:
semestral as a rule (AMT may require more often), at least quarterly in the first year. -/
def reportingPeriodMonths (firstYear : Bool) (amtRequires : Option Nat) : Nat :=
  let base := if firstYear then 3 else 6
  match amtRequires with
  | some k => min k base
  | none => base

/-- Day before the first of a month. -/
def lastDayBefore (y m : Nat) : Date := Date.ofDays ((⟨y, m, 1⟩ : Date).toDays - 1)

/-- Source: Regulamento 717/2026 [decreto] art. 16 n.º 5 (vigor 1900-01-01). First year: data for quarter `q`
(1–4) of year `y` are sent by the 10th working day of the first month after the quarter. -/
def quarterReportDeadline (hol : Date → Bool) (y q : Nat) : Date :=
  let (y', m') := if q ≥ 4 then (y + 1, 1) else (y, 3 * q + 1)
  wd hol (lastDayBefore y' m') 10

example : quarterReportDeadline noHol 2026 3 = ⟨2026, 10, 14⟩ := by decide +kernel

/-- Source: Regulamento 717/2026 [decreto] art. 20 n.º 1 (vigor 2026-06-20). Entry into force 70 days after
publication (DR n.º 110/2026, Série II, of 2026-06-09). -/
def r717EntryIntoForce : Date := (⟨2026, 6, 9⟩ : Date).addDays 70

/-- Source: Regulamento 717/2026 [decreto] art. 20 n.º 2 (vigor 2026-06-20). Taximeters adapted to the new tariff
at most 70 days after entry into force. -/
def taximeterAdaptationBy : Date := r717EntryIntoForce.addDays 70

theorem r717_entry_into_force : r717EntryIntoForce = ⟨2026, 8, 18⟩ := by decide

/-- The adaptation deadline falls in the first year of application (2026). It is part of the finding
only if the «novo tarifário» is the one of the Anexos. -/
theorem taximeter_adaptation_in_2026 : taximeterAdaptationBy = ⟨2026, 10, 27⟩ ∧ taximeterAdaptationBy.y = 2026 := by
  decide +kernel

/-- Finding (depends on the reading): the Anexo I prices (0,73 €/km, 0,34 €/min) and the Anexo II
fraction (0,10 € per 136,79 m, here 13679 cm) exceed the 2026 final prices of art. 16 n.º 1
(0,58 €/km, 0,28 €/min). It is a defect if the Anexos apply already in 2026, and not if art. 16
displaces them in that year. -/
theorem anexo_tariff_exceeds_2026_cap :
    cap2026PerKm < pricePerKm .upTo4 ∧ cap2026PerMin < pricePerMin ∧
    -- 0,10 € every 136,79 m is more than 0,73 € per km: 10 × 100000 cm > 73 × 13679 cm
    73 * 13679 < 10 * 100000 ∧ 58 * 13679 < 10 * 100000 := by decide

/-- On a 10 km / 20 min working-day trip the Anexo tariff charges 2,70 € more than the 2026 prices. -/
theorem anexo_vs_cap_trip :
    taxiMeter 200 73 34 10000 [⟨1200, 100⟩] - taxiMeter 200 cap2026PerKm cap2026PerMin 10000 [⟨1200, 100⟩]
      = 270 * 6000 := by decide

/-! ## RAR 89/2020 — sharing of forfeited assets -/

/-- Add `k` years (29 February clamped). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Source: RAR 89/2020 [decreto] art. 5 n.º 2 (vigor 1900-01-01). A sharing request, in writing, at most one year
after the requesting Party learned of the forfeiture, unless the Parties agree otherwise. -/
def sharingRequestTimely (inWriting agreedOtherwise : Bool) (learned filed : Date) : Bool :=
  inWriting && (agreedOtherwise || decide (filed ≤ addYears learned 1))

/-- A forfeiture case under the agreement. -/
structure ForfeitCase where
  value : Cents              -- value of the forfeited assets
  floorWaived : Bool         -- n.º 2: Parties agree otherwise
  interest : Cents           -- n.º 5: interest / increases since seizure (optional addition)
  externalExpenses : Cents   -- n.º 5: deductible
  internalExpenses : Cents   -- n.º 5: deductible only if the Parties agree
  internalAgreed : Bool
  victims : Bool             -- n.º 6
  deMinimis : Bool           -- n.º 6 a)
  victimLosses : Cents       -- n.º 6 b)

/-- Source: RAR 89/2020 [decreto] art. 6 n.º 2 (vigor 1900-01-01). No sharing below 40 000 € (or the USD
equivalent), unless the Parties agree otherwise. -/
def sharingFloor : Cents := 4000000

/-- Source: RAR 89/2020 [decreto] art. 6 n.ºs 2, 5 e 6 (vigor 1900-01-01). Amount available for sharing: zero below
the floor; with identifiable victims, only the excess over their losses unless de minimis; the sharing Party may add
interest and deduct external expenses (internal costs only by agreement). -/
def shareablePool (c : ForfeitCase) (addInterest : Bool) : Cents :=
  if c.value < sharingFloor && !c.floorWaived then 0 else
  let base := if c.victims && !c.deMinimis then max 0 (c.value - c.victimLosses) else c.value
  let deduct := c.externalExpenses + (if c.internalAgreed then c.internalExpenses else 0)
  max 0 (base + (if addInterest then c.interest else 0) - deduct)

/-- Source: RAR 89/2020 [decreto] art. 6 n.ºs 1 a), 3 e 4 (vigor 1900-01-01). Proportion shared (milli-percent):
discretionary (input), defaulting to equal parts when the decision was obtained mainly through the other Party's
efforts and no extraordinary effort of the holding Party is weighed. -/
def shareRate (mainlyOtherEfforts extraordinary : Bool) (discretionary : Rate) : Rate :=
  if mainlyOtherEfforts && !extraordinary then 50000 else discretionary

/-- Source: RAR 89/2020 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). Amount transferred (exact, 10⁻⁵ cent). -/
def transferred (c : ForfeitCase) (addInterest : Bool) (r : Rate) : Int := scaled (shareablePool c addInterest) r

/-- Cliff at 40 000 €: one cent less and nothing is shared. -/
theorem sharing_floor_cliff :
    let c : ForfeitCase := ⟨4000000, false, 0, 0, 0, false, false, false, 0⟩
    shareablePool c false = 4000000 ∧ shareablePool { c with value := 3999999 } false = 0 := by decide

/-- With victims (not de minimis) the pool (interest not added) never exceeds the excess of value over
losses. -/
theorem victims_take_precedence (c : ForfeitCase) (h : c.victims = true) (hd : c.deMinimis = false)
    (he : 0 ≤ c.externalExpenses) (hi : 0 ≤ c.internalExpenses) :
    shareablePool c false ≤ max 0 (c.value - c.victimLosses) := by
  unfold shareablePool
  simp only [h, hd, Bool.not_false, Bool.and_true, if_true, Bool.false_eq_true, if_false]
  simp only [sharingFloor, Cents] at *
  split
  · omega
  · split <;> omega

/-- Source: RAR 89/2020 [decreto] art. 14 n.ºs 1 a 3 (vigor 1900-01-01). Unlimited duration; after a written
denunciation through diplomatic channels, the agreement ceases 180 days after its receipt. -/
def agreementInForce (denunciationReceived : Option Date) (t : Date) : Bool :=
  match denunciationReceived with
  | none => true
  | some r => decide (t < r.addDays 180)

/-! ## DLR 23/1996/M — European affairs in the Madeira assembly -/

/-- Source: DLR 23/1996/M [corpo] art. 3 n.º 1 (vigor 2017-06-07). Plenary debate, with the Regional Government,
within 90 days of the delivery of the annual report of art. 2 n.º 2. -/
def euDebateDeadline (reportDelivered : Date) : Date := reportDelivered.addDays 90

/-! ## DLR 21/2008/A — Azores wines -/

/-- Source: DLR 21/2008/A [corpo] art. 2 b) (vigor 1900-01-01). IG «Açores»: at least 85 % of the grapes (by
weight) from the Region and vinification in the Region. -/
def igEligible (grapesRegion grapesTotal : Nat) (vinifiedInRegion : Bool) : Bool :=
  0 < grapesTotal && 100 * grapesRegion ≥ 85 * grapesTotal && vinifiedInRegion

/-- Source: DLR 21/2008/A [corpo] art. 2 a) (vigor 1900-01-01). DO: grapes from the island or place, quality due
essentially or exclusively to the geographical environment (judgment input), vinification and elaboration inside the
delimited area. -/
def doEligible (grapesArea grapesTotal : Nat) (qualityFromOrigin vinifiedInArea : Bool) : Bool :=
  0 < grapesTotal && grapesArea = grapesTotal && qualityFromOrigin && vinifiedInArea

theorem do_implies_ig_share (a t : Nat) (q v : Bool) (h : doEligible a t q v = true) :
    100 * a ≥ 85 * t := by
  simp [doEligible] at h
  omega

/-- Source: DLR 21/2008/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). Coima proceeds (exact, 10⁻⁵ cent): 10 % to the
entity that drew up the report, 10 % to the investigating entity, 20 % to the entity applying the coima, 60 % to
CVR Açores. -/
def coimaSplit (amount : Cents) : Int × Int × Int × Int :=
  (scaled amount 10000, scaled amount 10000, scaled amount 20000, scaled amount 60000)

theorem dlr21_coima_split_sum (a : Cents) :
    (coimaSplit a).1 + (coimaSplit a).2.1 + (coimaSplit a).2.2.1 + (coimaSplit a).2.2.2 = a * 100000 := by
  simp only [coimaSplit, scaled]; omega

/-! ## DLR 17/2009/M -/

/-- Source: DLR 17/2009/M [decreto] art. 5 (vigor 1900-01-01). Entry into force seven days after publication
(DR n.º 124/2009 of 2009-06-30). -/
def dlr17EntryIntoForce : Date := (⟨2009, 6, 30⟩ : Date).addDays 7

theorem dlr17_entry_into_force : dlr17EntryIntoForce = ⟨2009, 7, 7⟩ := by decide

end Law.Acts.Varios.P2032
