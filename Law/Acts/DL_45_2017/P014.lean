import Law.Common

/-!
# DL 45/2017 (instrumentos de medição: transposição da Diretiva 2014/32/UE), batch 014

The DB row for [decreto] art. 44 holds the entry-into-force clause followed by the text of
anexo I (essential requirements) and the first part of anexo II (specific requirements,
IM-001 to IM-006). Everything below is cited as art. 44 because that is the DB row.

## Articles formalized
* art. 44: entry into force the day after publication (DR 2017-04-27 → 2017-04-28).
* anexo I: the three-pronged definition of «venda direta» and the 10.4 duty to show the result to
  both parties; 8.5 no reset-to-zero for public-service meters; 9.5 scale divisions 1/2/5 × 10ⁿ;
  11.1 durable record of the result (non-utility, not repeatable, normally used with a party absent).
* IM-001 (water): flow ratios Q3/Q1 ≥ 40, Q2/Q1 = 1,6, Q4/Q3 = 1,25; temperature and pressure ranges;
  EMA 2 % / 3 % / 5 % by zone and temperature; critical change value (min of two); durability limits.
* IM-002 (gas): +0,5 % EMA for temperature-converting meters and the +0,5 % per 10 ºC step outside the
  30 ºC band; flow-disturbance limit EMA/3; durability for classes 1,5 and 1,0; 5-year power source
  with warning at 90 %; 8 000 h roll-over; conversion-device EMA 0,5 / 0,7 / 1 %; 10 a)-b) classes
  Member States must allow.
* IM-003 (electricity): minimum voltage/frequency ranges, critical change value
  `m · Un · Imax · 10⁻⁶ kWh` (= `m · Un · Imax` mWh, exact), 1,5 % for overcurrent, 10 % below rated
  voltage, 4-month readability, no-load window 0,8–1,1 Un, class A/B/C placing in service.
* IM-004 (thermal energy): Δθmax/Δθmin ≥ 10 with Δθmin ∈ {3, 5, 10} K, qp/qi ≥ 10; the sub-assembly
  EMA formulas E_f (capped at 5 %), E_t, E_c and E = E_f + E_t + E_c; 0,1 ºC sensor durability;
  class 3 / class 2 placing in service.
* IM-005 (liquids other than water): EMA = max(table value, E_min); E_min = 2 · QMM · A/100 and
  E_min ≥ 2R; conversion-device limits (A − B, A/10, 2/5); critical change value max(EMA/5, E_min);
  air/gas limits 0,5 % / 1 % with the 1 % QMM floor; 5.5.3 price tolerance; direct-sale and fuel
  dispenser reset rules.

## Modelling choices
* Rates are `Rate` (milli-percent). Flows, volumes and voltages are natural numbers in whatever unit
  the instrument uses; ratios are checked by cross-multiplication, so no rounding is introduced.
  Temperatures are in tenths of ºC (0,1 ºC = 1).
* IM-004 E_f/E_t/E_c are computed in milli-percent with floor division (the statute does not round);
  the DB text lacks the closing parenthesis in the E_t and E_c formulas (DB artefact, harmless).
* IM-002 2.2: «por cada intervalo de amplitude 10 ºC» is read as counting every started 10 ºC step.
* IM-005: the Quadro 2 values A and B are missing from the DB, so they are parameters.

## Findings
* `airLimit_overlap`, `airLimit_conj_gap`: depends on the reading. IM-005 n.º 5.3 sets a limit of
  «0,5 %, no caso de líquidos não potáveis e de líquidos com viscosidade não maior que 1 mPa·s» and
  of «1 %, no caso de líquidos potáveis e de líquidos com viscosidade maior que 1 mPa·s». The doubt
  is on non-potable liquids above 1 mPa·s (e.g. a heavier fuel) and potable ones at or below it.
  - each «e de» lists two classes: those liquids have both limits (`airLimit_overlap`);
  - each «e de» joins two conditions: those liquids have no limit (`airLimit_conj_gap`);
  - the 0,5 % is for the liquids that are both non-potable and of viscosity not above 1 mPa·s, and
    the 1 % for all the others: each liquid has one limit. No defect. No theorem encodes this
    reading.

## Notes (not findings)
* Annex I 9.5 «n um número inteiro ou zero»: zero is an integer, redundant.
* IM-001 7.2.2 keys the after-durability error on the meter's design range (0,1–30 ºC vs 30–90 ºC),
  while n.º 2 allows a meter designed for both ranges; the stricter reading is not decided here.
* IM-004 n.º 3 gives the same formula for classes 1, 2 and 3: the class enters only through E_f.
* IM-002 Part I definitions swap «transição»/«máximo»/«permanente» labels for Q_max and Q_t (DB/drafting
  slip, the operative rules use Q_max and Q_t consistently).

## Left out (data-gap in the DB text)
* Anexo I Quadro 1 (temperature limits); IM-002 1.1 flow table and Quadro 1 (base EMA); IM-003
  Quadros 1-3; IM-005 Quadros 1-5: all «(ver documento original)». The surrounding rules that
  reference them are formalized with the table values as parameters.
-/

namespace Law.Acts.DL_45_2017.P014

open Law

/-! ## Article 44: entry into force -/

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Publication date in DR n.º 82/2017. -/
def publication : Date := ⟨2017, 4, 27⟩

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). «entra em vigor no dia seguinte ao da sua publicação». -/
def entryIntoForce : Date := publication.addDays 1

theorem entryIntoForce_eq : entryIntoForce = ⟨2017, 4, 28⟩ := by decide +kernel

/-! ## Anexo I: essential requirements -/

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo I «Venda direta»: price based on the result,
a consumer (or equally protected party) involved, and all parties accept the result then and there. -/
def isDirectSale (priceBasedOnResult consumerOrEquivalent allPartiesAccept : Bool) : Bool :=
  priceBasedOnResult && consumerOrEquivalent && allPartiesAccept

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo I 10.4: an instrument for direct sale must show
the result to both parties once installed. -/
def mustShowBothParties (priceBasedOnResult consumerOrEquivalent allPartiesAccept : Bool) : Bool :=
  isDirectSale priceBasedOnResult consumerOrEquivalent allPartiesAccept

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo I 8.5: totals used for billing of public-service
supplies (electricity, gas, thermal energy, water) may not be reset to zero during use. -/
def resetToZeroAllowed (publicServiceSupply totalUsedForPayment : Bool) : Bool :=
  !(publicServiceSupply && totalUsedForPayment)

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo I 9.5: unless anexo II says otherwise, the scale
division is 1, 2 or 5 × 10ⁿ (n integer); `mantissa` is the leading factor. -/
def validScaleDivision (annexIIOverride : Bool) (mantissa : Nat) (_n : Int) : Bool :=
  annexIIOverride || mantissa == 1 || mantissa == 2 || mantissa == 5

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo I 11.1: a non-utility instrument must record the
result durably when the measurement cannot be repeated and a party is normally absent. -/
def durableRecordRequired (publicServiceSupply repeatable partyNormallyAbsent : Bool) : Bool :=
  !publicServiceSupply && !repeatable && partyNormallyAbsent

/-! ## IM-001: water meters -/

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-001 n.º 1: Q3/Q1 ≥ 40, Q2/Q1 = 1,6,
Q4/Q3 = 1,25 (by cross-multiplication). -/
def waterFlowsValid (q1 q2 q3 q4 : Nat) : Prop :=
  0 < q1 ∧ 40 * q1 ≤ q3 ∧ 5 * q2 = 8 * q1 ∧ 4 * q4 = 5 * q3

instance (q1 q2 q3 q4 : Nat) : Decidable (waterFlowsValid q1 q2 q3 q4) := by
  unfold waterFlowsValid; infer_instance

/-- The four characteristic flows of a valid water meter are strictly ordered, so both EMA zones
are non-empty. -/
theorem waterFlows_ordered (q1 q2 q3 q4 : Nat) (h : waterFlowsValid q1 q2 q3 q4) :
    q1 < q2 ∧ q2 < q3 ∧ q3 < q4 := by
  unfold waterFlowsValid at h; omega

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-001 n.º 2: temperature range
0,1 ºC to ≥ 30 ºC, or 30 ºC to ≥ 90 ºC (tenths of ºC). -/
def waterTempRangeValid (lo hi : Nat) : Bool :=
  (lo == 1 && 300 ≤ hi) || (lo == 300 && 900 ≤ hi)

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-001 n.º 3: pressure range 0,3 bar to at
least 10 bar (tenths of bar). -/
def waterPressureRangeValid (lo hi : Nat) : Bool := lo == 3 && 100 ≤ hi

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-001 n.ºs 5-6: EMA (milli-%) at flow `q`
and water temperature `t` (tenths of ºC); `none` outside [Q1, Q4]. -/
def waterEMA (q1 q2 q4 q : Nat) (t : Nat) : Option Rate :=
  if q2 ≤ q ∧ q ≤ q4 then some (if t ≤ 300 then 2000 else 3000)
  else if q1 ≤ q ∧ q < q2 then some 5000
  else none

/-- The lower zone is always at least as lax as the upper zone, and the step at Q2 is a cliff
of 3 or 2 percentage points. -/
theorem waterEMA_cliff_at_Q2 (q1 q2 q4 t : Nat) (h1 : q1 < q2) (h2 : q2 ≤ q4) :
    waterEMA q1 q2 q4 (q2 - 1) t = some 5000 ∧
    (waterEMA q1 q2 q4 q2 t = some 2000 ∨ waterEMA q1 q2 q4 q2 t = some 3000) := by
  unfold waterEMA
  refine ⟨?_, ?_⟩
  · rw [if_neg (by omega), if_pos (by omega)]
  · rw [if_pos (by omega)]; split <;> simp

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-001 n.º 7.1.3: critical change value is
the smaller of half the upper-zone EMA on the measured volume and the EMA on one minute at Q3
(both supplied as volumes). -/
def waterCriticalChange (halfUpperEMAVolume emaOnQ3Minute : Nat) : Nat :=
  min halfUpperEMAVolume emaOnQ3Minute

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-001 n.º 7.2.1: maximum variation after the
durability test (3 % lower zone, 1,5 % upper zone). -/
def waterDurabilityVariation (upperZone : Bool) : Rate := if upperZone then 1500 else 3000

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-001 n.º 7.2.2: maximum error after the
durability test (6 % lower zone; 2,5 % / 3,5 % upper zone for meters designed for 0,1-30 ºC / 30-90 ºC). -/
def waterDurabilityError (upperZone hotRange : Bool) : Rate :=
  if !upperZone then 6000 else if hotRange then 3500 else 2500

/-- After durability, the admissible error is strictly larger than the initial EMA in every zone,
by 1 point (lower zone) or 0,5 points (upper zone). -/
theorem waterDurability_relaxes :
    waterDurabilityError false false - 5000 = 1000 ∧
    waterDurabilityError true false - 2000 = 500 ∧
    waterDurabilityError true true - 3000 = 500 := by decide

/-! ## IM-002: gas meters and volume conversion devices -/

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 2.2: EMA increment (milli-%) for a
temperature-converting meter indicating only converted volume; `dev` = |T − T_spec| in ºC, `T_spec`
between 15 and 25 ºC; +0,5 % within ±15 ºC, plus 0,5 % for every started 10 ºC step beyond. -/
def gasTempConversionIncrement (dev : Nat) : Nat :=
  if dev ≤ 15 then 500 else 500 + 500 * (((dev - 15) + 9) / 10)

theorem gasTempConversionIncrement_mono (a b : Nat) (h : a ≤ b) :
    gasTempConversionIncrement a ≤ gasTempConversionIncrement b := by
  unfold gasTempConversionIncrement
  have : ((a - 15) + 9) / 10 ≤ ((b - 15) + 9) / 10 := Nat.div_le_div_right (by omega)
  split <;> split <;> omega

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 3.2: flow disturbances may not
exceed one third of the EMA (checked as 3 · effect ≤ EMA). -/
def gasFlowDisturbanceOk (effect ema : Nat) : Bool := 3 * effect ≤ ema

/-- Gas meter accuracy classes. -/
inductive GasClass | c15 | c10
  deriving DecidableEq, Repr

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 4: durability (milli-%): class 1,5
variation ≤ 2 % (between Q_t and Q_max) and error ≤ 2 × EMA; class 1,0 variation ≤ EMA/3 and error ≤ EMA. -/
def gasDurabilityOk (c : GasClass) (ema variation error : Rate) : Bool :=
  match c with
  | .c15 => variation ≤ 2000 && error ≤ 2 * ema
  | .c10 => 3 * variation ≤ ema && error ≤ ema

/-- Class 1,0 durability implies the error part of class 1,5 durability (for a non-negative EMA). -/
theorem gasDurability_c10_error_stricter (ema v e : Rate) (h0 : 0 ≤ ema)
    (h : gasDurabilityOk .c10 ema v e = true) : e ≤ 2 * ema := by
  simp only [gasDurabilityOk, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Rate at *; omega

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 5.2: a dedicated power source lasts
at least 5 years (60 months) and must warn once 90 % of its life has elapsed (`life` in months). -/
def gasPowerSourceOk (life : Nat) : Bool := 60 ≤ life

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 5.2: warning due when elapsed ≥ 90 %
of the useful life (cross-multiplied). -/
def gasPowerWarningDue (life elapsed : Nat) : Bool := 9 * life ≤ 10 * elapsed

/-- With the minimum 5-year life the warning is due from month 54 (4,5 years), never before. -/
theorem gasPowerWarning_min_life : gasPowerWarningDue 60 54 = true ∧ gasPowerWarningDue 60 53 = false := by
  decide

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 5.3: the indicator must not roll over
within 8 000 hours at Q_max (`qmaxPerHour` in units of the last digit). -/
def gasDigitsSufficient (digits qmaxPerHour : Nat) : Bool := 8000 * qmaxPerHour < 10 ^ digits

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 8: conversion device EMA (milli-%):
0,5 % at reference conditions (20 ± 3 ºC, 60 ± 15 % humidity, nominal supply); otherwise 0,7 % for
temperature conversion and 1 % for other conversion devices. -/
def gasConverterEMA (atReferenceConditions temperatureOnly : Bool) : Rate :=
  if atReferenceConditions then 500 else if temperatureOnly then 700 else 1000

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-002 n.º 10 a)-b): meters a Member State must
accept: domestic use, class 1,5 or 1,0 with Q_max/Q_min ≥ 150; commercial/light industry, any class 1,5. -/
def gasMeterMustBeAccepted (domestic : Bool) (c : GasClass) (qmax qmin : Nat) : Bool :=
  if domestic then 150 * qmin ≤ qmax else c == .c15

/-! ## IM-003: active electrical energy meters -/

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-003 n.º 2: the EMA must hold at least for
0,9 Un ≤ U ≤ 1,1 Un and 0,98 fn ≤ f ≤ 1,02 fn. -/
def elecInMinimumRange (un u fn f : Nat) : Bool :=
  9 * un ≤ 10 * u && 10 * u ≤ 11 * un && 98 * fn ≤ 100 * f && 100 * f ≤ 102 * fn

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-003 n.º 4.3.1: critical change value
`m · Un · Imax · 10⁻⁶` kWh, i.e. exactly `m · Un[V] · Imax[A]` milliwatt-hours. -/
def elecCriticalChange_mWh (m un imax : Nat) : Nat := m * un * imax

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-003 n.ºs 4.3.2 and 5.1: critical change
1,5 % for overcurrent; error ≤ 10 % below rated voltage (milli-%). -/
def elecOvercurrentCritical : Rate := 1500

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-003 n.º 5.1: error ≤ 10 % below the rated
operating voltage. -/
def elecUndervoltageMaxError : Rate := 10000

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-003 n.º 5.3: readings must remain readable
for at least 4 months after a power failure. -/
def elecReadableAfterFailureOk (months : Nat) : Bool := 4 ≤ months

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-003 n.º 5.4: with no current, the meter must
register no energy for any 0,8 Un ≤ U ≤ 1,1 Un. -/
def elecNoLoadWindow (un u : Nat) : Bool := 8 * un ≤ 10 * u && 10 * u ≤ 11 * un

/-- The no-load window covers the whole minimum voltage range of n.º 2. -/
theorem elecNoLoad_covers_range (un u fn f : Nat) (h : elecInMinimumRange un u fn f = true) :
    elecNoLoadWindow un u = true := by
  simp [elecInMinimumRange, elecNoLoadWindow] at *; omega

/-- Electricity meter accuracy classes. -/
inductive ElecClass | A | B | C
  deriving DecidableEq, Repr

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-003 n.º 7 a)-b): domestic use must accept any
class A meter (class B may be required for specified purposes); commercial use must accept class B
(class C may be required). `stricterRequired` is the Member State's option. -/
def elecRequiredClass (domestic stricterRequired : Bool) : ElecClass :=
  match domestic, stricterRequired with
  | true, false => .A
  | true, true => .B
  | false, false => .B
  | false, true => .C

/-! ## IM-004: thermal energy meters -/

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-004 n.º 1.1/1.3: Δθmax/Δθmin ≥ 10 with
Δθmin ∈ {3, 5, 10} K, and qp/qi ≥ 10. -/
def thermalRatingsValid (dThetaMin dThetaMax qp qi : Nat) : Bool :=
  (dThetaMin == 3 || dThetaMin == 5 || dThetaMin == 10) && 10 * dThetaMin ≤ dThetaMax && 10 * qi ≤ qp

/-- Thermal meter accuracy classes. -/
inductive ThermalClass | c1 | c2 | c3
  deriving DecidableEq, Repr

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-004 n.º 7.1: flow sensor EMA (milli-%):
class 1: 1 + 0,01 qp/q; class 2: 2 + 0,02 qp/q; class 3: 3 + 0,05 qp/q; capped at 5 %. -/
def thermalEf (c : ThermalClass) (qp q : Nat) : Nat :=
  let raw := match c with
    | .c1 => 1000 + 10 * qp / q
    | .c2 => 2000 + 20 * qp / q
    | .c3 => 3000 + 50 * qp / q
  min raw 5000

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-004 n.º 7.2: temperature-sensor pair EMA
0,5 + 3 · Δθmin/Δθ (milli-%). -/
def thermalEt (dThetaMin dTheta : Nat) : Nat := 500 + 3000 * dThetaMin / dTheta

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-004 n.º 7.3: calculator EMA
0,5 + Δθmin/Δθ (milli-%). -/
def thermalEc (dThetaMin dTheta : Nat) : Nat := 500 + 1000 * dThetaMin / dTheta

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-004 n.º 3: complete meter EMA
E = E_f + E_t + E_c (same formula for classes 1, 2, 3). -/
def thermalE (c : ThermalClass) (qp q dThetaMin dTheta : Nat) : Nat :=
  thermalEf c qp q + thermalEt dThetaMin dTheta + thermalEc dThetaMin dTheta

/-- Worst case at the lower limits: at Δθ = Δθmin, E_t = 3,5 % and E_c = 1,5 %. -/
theorem thermal_at_dThetaMin (d : Nat) (h : 0 < d) : thermalEt d d = 3500 ∧ thermalEc d d = 1500 := by
  unfold thermalEt thermalEc
  constructor
  · rw [Nat.mul_div_cancel _ h]
  · rw [Nat.mul_div_cancel _ h]

/-- The 5 % flow-sensor cap binds for class 3 as soon as qp/q ≥ 40, which lies inside the permitted
flow range of every meter with qp/qi ≥ 40 (the minimum ratio is only 10). -/
theorem thermalEf_c3_capped (qp q : Nat) (hq : 0 < q) (h : 40 * q ≤ qp) : thermalEf .c3 qp q = 5000 := by
  unfold thermalEf
  have : 2000 ≤ 50 * qp / q := by
    rw [Nat.le_div_iff_mul_le hq]; omega
  simp only; omega

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-004 n.º 5.2: temperature-sensor variation
after durability ≤ 0,1 ºC (tenths of ºC). -/
def thermalSensorDurabilityOk (variationTenths : Nat) : Bool := variationTenths ≤ 1

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-004 n.º 8 a)-b): domestic use must accept any
class 3 meter; commercial use may be required to use class 2. -/
def thermalRequiredClass (domestic stricterRequired : Bool) : ThermalClass :=
  if !domestic && stricterRequired then .c2 else .c3

/-! ## IM-005: continuous dynamic measuring systems for liquids other than water -/

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 2.4.1 condição 2: E_min = 2 · QMM ·
A/100, with A (milli-%) from line A of Quadro 2 (missing in the DB, a parameter); result in units of
QMM × 10⁻⁵. -/
def liquidEmin (qmm : Nat) (a : Rate) : Int := 2 * qmm * a

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 2.4.1 condição 1: E_min ≥ 2R
(R the smallest scale division), in the same units. -/
def liquidEminScaleOk (emin r : Int) : Bool := 2 * r ≤ emin

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 2.3: the EMA is the larger of the
table value (Quadro 2/3) and E_min, in absolute terms. -/
def liquidEMA (tableEMA emin : Int) : Int := max tableEMA.natAbs emin.natAbs

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 2.6: conversion devices ±(A − B);
calculator A/10 (rate × 10, exact); calculation of each characteristic quantity 2/5 of the n.º 2.6 b)
accuracy (× 5, exact). -/
def liquidConverterEMA (a b : Rate) : Rate := a - b

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 2.6 a) and 2.7: calculator error
(any calculation) within A/10, checked as 10 · err ≤ A. -/
def liquidCalculatorOk (a err : Rate) : Bool := 10 * err ≤ a

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 2.6 c): calculation of each
characteristic quantity within 2/5 of the n.º 2.6 b) value, checked as 5 · err ≤ 2 · b. -/
def liquidCalcFunctionOk (assocAccuracy err : Rate) : Bool := 5 * err ≤ 2 * assocAccuracy

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 3.2: critical change value is the
larger of EMA/5 and E_min (scaled × 5 to stay exact). -/
def liquidCriticalChange5 (ema emin : Nat) : Nat := max ema (5 * emin)

/-- The critical change never falls below E_min (in the ×5 scale). -/
theorem liquidCriticalChange_ge_emin (ema emin : Nat) : 5 * emin ≤ liquidCriticalChange5 ema emin := by
  unfold liquidCriticalChange5; omega

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 5.3, read with each «e de» listing
two classes: the limits (milli-%) that apply to a liquid. The 0,5 % class is «não potáveis» or viscosity
≤ 1 mPa·s; the 1 % class is «potáveis» or viscosity > 1 mPa·s. -/
def airLimitsDisj (potable : Bool) (viscosityAbove1 : Bool) : List Rate :=
  (if !potable || !viscosityAbove1 then [500] else []) ++
  (if potable || viscosityAbove1 then [1000] else [])

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 5.3, read conjunctively: 0,5 % for
non-potable liquids of viscosity ≤ 1 mPa·s, 1 % for potable liquids of viscosity > 1 mPa·s. -/
def airLimitsConj (potable : Bool) (viscosityAbove1 : Bool) : List Rate :=
  (if !potable && !viscosityAbove1 then [500] else []) ++
  (if potable && viscosityAbove1 then [1000] else [])

/-- Finding that depends on the reading: if each «e de» lists two classes, a non-potable liquid with
viscosity above 1 mPa·s (and a potable one at or below it) falls in both, with different limits. No
defect if the 1 % is for every liquid outside the 0,5 % class read as two joint conditions. -/
theorem airLimit_overlap :
    airLimitsDisj false true = [500, 1000] ∧ airLimitsDisj true false = [500, 1000] := by decide

/-- Finding that depends on the reading: if each «e de» joins two conditions, the same liquids fall
in neither class. No defect under the third reading of the header. -/
theorem airLimit_conj_gap : airLimitsConj false true = [] ∧ airLimitsConj true false = [] := by decide

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 5.3 last paragraph: the admissible
variation is never below 1 % of QMM (`rate` in milli-%, volumes in the same unit; result × 10⁻⁵). -/
def airAdmissibleVariation (rate : Rate) (measured qmm : Nat) : Int :=
  max (rate * measured) (1000 * qmm)

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 5.5.3: the displayed price may
differ from unit price × quantity by at most the price of E_min, but the tolerance need not be below
the smallest monetary unit. -/
def fuelPriceTolerance (priceOfEmin smallestCoin : Cents) : Cents := max priceOfEmin smallestCoin

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 5.1: indications of several devices
differ by at most one scale division (the largest one if divisions differ); in self-service the
results must not differ at all. -/
def liquidIndicationsOk (selfService : Bool) (diff div1 div2 : Nat) : Bool :=
  if selfService then diff == 0 && div1 == div2 else diff ≤ max div1 div2

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.ºs 5.4.1, 5.4.3 and 5.5.1-5.5.2:
direct-sale systems must be interruptible and resettable to zero; a fuel dispenser may not be reset during a
measurement and may not start a new one until reset. -/
def fuelDispenserMayStart (indicatorAtZero : Bool) : Bool := indicatorAtZero

/-- Source: DL 45/2017 [decreto] art. 44 (vigor 1900-01-01). Anexo II IM-005 n.º 5.5.1: no reset to zero while a
measurement is in progress. -/
def fuelResetAllowed (measuring : Bool) : Bool := !measuring

end Law.Acts.DL_45_2017.P014
