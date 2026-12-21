import Law.Common

/-!
# DL 62/1979 (hospital staff working time and pay), batch 007

## Articles formalized (all in [corpo])
Art. 2 (n.ºs 1, 2), 3, 4, 5, 6, 7, 8, 9, 10, 13.

## Modelling choices and readings
* Pay multipliers are `Rate`s in milli-percent of the value of one hour of normal daytime work on a working day
  (100 % = `100000`); pay for one hour is `scaled hourValue rate` (units of 10⁻⁵ cent). How the hourly value is
  computed is not in this batch; it is a parameter.
* An hour is identified by its calendar day (`CalDay`) and starting hour `0..23`. Night (art. 5 n.º 2) is
  20:00–07:00, i.e. starting hours `≥ 20` or `< 7`. Hours after midnight are attributed to their own calendar day
  (the text does not say whether the 00:00–07:00 tail belongs to the night "de um dia" in which it began).
* Art. 5 applies to "dias úteis". Saturday is read as a dia útil for art. 5 (art. 6 singles out only Saturday after
  13:00 / 20:00), so Saturday 00:00–07:00 earns +50 % and Saturday 20:00–24:00 falls under the special art. 6 n.º 2
  (+100 %), which prevails over art. 5.
* Art. 6 n.º 1 "superior em 50 % à remuneração que caberia ... fora desses dias" is read against the weekday daytime
  value, giving 150 %; art. 6 n.º 2 is expressly against the weekday daytime value, giving 200 %.
* Art. 7: "dias de descanso semanal" are the worker's own rest days, an input flag independent of the calendar day.
  "Primeira hora" is the first hour of each overtime stint; each further hour of the stint is rated by its own
  slot (`overtimeStintRate`). Overtime hours in a week = hours worked beyond the normal weekly hours (n.º 2).
* Art. 7 n.º 7 cap: monthly overtime pay ≤ 1/3 of the remuneração principal, unless an exceptional case is justified
  and authorised; "salvo ... devidamente justificados e autorizados" requires both.
* Art. 8: ages are whole completed years; "idade superior a 50 anos" is `age > 50`, and "não tendo ainda atingido
  a idade fixada no n.º 2" in n.º 4 is `¬ age > 50`. "Um ano" (n.º 3) and "dois anos" (n.º 5) are counted in whole
  months (12 and 24).
* Art. 10: the call-in pay is the overtime rate for the same hour × 150 %; all overtime rates are even, so the
  product is exact (`callInRate_exact`).
* Art. 13 n.º 1: "dentro dos oito dias seguintes" = a rest day on calendar day 1..8 after the day worked.
* Judgment facts ("vantagem para o funcionamento", "necessidades imperiosas", "graves prejuízos", "manifesta
  necessidade", despachos and authorisations) are `Bool` inputs.

## Findings
* Art. 8 n.ºs 2 and 4: depends on the reading. n.º 4 lets staff who invoke health motives certified
  by a junta médica be dispensed from emergency work, if they are «não tendo ainda atingido a idade
  fixada no n.º 2». Staff over 50 are left with n.º 2, subject to «desde que daí não advenham graves
  prejuízos para o serviço» (with deferral up to one year, n.º 3).
  - n.º 4 is a regime of its own, without that condition: a 51-year-old with a certified illness
    cannot be dispensed at once where the service would suffer gravely, while a 50-year-old with the
    same illness can (`art8_older_sick_worse_off`).
  - n.º 4 waives only the age, and the condition of n.º 2 also applies to it: neither of the two can
    be dispensed at once. No defect. No theorem encodes this reading.

## Notes (not findings)
* Normal Sunday/holiday night work (200 %, art. 6 n.º 2) pays more than the first hour of weekday night overtime
  (175 %, art. 7 n.º 4); different slots, so this is not an inconsistency. Within the same slot overtime always
  pays more than normal work (`overtime_exceeds_normal`).
* Art. 6 n.º 2 (+100 %) equals the additive combination of the night (+50 %) and weekend (+50 %) premiums.

## Left out
Art. 2 n.º 3 (future revision by another diploma); art. 4 n.º 1 (competence to set daily schedules);
art. 2 n.º 4 and n.º 5 are permissions with no decidable condition (sectors where work may be done; shifts allowed),
encoded only as the `shiftOrganised` input used by art. 13 n.º 2.
-/

namespace Law.Acts.DL_62_1979.P007

open Law

/-! ## Art. 2 and 3: normal weekly hours -/

/-- Career status of a hospital worker for art. 2 n.º 2. -/
inductive Career where
  /-- already integrated in a career established by law (a) -/
  | integrated
  /-- not integrated; the 40, 42 or 45 hours approved for that staff type and hospital at the date of the act (b) -/
  | notIntegrated (approved : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 62/1979 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Normal weekly hours of the full-time regime;
`none` when the approved value for non-integrated staff is not one of 40, 42, 45. -/
def fullTimeWeeklyHours : Career → Option Nat
  | .integrated => some 36
  | .notIntegrated h => if h = 40 ∨ h = 42 ∨ h = 45 then some h else none

/-- Source: DL 62/1979 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Full time is the rule unless the law expressly
provides otherwise. -/
def worksFullTime (lawProvidesOtherRegime : Bool) : Bool := !lawProvidesOtherRegime

/-- Medical / nursing / other staff. -/
inductive Staff where
  | medical | nursing | other
  deriving DecidableEq, Repr

/-- Source: DL 62/1979 [corpo] art. 3 (vigor 1900-01-01). The 45-hour weekly regime may be set for medical and
nursing staff when it benefits the services, by case-by-case despacho of the director-geral dos Hospitais. -/
def regime45Allowed (s : Staff) (advantageForServices despachoCaseByCase : Bool) : Bool :=
  (s == .medical || s == .nursing) && advantageForServices && despachoCaseByCase

/-- Source: DL 62/1979 [corpo] art. 3 (vigor 1900-01-01). Weekly hours with the optional 45-hour regime. -/
def weeklyHours (c : Career) (s : Staff) (advantage despacho : Bool) : Option Nat :=
  if regime45Allowed s advantage despacho then some 45 else fullTimeWeeklyHours c

/-- Under art. 2 every full-time weekly figure lies between 36 and 45 hours. -/
theorem fullTime_bounds (c : Career) (h : Nat) (hc : fullTimeWeeklyHours c = some h) : 36 ≤ h ∧ h ≤ 45 := by
  cases c with
  | integrated => simp [fullTimeWeeklyHours] at hc; omega
  | notIntegrated a =>
    simp only [fullTimeWeeklyHours] at hc
    split at hc <;> simp_all <;> omega

/-! ## Art. 4: daily periods of medical staff -/

/-- Source: DL 62/1979 [corpo] art. 4 n.ºs 2, 3 (vigor 1900-01-01). Medical daily work (minutes per period) must be
split into two periods each of 2 to 4 consecutive hours, unless the work is in emergency, surgery or another
activity where those limits are inconvenient. -/
def medicalDayValid (periods : List Nat) (exceptionActivity : Bool) : Bool :=
  exceptionActivity ||
    (periods.length == 2 && periods.all (fun p => 120 ≤ p && p ≤ 240))

/-- Source: DL 62/1979 [corpo] art. 4 n.º 4 (vigor 1900-01-01). The n.º 3 exception may not be granted as a
permanent schedule. -/
def exceptionGrantValid (permanentSchedule : Bool) : Bool := !permanentSchedule

/-- Without the exception, a medical working day under art. 4 n.º 2 is 4 to 8 hours long. -/
theorem medicalDay_length (a b : Nat) (h : medicalDayValid [a, b] false = true) :
    240 ≤ a + b ∧ a + b ≤ 480 := by
  simp [medicalDayValid] at h; omega

/-! ## Art. 5 and 6: normal work premiums -/

/-- Calendar day kind. -/
inductive CalDay where
  | weekday | saturday | sunday | holiday
  deriving DecidableEq, Repr

/-- Source: DL 62/1979 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Night work: from 20:00 to 07:00 (by starting hour). -/
def isNight (h : Nat) : Bool := h ≥ 20 || h < 7

/-- Saturday after 13:00, Sunday or holiday (art. 6 n.º 1 daytime limb). -/
def weekendDay (c : CalDay) (h : Nat) : Bool :=
  c == .sunday || c == .holiday || (c == .saturday && h ≥ 13)

/-- Saturday after 20:00, Sunday or holiday (art. 6 n.º 2 night limb). -/
def weekendNight (c : CalDay) (h : Nat) : Bool :=
  c == .sunday || c == .holiday || (c == .saturday && h ≥ 20)

/-- Source: DL 62/1979 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Normal night work on working days: +50 %.
Source: DL 62/1979 [corpo] art. 6 n.ºs 1, 2 (vigor 1900-01-01). Normal day work on Saturday after 13:00, Sunday,
holiday: +50 %; normal night work on Saturday after 20:00, Sunday, holiday: +100 % over weekday daytime work. -/
def normalRate (c : CalDay) (h : Nat) : Rate :=
  if isNight h then
    if weekendNight c h then 200000 else 150000
  else
    if weekendDay c h then 150000 else 100000

/-- Pay for one normal hour (units of 10⁻⁵ cent). -/
def normalHourPay (hourValue : Cents) (c : CalDay) (h : Nat) : Int := scaled hourValue (normalRate c h)

/-- Normal-hour multipliers stay between 100 % and 200 %. -/
theorem normalRate_bounds : ∀ c : CalDay, ∀ h : Fin 24,
    100000 ≤ normalRate c h.val ∧ normalRate c h.val ≤ 200000 := by
  intro c; cases c <;> decide

/-! ## Art. 7: overtime -/

/-- Source: DL 62/1979 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Overtime may be authorised for imperious service
needs by despacho of the district health administration. -/
def overtimeAuthorised (imperiousNeed despacho : Bool) : Bool := imperiousNeed && despacho

/-- Source: DL 62/1979 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Overtime hours: hours beyond the normal weekly
hours the worker is bound to. -/
def overtimeHours (normalWeekly worked : Nat) : Nat := worked - normalWeekly

/-- Source: DL 62/1979 [corpo] art. 7 n.ºs 3, 4, 5, 6 (vigor 1900-01-01). Overtime multiplier over the normal
weekday daytime hourly value: weekday day 125 %/150 %, weekday night 175 %/200 %, Saturday after 13:00 / Sunday /
holiday / rest day by day 175 %/200 %, Saturday after 20:00 / Sunday / holiday / rest day by night 225 %/250 %
(first hour / following hours). -/
def overtimeRate (c : CalDay) (h : Nat) (restDay first : Bool) : Rate :=
  if isNight h then
    if restDay || weekendNight c h then (if first then 225000 else 250000)
    else (if first then 175000 else 200000)
  else
    if restDay || weekendDay c h then (if first then 175000 else 200000)
    else (if first then 125000 else 150000)

/-- One hour of an overtime stint: calendar day, starting hour, worker's rest day. -/
structure Hour where
  c : CalDay
  h : Nat
  restDay : Bool

/-- Source: DL 62/1979 [corpo] art. 7 n.ºs 3, 4, 5, 6 (vigor 1900-01-01). Multipliers for a stint of consecutive
overtime hours: the first hour at the first-hour rate of its slot, the rest at the following-hours rate. -/
def overtimeStintRates : List Hour → List Rate
  | [] => []
  | x :: xs => overtimeRate x.c x.h x.restDay true :: xs.map (fun y => overtimeRate y.c y.h y.restDay false)

/-- Pay for an overtime stint (units of 10⁻⁵ cent). -/
def overtimeStintPay (hourValue : Cents) (hs : List Hour) : Int :=
  ((overtimeStintRates hs).map (scaled hourValue)).foldl (· + ·) 0

/-- Source: DL 62/1979 [corpo] art. 7 n.º 7 (vigor 1900-01-01). Monthly overtime pay may not exceed one third of
the main remuneration, save exceptional cases duly justified and authorised. `overtimePay` in 10⁻⁵ cent, `mainPay`
in cents. -/
def monthlyOvertimeAllowed (overtimePay : Int) (mainPay : Cents) (exceptionalJustified authorised : Bool) : Bool :=
  decide (3 * overtimePay ≤ mainPay * 100000) || (exceptionalJustified && authorised)

/-- In every slot, overtime (first or later hour) pays strictly more than normal work in the same slot. -/
theorem overtime_exceeds_normal : ∀ c : CalDay, ∀ h : Fin 24, ∀ rest first : Bool,
    normalRate c h.val < overtimeRate c h.val rest first := by
  intro c; cases c <;> decide

/-- The following-hours rate always exceeds the first-hour rate by exactly 25 points. -/
theorem overtime_following_step : ∀ c : CalDay, ∀ h : Fin 24, ∀ rest : Bool,
    overtimeRate c h.val rest false = overtimeRate c h.val rest true + 25000 := by
  intro c; cases c <;> decide

/-! ## Art. 8: emergency services -/

/-- Inputs for a request of dispensation from emergency services. -/
structure UrgencyCase where
  age : Nat
  requested : Bool
  gravePrejudice : Bool
  healthCertifiedByJunta : Bool

/-- Source: DL 62/1979 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Staff over 50 may be dispensed on request when no
grave prejudice to the service follows. -/
def ageDispensable (u : UrgencyCase) : Bool := decide (u.age > 50) && u.requested && !u.gravePrejudice

/-- Source: DL 62/1979 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Staff not yet at the n.º 2 age who invoke health
motives certified by a junta médica may be dispensed, temporarily or permanently. -/
def healthDispensable (u : UrgencyCase) : Bool := !decide (u.age > 50) && u.healthCertifiedByJunta

/-- Source: DL 62/1979 [corpo] art. 8 n.ºs 1, 2, 4 (vigor 1900-01-01). May be dispensed now from emergency work
(otherwise bound to it when necessary, n.º 1). -/
def dispensableNow (u : UrgencyCase) : Bool := ageDispensable u || healthDispensable u

/-- Source: DL 62/1979 [corpo] art. 8 n.º 3 (vigor 1900-01-01). A n.º 2 request refused for grave prejudice must
be granted within at most one year (12 months) of the request. -/
def deferredGrantOnTime (u : UrgencyCase) (monthsAfterRequest : Nat) : Bool :=
  !(decide (u.age > 50) && u.requested && u.gravePrejudice) || decide (monthsAfterRequest ≤ 12)

/-- Finding that depends on the reading: if n.º 4 does not carry the condition of n.º 2, an over-50
worker with a junta-certified illness cannot be dispensed at once when the service would suffer
gravely, while a 50-year-old with the same illness can. If n.º 4 waives only the age, there is no
defect. -/
theorem art8_older_sick_worse_off :
    dispensableNow ⟨50, true, true, true⟩ = true ∧ dispensableNow ⟨51, true, true, true⟩ = false := by decide

/-- Source: DL 62/1979 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Nursing staff may request a transfer out of
emergency after two consecutive years (24 months) there. -/
def nurseMayRequestTransfer (s : Staff) (consecutiveMonthsInUrgency : Nat) : Bool :=
  s == .nursing && decide (24 ≤ consecutiveMonthsInUrgency)

/-- Source: DL 62/1979 [corpo] art. 8 n.º 5 (vigor 1900-01-01). A transferred nurse can be required to return to
emergency only after a new two-year period (24 months). -/
def nurseMayBeRequiredToReturn (monthsSinceTransfer : Nat) : Bool := decide (24 ≤ monthsSinceTransfer)

/-! ## Art. 9 and 10: on-call and call-in -/

/-- Source: DL 62/1979 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The on-call regime (prevenção) may be authorised
for emergency services in manifest need due to understaffing, by case-by-case despacho on a reasoned proposal. -/
def preventionAuthorised (manifestNeedUnderstaffing reasonedProposal despachoCaseByCase : Bool) : Bool :=
  manifestNeedUnderstaffing && reasonedProposal && despachoCaseByCase

/-- Source: DL 62/1979 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Work on call is paid at 50 % of the amount due
for the same time in the same periods under permanent physical presence. -/
def preventionPay (presencePay : Int) : Int := presencePay / 2

/-- Source: DL 62/1979 [corpo] art. 10 n.º 2 (vigor 1900-01-01). A hospital doctor called in (n.º 1) is paid as
for the same time of overtime plus 50 %. -/
def callInRate (overtime : Rate) : Rate := overtime * 3 / 2

/-- The +50 % on every overtime rate is exact in milli-percent. -/
theorem callInRate_exact : ∀ c : CalDay, ∀ h : Fin 24, ∀ rest first : Bool,
    (overtimeRate c h.val rest first * 3) % 2 = 0 := by
  intro c; cases c <;> decide

/-- Call-in multipliers range from 187.5 % to 375 % of the normal daytime hour. -/
theorem callIn_bounds : ∀ c : CalDay, ∀ h : Fin 24, ∀ rest first : Bool,
    187500 ≤ callInRate (overtimeRate c h.val rest first) ∧
      callInRate (overtimeRate c h.val rest first) ≤ 375000 := by
  intro c; cases c <;> decide

/-! ## Art. 13: compensatory rest -/

/-- Source: DL 62/1979 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Work on a Sunday, holiday or weekly rest day
gives one rest day within the eight following days. -/
def compensatoryRestOnTime (worked rest : Date) : Bool :=
  decide (worked.toDays < rest.toDays) && decide (rest.toDays ≤ worked.toDays + 8)

/-- Source: DL 62/1979 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Whether a day worked gives the rest day. -/
def entitledToRestDay (c : CalDay) (restDay : Bool) : Bool := c == .sunday || c == .holiday || restDay

/-- Source: DL 62/1979 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Where work is not organised in shifts, the morning
after each night period is off (the weekly normal hours must still be completed). -/
def morningOffAfterNight (shiftOrganised workedNight : Bool) : Bool := !shiftOrganised && workedNight

end Law.Acts.DL_62_1979.P007
