import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios — batch 1915

## Articles formalized
* DL 59/2021 [corpo] art. 8 (classification of the economic administrative offences, competent authority).
* DL 50-A/2022 [corpo] arts. 3, 5, 7 (overtime pay of doctors in emergency services, cap on medical
  service contracts, end of the regime on 2024-01-10).
* DL 80-A/2022 [corpo] arts. 2, 3, 4, 6, 7, 11 (housing-credit relief: scope, significant aggravation and
  significant effort rate, monitoring deadlines, term extension with option to resume, suspension of the
  early-repayment fee, entry into force and duration).
* DRR 1/2021/M [corpo] arts. 6, 7, 8, 9 (TVDE platform operators in Madeira: access, renewal and
  procedural deadlines, five-year licence, three-vehicle cap and group exclusion, priority order).
* Lei 62/2011 [corpo] arts. 3, 7, 9 (generic-medicine patent arbitration deadlines, generic price at most
  50 % of the reference price, transitional deadlines).
* Lei 56/2019 [corpo] art. 2 (list of decree-laws declared not in force, PCM area).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Where the statute gives a percentage of a
  money value and a single value is needed (DL 50-A/2022 art. 3), the result is rounded down to the cent
  (the statute says nothing about rounding); caps are compared exactly by cross-multiplication.
* Periods "de N dias" are calendar days via `Date.toDays`; "pelo menos N dias antes" means the act is done
  on or before `deadline − N`.
* Lei 62/2011 arts. 3 n.º 1 and 9 n.º 3: the end of the period to sue passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). In arbitration the end
  passes only from a Sunday or holiday, because the judicial holidays are those of the courts of the
  State. The other reading: the application may be filed during the judicial holidays, so they are
  not equated to Sundays.
* DL 50-A/2022 art. 3:
  - `hour` is the ordinal of the overtime hour, counted from 2023-02-01 (n.º 10). Up to the 50th hour the
    article sets no special value, so the DL 62/79 value (`base`) is paid.
  - n.º 2 sets a floor (`base`) and caps per tier; n.ºs 3/5/6 are read as the amount actually due: the tier
    value (covered situations, n.º 3) or 75 % of it (other situations, n.º 5), unless the DL 62/79 value is
    already higher, in which case DL 62/79 + 15 % (n.º 6).
  - n.º 4 ("pressupõe que ... esteja disponível"): without the 96-hour availability the after-150th-hour
    tier does not apply; the article does not say what is paid instead, and we fall back to `base`
    (`semDisponibilidade_desce`, see notes).
  - n.º 9 (interns): max(50 % of the n.º 2 value, DL 62/79 + 10 %). Whether the 75 % of n.º 5 also applies
    to interns outside n.º 3 situations is open; `InternReading` encodes both readings
    (`leituras_internos_diferem`). n.º 6 is not applied to interns (n.º 9 has its own alternative).
* DL 80-A/2022 art. 3: "aumento de 5 pontos percentuais" is read as an increase of at least 5 pp; the
  reference effort rate is the homologous one, or the one at signing for contracts under 12 months old,
  also for the "período homólogo" of al. b). The index trigger of subal. ii) is a `Bool` input (it needs the
  DL 74-A/2017 art. 16 stress projection).
* DL 80-A/2022 art. 11: entry into force the day after publication (DR of 2022-11-25), so 2022-11-26.
* DRR 1/2021/M art. 7 n.º 4: licences last five years; a five-year term ends on the same calendar day five
  years later (29 February clamped to 28). Under n.º 5 the term of operators already licensed by the IMT is
  counted from the IMT issuance date.
* Judgment facts ("comprovadamente", "manifesta necessidade", "inércia ou outra razão imputável") are `Bool`
  inputs.

## Theorems
* `dl50a_salto_n6` (DL 50-A/2022 art. 3 n.º 6 cliff: for hours 51–100 in covered situations no hourly value
  strictly between € 50,00 and € 57,50 is ever paid), `dl50a_nunca_abaixo_base` (the floor of n.º 2 holds
  for every case), `semDisponibilidade_desce`, `leituras_internos_diferem`.
* `servico_majoracao_limitada` (art. 5: the authorised premium never exceeds 35 %).
* `escopo_art7_mais_largo` (DL 80-A/2022 art. 2 n.º 2), `agravamento_com_esforco_abaixo_36`
  (art. 3 n.º 1 b) with subal. ii)), `aviso_quinto_ano_apos_vigencia` (art. 6 n.º 4 vs art. 11 n.º 1).
* `renovacao_art6_igual_art7` (DRR 1/2021/M arts. 6 n.º 3 and 7 n.º 2 state the same 60-day rule).
* `lei62_invocacao_transitoria_max` (Lei 62/2011 art. 9 n.ºs 2–3).

## Findings
None.

## Notes (not findings)
* DL 59/2021 art. 8 n.º 4 sends to the RJCE only the proceeds of the offences "previstas no n.º 1"
  (the light ones); the RJCE applies to the very serious ones anyway (n.º 2 "punível nos termos do RJCE").
* DL 50-A/2022 art. 3 n.º 4 makes the after-150th-hour value depend on availability but does not say what
  is paid without it; under the fallback reading the 151st hour pays less than the 150th.
  n.º 4 writes "150.º hora" (ordinal slip, harmless).
* DL 50-A/2022 (art. 7) ended on 2024-01-10 and DL 80-A/2022 (art. 11) on 2023-12-31, except its art. 7
  (until 2025-12-31); both are spent at the DB snapshot. Art. 7 of DL 80-A/2022 still relies on art. 2 for
  its scope after art. 2 itself ceased (harmless slip). The five annual notices of art. 6 n.º 4 run past
  the decree's end (`aviso_quinto_ano_apos_vigencia`); whether the duty survives depends on the general
  rule on acquired effects, not on this text.
* DL 80-A/2022 art. 3 n.º 1 b) with subal. ii) qualifies as "agravamento significativo" a case where the
  effort rate fell below 36 % (`agravamento_com_esforco_abaixo_36`); it only triggers the protective
  measures of art. 5, so it is noted, not reported.
* Lei 62/2011 art. 9 n.º 1 declares some amendments interpretative: no computable content.

## Left out
Triaged: DRR 1/2021/M art. 11 (`organisational`: creation of a regional fund and a 90-day deadline
for the Government to approve its regulation).
-/

namespace Law.Acts.Varios.P1915
open Law
open Law.Prazos (calendario ccEnd ccEndJuizo ccJuizoOpen ccOpen roll_mono roll_sub)

/-! ## DL 59/2021 art. 8 -/

/-- Severity classes used by DL 59/2021 art. 8. -/
inductive Severity | leve | muitoGrave
  deriving DecidableEq, Repr

/-- Provisions of DL 59/2021 whose violation art. 8 addresses (`art4 n` = art. 4 n.º n, etc.). -/
inductive Provision
  | art3 | art4 (n : Nat) | art5 (n : Nat) | art6 | art7
  deriving DecidableEq, Repr

/-- Source: DL 59/2021 [corpo] art. 8 n.ºs 1-2 (vigor 2023-04-07). Severity of the economic offence for each violated provision (`none` = not classified by art. 8). -/
def severityOf : Provision → Option Severity
  | .art3 => some .leve
  | .art4 n => if n = 1 ∨ n = 3 ∨ n = 5 then some .muitoGrave else none
  | .art5 n => if n = 1 then some .muitoGrave else none
  | .art6 => some .muitoGrave
  | .art7 => some .muitoGrave

/-- Source: DL 59/2021 [corpo] art. 8 n.º 3 (vigor 2023-04-07). Negligence and attempt are punishable (under the RJCE) whenever the provision is classified. -/
def punishable (p : Provision) (_negligent _attempt : Bool) : Bool := (severityOf p).isSome

/-- Source: DL 59/2021 [corpo] art. 8 n.º 4 (vigor 2023-04-07). Proceeds distributed under the RJCE by this paragraph: only those of the light offences of n.º 1. -/
def proceedsSplitByN4 (s : Severity) : Bool := s == .leve

/-- Authorities competent for supervision, instruction and sanctions. -/
inductive Authority | sectorRegulator | asae
  deriving DecidableEq, Repr

/-- Source: DL 59/2021 [corpo] art. 8 n.º 5 (vigor 2023-04-07). The sector regulator where the infringement occurs, or ASAE when there is none. -/
def competentAuthority (sectorHasRegulator : Bool) : Authority :=
  if sectorHasRegulator then .sectorRegulator else .asae

/-! ## DL 50-A/2022 arts. 3, 5, 7 -/

/-- Source: DL 50-A/2022 [corpo] art. 7 (vigor 2023-11-08). Last day of the regime: 2024-01-10. -/
def dl50aEnd : Date := ⟨2024, 1, 10⟩

/-- Source: DL 50-A/2022 [corpo] art. 7 (vigor 2023-11-08). The regime applies on day `d` only up to 2024-01-10. -/
def dl50aInForce (d : Date) : Bool := decide (d ≤ dl50aEnd)

/-- Source: DL 50-A/2022 [corpo] art. 3 n.º 10 (vigor 2023-02-25). Overtime hours are counted from 2023-02-01. -/
def countStart : Date := ⟨2023, 2, 1⟩

/-- Source: DL 50-A/2022 [corpo] art. 3 n.º 10 (vigor 2023-02-25). An overtime hour worked on `d` counts towards the tiers. -/
def hourCounts (d : Date) : Bool := decide (countStart ≤ d)

/-- Source: DL 50-A/2022 [corpo] art. 3 n.º 2 a)-c) (vigor 2023-02-25). Tier value (cents) of the `h`-th overtime hour: none up to the 50th, € 50 for 51-100, € 60 for 101-150, € 70 from 151. -/
def tierValue (h : Nat) : Option Cents :=
  if h ≤ 50 then none
  else if h ≤ 100 then some 5000
  else if h ≤ 150 then some 6000
  else some 7000

/-- Source: DL 50-A/2022 [corpo] art. 3 n.º 3 a)-c) (vigor 2023-02-25). Situations paid at the full tier value: night/weekend/holiday external emergency; establishment more than 60 km from Lisbon, Porto or Coimbra; metropolitan emergency network staffed by a doctor of another entity. -/
def coveredSituation (nightWeekendHolidayExternal over60kmFromLxPortoCoimbra metroNetworkOtherEntity : Bool) : Bool :=
  nightWeekendHolidayExternal || over60kmFromLxPortoCoimbra || metroNetworkOtherEntity

/-- Readings of n.º 9 for interns outside n.º 3 situations. -/
inductive InternReading
  /-- 50 % of the n.º 2 tier value, whatever the situation. -/
  | literal
  /-- 50 % of the value otherwise due (so 50 % × 75 % outside n.º 3 situations). -/
  | combined
  deriving DecidableEq, Repr

structure Overtime where
  /-- ordinal of the overtime hour, counted from 2023-02-01 -/
  hour : Nat
  /-- hourly value under DL 62/79 for the category and position -/
  base : Cents
  /-- one of the situations of n.º 3 -/
  covered : Bool
  /-- n.º 4 availability for 96 hours in eight weeks -/
  available96 : Bool
  /-- intern in the emergency roster (n.º 9) -/
  intern : Bool
  deriving Repr

/-- Source: DL 50-A/2022 [corpo] art. 3 n.ºs 2, 4 (vigor 2023-02-25). Applicable tier value; the after-150th-hour tier presupposes the 96-hour availability. -/
def applicableTier (o : Overtime) : Option Cents :=
  match tierValue o.hour with
  | none => none
  | some c => if o.hour > 150 && !o.available96 then none else some c

/-- Source: DL 50-A/2022 [corpo] art. 3 n.ºs 3, 5 (vigor 2023-02-25). Reference value: the tier value in n.º 3 situations, 75 % of it otherwise. -/
def referenceValue (covered : Bool) (c : Cents) : Cents :=
  if covered then c else c * 75 / 100

/-- Source: DL 50-A/2022 [corpo] art. 3 n.ºs 2, 3, 5, 6, 9 (vigor 2023-02-25). Hourly overtime value (cents, rounded down) of a doctor in emergency services. -/
def overtimeRate (rd : InternReading) (o : Overtime) : Cents :=
  match applicableTier o with
  | none => o.base
  | some c =>
    let v := referenceValue o.covered c
    if o.intern then
      let half := match rd with
        | .literal => c * 50 / 100
        | .combined => v * 50 / 100
      max half (o.base * 110 / 100)
    else if o.base > v then o.base * 115 / 100 else v

/-- Source: DL 50-A/2022 [corpo] art. 3 n.º 7 (vigor 2023-02-25). The same hourly value is used for overtime in "prevenção" (DL 62/79 art. 9 n.º 3). -/
def prevencaoRate (rd : InternReading) (o : Overtime) : Cents := overtimeRate rd o

/-- Source: DL 50-A/2022 [corpo] art. 3 n.º 1 (vigor 2023-02-25). Value due for an hour worked on `d`, while the regime is in force (art. 7). -/
def overtimeRateOn (rd : InternReading) (d : Date) (o : Overtime) : Option Cents :=
  if dl50aInForce d then some (overtimeRate rd o) else none

/-- n.º 6 cliff: for hours 51–100 in covered situations, a non-intern never gets a value strictly
between € 50,00 and € 57,50. -/
theorem dl50a_salto_n6 (rd : InternReading) (h : Nat) (b : Cents) (av : Bool)
    (h1 : 51 ≤ h) (h2 : h ≤ 100) :
    let r := overtimeRate rd ⟨h, b, true, av, false⟩
    r ≤ 5000 ∨ 5750 ≤ r := by
  have ht : tierValue h = some 5000 := by
    unfold tierValue; simp [show ¬ h ≤ 50 by omega, h2]
  have hg : ¬ h > 150 := by omega
  simp only [overtimeRate, applicableTier, ht, referenceValue]
  simp only [hg, decide_false, Bool.false_and, Bool.false_eq_true, ite_false, ite_true]
  unfold Cents at *
  split <;> omega

/-- The DL 62/79 floor of n.º 2 holds in every case (non-negative base). -/
theorem dl50a_nunca_abaixo_base (rd : InternReading) (o : Overtime) (hb : 0 ≤ o.base) :
    o.base ≤ overtimeRate rd o := by
  unfold overtimeRate
  split
  · exact Int.le_refl _
  · simp only
    unfold Cents at *
    split
    · cases rd <;> simp only <;> omega
    · split <;> omega

/-- Without the n.º 4 availability, under the fallback reading the 151st hour pays less than the 150th. -/
theorem semDisponibilidade_desce :
    overtimeRate .literal ⟨151, 3000, true, false, false⟩ <
      overtimeRate .literal ⟨150, 3000, true, false, false⟩ := by decide

/-- The two readings of n.º 9 differ for interns outside n.º 3 situations (e.g. hour 60, base € 20). -/
theorem leituras_internos_diferem :
    overtimeRate .literal ⟨60, 2000, false, true, true⟩ = 2500 ∧
    overtimeRate .combined ⟨60, 2000, false, true, true⟩ = 2200 := by decide

/-- Source: DL 50-A/2022 [corpo] art. 5 n.ºs 1-2 (vigor 2023-02-25). Hourly cap (×100, exact) of a medical service contract: the entity's 2019 average overtime hourly value, up to 35 % more when, for specialists in an establishment more than 60 km from Lisbon, Porto or Coimbra, manifest need, the prior DE-SNS opinion and the board's authorisation concur. -/
def serviceCapX100 (avg2019 : Cents)
    (manifestNeed over60km priorOpinionDESNS boardAuthorised specialist : Bool) : Int :=
  if manifestNeed && over60km && priorOpinionDESNS && boardAuthorised && specialist
  then avg2019 * 135 else avg2019 * 100

/-- Source: DL 50-A/2022 [corpo] art. 5 n.ºs 1-3 (vigor 2023-02-25). A service contract is valid (not null) only when staff provably cannot ensure the service and the hourly value respects the cap. -/
def serviceContractValid (staffCannotCover : Bool) (hourly avg2019 : Cents)
    (manifestNeed over60km priorOpinionDESNS boardAuthorised specialist : Bool) : Bool :=
  staffCannotCover &&
    decide (hourly * 100 ≤ serviceCapX100 avg2019 manifestNeed over60km priorOpinionDESNS boardAuthorised specialist)

theorem servico_majoracao_limitada (staff : Bool) (hourly avg : Cents) (a b c d e : Bool)
    (hv : serviceContractValid staff hourly avg a b c d e = true) : hourly * 100 ≤ avg * 135 ∨ avg < 0 := by
  unfold serviceContractValid serviceCapX100 at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  unfold Cents at *
  split at hv <;> omega

/-! ## DL 80-A/2022 -/

/-- Source: DL 80-A/2022 [corpo] art. 11 n.º 1 (vigor 2025-01-11). Entry into force on the day after publication (DR n.º 228/2022 of 2022-11-25). -/
def dl80aStart : Date := Date.addDays ⟨2022, 11, 25⟩ 1

/-- Source: DL 80-A/2022 [corpo] art. 11 n.º 1 (vigor 2025-01-11). A provision is in force on `d`: until 2023-12-31, except art. 7, until 2025-12-31. -/
def dl80aInForce (isArt7 : Bool) (d : Date) : Bool :=
  decide (dl80aStart ≤ d) && decide (d ≤ (if isArt7 then (⟨2025, 12, 31⟩ : Date) else ⟨2023, 12, 31⟩))

/-- Source: DL 80-A/2022 [corpo] art. 11 n.º 2 (vigor 2025-01-11). Art. 5 must be applied to borrowers already in the art. 3 conditions within 45 days of entry into force. -/
def art5AppliedOnTime (applied : Date) : Bool :=
  decide (applied.toDays ≤ dl80aStart.toDays + 45)

structure Credit where
  /-- credit for purchase/construction of own permanent home under DL 74-A/2017 -/
  hppUnder74A : Bool
  /-- credit institution, financial company or branch operating in Portugal -/
  regulatedLender : Bool
  outstanding : Cents
  deriving Repr

/-- Source: DL 80-A/2022 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Contracts covered: own-home credit with an institution, outstanding at most € 300 000. -/
def inScope (c : Credit) : Bool :=
  c.hppUnder74A && c.regulatedLender && decide (c.outstanding ≤ 30000000)

/-- Source: DL 80-A/2022 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Art. 7 applies whatever the outstanding amount. -/
def inScopeArt7 (c : Credit) : Bool := c.hppUnder74A && c.regulatedLender

theorem escopo_art7_mais_largo (c : Credit) (h : inScope c = true) : inScopeArt7 c = true := by
  simp [inScope, inScopeArt7] at *; exact ⟨h.1.1, h.1.2⟩

/-- Source: DL 80-A/2022 [corpo] art. 3 n.º 3 a) (vigor 1900-01-01). Effort rate (milli-percent, rounded down): all monthly instalments over monthly income. -/
def effortRate (instalments income : Cents) : Option Rate :=
  if income > 0 then some (instalments * 100000 / income) else none

inductive IncomeBasis | annualDeclared | dependentLast3 | irregular
  deriving DecidableEq, Repr

/-- Source: DL 80-A/2022 [corpo] art. 3 n.º 3 b) (vigor 1900-01-01). Basis ii) only for employees, iii) only for self-employed or seasonal/irregular earners; i) always. -/
def basisAllowed (b : IncomeBasis) (employee selfEmployedOrIrregular : Bool) : Bool :=
  match b with
  | .annualDeclared => true
  | .dependentLast3 => employee
  | .irregular => selfEmployedOrIrregular

/-- Source: DL 80-A/2022 [corpo] art. 3 n.º 3 b) i)-iii) (vigor 1900-01-01). Monthly income: last declared annual net income / 12; average of the last three months; or the mensualized amount. -/
def monthlyIncome (b : IncomeBasis) (annualNet m1 m2 m3 mensualized : Cents) : Cents :=
  match b with
  | .annualDeclared => annualNet / 12
  | .dependentLast3 => (m1 + m2 + m3) / 3
  | .irregular => mensualized

/-- Source: DL 80-A/2022 [corpo] art. 3 n.º 1 a) i) (vigor 1900-01-01). Reference effort rate: the homologous one, or the one at signing for contracts signed in the last 12 months. -/
def referenceEffort (contractAgeMonths : Nat) (homologous atSigning : Rate) : Rate :=
  if contractAgeMonths < 12 then atSigning else homologous

/-- Source: DL 80-A/2022 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Significant aggravation: reaching 36 % after a ≥ 5 pp increase or an index rise ≥ the projected one (a), or being above 36 % before and such an increase occurring (b). -/
def significantAggravation (prior current : Rate) (indexRiseTrigger : Bool) : Bool :=
  let trig := decide (current - prior ≥ 5000) || indexRiseTrigger
  (decide (current ≥ 36000) && trig) || (decide (prior > 36000) && trig)

/-- Source: DL 80-A/2022 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Significant effort rate: at least 50 %. -/
def significantEffort (current : Rate) : Bool := decide (current ≥ 50000)

/-- Al. b) with subal. ii) yields "agravamento significativo" although the effort rate fell to 30 %. -/
theorem agravamento_com_esforco_abaixo_36 : significantAggravation 40000 30000 true = true := by decide

/-- Source: DL 80-A/2022 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The institution checks at least 60 days before the next interest-rate reset. -/
def checkOnTime (check reset : Date) : Bool := decide (check.toDays + 60 ≤ reset.toDays)

/-- Source: DL 80-A/2022 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The borrower supplies the requested information within 10 days. -/
def borrowerReplyOnTime (request reply : Date) : Bool := decide (reply.toDays ≤ request.toDays + 10)

/-- Source: DL 80-A/2022 [corpo] art. 6 n.ºs 1, 8 (vigor 2023-05-30). The term extension with option to resume may be offered unless the borrower already exercised the resumption right (BdP maturity limits do not prevent it, n.º 9). -/
def extensionMayBeOffered (alreadyResumedBefore _exceedsBdPMaturityLimit : Bool) : Bool :=
  !alreadyResumedBefore

/-- Source: DL 80-A/2022 [corpo] art. 6 n.º 4 (vigor 2023-05-30). Annual durable-medium notice of the resumption right in each of the first five years (`year` = 1, 2, …) after the extension. -/
def annualNoticeDue (extensionActive : Bool) (year : Nat) : Bool :=
  extensionActive && decide (1 ≤ year) && decide (year ≤ 5)

/-- Source: DL 80-A/2022 [corpo] art. 6 n.º 6 (vigor 2023-05-30). Resumption request within 10 days of the adjusted schedule being made available. -/
def resumptionRequestOnTime (elements request : Date) : Bool :=
  decide (elements.toDays ≤ request.toDays) && decide (request.toDays ≤ elements.toDays + 10)

/-- Source: DL 80-A/2022 [corpo] art. 6 n.º 7 (vigor 2023-05-30). The institution carries out the resumption within 10 days of the request. -/
def institutionResumptionOnTime (request done : Date) : Bool := decide (done.toDays ≤ request.toDays + 10)

/-- An extension applied on the last day of the decree (2023-12-31) still calls for notices in the
fifth year, i.e. after 2027-12-31, four years past the end set by art. 11 n.º 1. -/
theorem aviso_quinto_ano_apos_vigencia :
    dl80aInForce false ⟨2023, 12, 31⟩ = true ∧ annualNoticeDue true 5 = true ∧
    dl80aInForce false ⟨2027, 12, 31⟩ = false := by decide

/-- Source: DL 80-A/2022 [corpo] art. 7 (vigor 2025-01-11). The early-repayment fee of DL 74-A/2017 art. 23 n.º 5 a) is not due until 2025-12-31 (from entry into force, art. 11). -/
def earlyRepaymentFeeWaived (c : Credit) (d : Date) : Bool :=
  inScopeArt7 c && dl80aInForce true d

/-! ## DRR 1/2021/M (TVDE operators, Madeira) -/

inductive AccessRoute | licensing | averbamento
  deriving DecidableEq, Repr

/-- Source: DRR 1/2021/M [corpo] art. 6 n.º 1 (vigor 1900-01-01). Licensing is always available; registration (averbamento) only for operators licensed by the IMT already operating in the Region. -/
def routeAvailable (r : AccessRoute) (imtLicensedOperatingInRegion : Bool) : Bool :=
  match r with
  | .licensing => true
  | .averbamento => imtLicensedOperatingInRegion

/-- Source: DRR 1/2021/M [corpo] art. 6 n.º 2 (vigor 1900-01-01). Application complete: DLR 14/2020/M elements plus a stable establishment in the Region proven by municipal licence or tax declaration. -/
def applicationComplete (dlrElements stableEstablishment proofAttached : Bool) : Bool :=
  dlrElements && stableEstablishment && proofAttached

/-- Source: DRR 1/2021/M [corpo] art. 6 n.º 3 (vigor 1900-01-01). Renewal request at least 60 days before the licence expires. -/
def renewalOnTime6 (request expiry : Date) : Bool := decide (request.toDays + 60 ≤ expiry.toDays)

/-- Source: DRR 1/2021/M [corpo] art. 7 n.º 2 (vigor 1900-01-01). Renewal requested with not less than 60 days' notice of the end of validity. -/
def renewalOnTime7 (request expiry : Date) : Bool := decide (expiry.toDays - request.toDays ≥ 60 ∧ request.toDays ≤ expiry.toDays)

theorem renovacao_art6_igual_art7 (r e : Date) : renewalOnTime6 r e = renewalOnTime7 r e := by
  simp only [renewalOnTime6, renewalOnTime7, decide_eq_decide]; omega

/-- Source: DRR 1/2021/M [corpo] art. 7 n.ºs 4-5 (vigor 1900-01-01). End of a five-year licence (initial or renewed) started on `start` (for IMT licences, the IMT issuance date). -/
def licenceEnd (start : Date) : Date :=
  ⟨start.y + 5, start.m, min start.d (Date.daysInMonth (start.y + 5) start.m)⟩

/-- Source: DRR 1/2021/M [corpo] art. 7 n.º 1 (vigor 1900-01-01). A registered IMT licence keeps only the IMT term then running. -/
def averbamentoEnd (imtTermEnd : Date) : Date := imtTermEnd

/-- Source: DRR 1/2021/M [corpo] art. 7 n.º 7 (vigor 1900-01-01). The procedure is extinguished when required documents are not delivered within 15 days. -/
def procedureExtinguished (delivered : Bool) (daysElapsed : Nat) : Bool := !delivered && decide (daysElapsed > 15)

/-- Source: DRR 1/2021/M [corpo] art. 7 n.º 6 (vigor 1900-01-01). A request for documents interrupts only the administration's deadlines (restarting them from the request). -/
def adminDeadlineStart (procStart : Date) (lastDocRequest : Option Date) : Date :=
  match lastDocRequest with
  | none => procStart
  | some r => r

/-- Source: DRR 1/2021/M [corpo] art. 8 n.ºs 1, 2, 5 (vigor 1900-01-01). At most three vehicles per operator. -/
def maxVehicles : Nat := 3

/-- Source: DRR 1/2021/M [corpo] art. 8 n.ºs 1, 5, 8, 9 (vigor 1900-01-01). A licence or registration may be granted: at most three vehicles, no related company already licensed, no shared member/officer with a licensed operator. -/
def licenceGrantable (vehicles : Nat) (relatedCompanyLicensed sharedMemberOrOfficer : Bool) : Bool :=
  decide (vehicles ≤ maxVehicles) && !relatedCompanyLicensed && !sharedMemberOrOfficer

/-- Source: DRR 1/2021/M [corpo] art. 8 n.º 4 (vigor 1900-01-01). Notice of a vehicle withdrawn from the activity within 15 days. -/
def withdrawalNoticeOnTime (days : Nat) : Bool := decide (days ≤ 15)

/-- Source: DRR 1/2021/M [corpo] art. 8 n.º 7 (vigor 1900-01-01). The DRETT's deadline for corporate documents is at least 15 days. -/
def docDeadlineValid (days : Nat) : Bool := decide (15 ≤ days)

structure Request where
  /-- order of entry -/
  entry : Nat
  /-- process ready for decision -/
  ready : Bool
  /-- delayed by inertia or other cause attributable to the applicant -/
  delayedByApplicant : Bool
  deriving Repr

/-- Source: DRR 1/2021/M [corpo] art. 9 n.ºs 1-2 (vigor 1900-01-01). `a` is decided before `b`: order of entry, except that a later process already concluded passes one delayed by its applicant. -/
def decidedBefore (a b : Request) : Bool :=
  if a.entry < b.entry then !(a.delayedByApplicant && b.ready)
  else if b.entry < a.entry then b.delayedByApplicant && a.ready
  else false

/-- Source: DRR 1/2021/M [corpo] art. 9 n.º 3 (vigor 1900-01-01). Notification order for freed vehicle authorisations once the quota is exhausted: operators who got fewer vehicles than asked (by seniority), then pending applicants (oldest first). -/
def notificationQueue {α : Type} (underservedBySeniority pendingByAge : List α) : List α :=
  underservedBySeniority ++ pendingByAge

/-- Source: DRR 1/2021/M [corpo] art. 9 n.ºs 3-4 (vigor 1900-01-01). An interested party keeps the right only if it confirms interest within 15 days; silence is renunciation. -/
def keepsRight (confirmed : Bool) (daysToReply : Nat) : Bool := confirmed && decide (daysToReply ≤ 15)

/-- Source: DRR 1/2021/M [corpo] art. 9 n.ºs 3-4 (vigor 1900-01-01). The freed authorisation goes to the first party in the queue that keeps its right (`(party, confirmed, days)`). -/
def allocateFreed {α : Type} : List (α × Bool × Nat) → Option α
  | [] => none
  | (p, c, d) :: rest => if keepsRight c d then some p else allocateFreed rest

/-! ## Lei 62/2011 -/

/-- Where the industrial-property right is invoked: the Tribunal da Propriedade Intelectual or, if
the parties agree, arbitration.
Source: Lei 62/2011 [corpo] art. 3 n.º 1 (vigor 2019-01-09). -/
inductive Foro | tribunal | arbitragem

/-- Industrial-property right invoked within 30 days of INFARMED's publication.
Source: Lei 62/2011 [corpo] art. 3 n.º 1 (vigor 2019-01-09). -/
def invokedOnTime (foro : Foro) (publication filing : Date) : Bool :=
  match foro with
  | .tribunal => decide (filing.toDays ≤ ccEndJuizo calendario publication.toDays 30)
  | .arbitragem => decide (filing.toDays ≤ ccEnd calendario publication.toDays 30)

/-- The thirty days end on Wednesday, 6 August 2025: the last day in arbitration, and 1 September in
court. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (invokedOnTime .tribunal ⟨2025, 7, 7⟩) =
      [true, false] ∧
    [⟨2025, 8, 6⟩, ⟨2025, 8, 7⟩].map (invokedOnTime .arbitragem ⟨2025, 7, 7⟩) =
      [true, false] := by decide +kernel

/-- Source: Lei 62/2011 [corpo] art. 3 n.º 2 (vigor 2019-01-09). Without a defence within 30 days of citation/notification, the generic applicant may not exploit while the invoked rights are in force. -/
def exploitationBarred (contested : Bool) (daysToDefence : Nat) (rightsInForce : Bool) : Bool :=
  rightsInForce && !(contested && decide (daysToDefence ≤ 30))

/-- Source: Lei 62/2011 [corpo] art. 3 n.º 4 c) (vigor 2019-01-09). The arbitral hearing takes place within 60 days of the defence. -/
def hearingOnTime (defence hearing : Date) : Bool := decide (hearing.toDays ≤ defence.toDays + 60)

inductive AppealEffect | devolutivo | suspensivo
  deriving DecidableEq, Repr

/-- Source: Lei 62/2011 [corpo] art. 3 n.º 7 (vigor 2019-01-09). Appeal from the arbitral decision to the Relação, with merely devolutive effect. -/
def arbitralAppealEffect : AppealEffect := .devolutivo

/-- Source: Lei 62/2011 [corpo] art. 7 (vigor 1900-01-01). The generic's retail price is at least 50 % below the reference medicine's (same dosage and pharmaceutical form). -/
def genericPriceOk (pvpGeneric pvpReference : Cents) : Bool := decide (2 * pvpGeneric ≤ pvpReference)

/-- Source: Lei 62/2011 [corpo] art. 9 n.º 2 (vigor 1900-01-01). INFARMED publishes the art. 15.º-A elements within 30 days of entry into force. -/
def transitionalPublicationOnTime (entry publication : Date) : Bool :=
  decide (publication.toDays ≤ entry.toDays + 30)

/-- The holder has 30 days from that publication to invoke the right, under arts. 2 and 3.
Source: Lei 62/2011 [corpo] art. 9 n.º 3 (vigor 1900-01-01). -/
def transitionalInvocationOnTime (foro : Foro) (publication filing : Date) : Bool :=
  invokedOnTime foro publication filing

/-- The invocation comes at most 60 days after the entry into force, with the end passed to a day on
which the court is open. -/
theorem lei62_invocacao_transitoria_max (foro : Foro) (e p f : Date)
    (h1 : transitionalPublicationOnTime e p = true)
    (h2 : transitionalInvocationOnTime foro p f = true) :
    f.toDays ≤ ccEndJuizo calendario e.toDays 60 := by
  have h3 : ccEndJuizo calendario p.toDays 30 ≤ ccEndJuizo calendario e.toDays 60 :=
    roll_mono _ (Nat.add_le_add_right (of_decide_eq_true h1) 30)
  cases foro with
  | tribunal => exact Nat.le_trans (of_decide_eq_true h2) h3
  | arbitragem =>
    refine Nat.le_trans (of_decide_eq_true h2) (Nat.le_trans (roll_sub _ _ ?_ _) h3)
    intro z hz
    simp only [ccJuizoOpen, ccOpen, Bool.not_eq_true', Bool.or_eq_false_iff] at hz ⊢
    exact hz.1

/-! ## Lei 56/2019 art. 2 -/

/-- Source: Lei 56/2019 [corpo] art. 2 (vigor 1900-01-01). Decree-laws (number, year) declared not in force in the PCM area: DL 62/81, 285/81, 17/82, 226/82, 171/83, 243/83, 406/83. -/
def notInForcePCM : List (Nat × Nat) :=
  [(62, 1981), (285, 1981), (17, 1982), (226, 1982), (171, 1983), (243, 1983), (406, 1983)]

/-- Source: Lei 56/2019 [corpo] art. 2 (vigor 1900-01-01). Whether DL `n`/`y` is declared not in force by this article. -/
def declaredNotInForce (n y : Nat) : Bool := notInForcePCM.contains (n, y)

end Law.Acts.Varios.P1915
