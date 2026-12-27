import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1991: DLR 38/2023/M (técnico auxiliar de saúde, Madeira: automatic transition),
# DL 637/74 (requisição civil), DL 311/82 (leasing companies: depreciation, stamp duty),
# DL 368-A/83 (burnt woodland: coimas), DL 57-B/84 (meal subsidy of teachers), DL 150/88 (ship
# acquisition and registration deadlines), DL 383/89 (product liability), DL 312/90 (provisional
# registrations after a calamity), DL 190/91 (school psychologists), DL 330/93 (manual handling of
# loads), DL 292/95 (multidisciplinary teams for urban plans)

## Articles formalized
* DLR 38/2023/M [decreto] art. 17 n.ºs 1–4: the two routes of automatic integration (n.º 1: ≥ 1 600 h of SESARAM
  training or a recognised title with the annex III content, plus one year of effective experience; n.º 2: ≥ 3 years
  in the art. 8 functions, with written favourable opinion, written confirmation and homologation) and the
  repositioning rule on the annex I table.
* DL 637/74 [corpo] art. 7 n.ºs 1 and 3 (who may be requisitioned; the service does not count as military service).
* DL 311/82 [corpo] art. 1 (depreciation rate up to double for the listed classes of leased assets; n.º 4 gain on
  transfer of real estate), art. 9 (stamp duty on incorporation at 50 %).
* DL 368-A/83 [corpo] art. 8 (coima frames for seller, buyer, and the ×5 for individual entrepreneurs and companies
  in self-supply), art. 10 (accessory seizure always applies).
* DL 57-B/84 [corpo] art. 3 (meal subsidy of teachers: full, incomplete, incomplete night schedules; n.º 4 exclusions).
* DL 150/88 [corpo] art. 4 (5 business days), art. 6 (5 days), art. 7 n.ºs 4–5 (definitive registration within six
  months of the provisional one, extendable), art. 8 (5 days), art. 12 (entry into force 30 days after publication).
* DL 383/89 [corpo] art. 2 n.º 2 b) (supplier treated as producer unless it names the producer/importer/previous
  supplier within three months), art. 11 (3-year prescription), art. 12 (10-year caducidade, unless an action is
  pending).
* DL 312/90 [corpo] art. 2 (provisional registration: 18 months, renewable), art. 14 (arts. 3–11 in force 60 days
  after publication).
* DL 190/91 [corpo] art. 8 n.ºs 3–4 (one psychologist per 500 pupils; at least one in non-grouped schools under 500),
  art. 14 n.ºs 4 and 7 (vacancies matching the ratio; the career within six months of Lei 54/2025).
* DL 330/93 [corpo] art. 5 n.º 1 a) (load too heavy: > 30 kg occasional, > 20 kg frequent).
* DL 292/95 [corpo] art. 2 n.ºs 2–4 and 7 (minimum composition, 3 years of experience, dispensation of the
  landscape architect, multi-qualified members).

## Modelling choices and readings
* Money in DL 368-A/83 is in escudos (`Int`), as in the text. Business-day periods take an index in a business-day
  calendar supplied by the caller; calendar-day periods use `Date.addDays`, trigger day not counted; months and years
  use `addMonths` (day clamped to the end of the month).
* DL 150/88 arts. 6, 7 n.ºs 4–5 and 8 and DL 383/1989 art. 2 n.º 2 b): the last day to communicate,
  register or answer (also a granted extension) passes from a Sunday or holiday (Código Civil, arts.
  279 e) and 296, `passaFim`). The supplier is a producer only after that day (`emFalta`).
* DL 383/1989 art. 12: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The other reading: the application may be filed
  during the judicial holidays, so they are not equated to Sundays.
* DL 383/1989 art. 11: the end of the three years of the prescription passes from a Sunday or
  holiday (same articles); the article does not speak of a court. Other readings: a prescription is
  a duration, and its end does not pass; or the judicial holidays move it too.
* Publication dates (1988-04-28, 1990-10-02) are those shown in the DB header of each act.
* DLR 38/2023/M art. 17 n.ºs 3–4: annex I is not in the DB text, so the table is a parameter (ascending list of
  amounts). Reading A (`repositionA`): n.º 4 applies also to the position "automaticamente criada" of n.º 3, whose
  amount is by construction identical to the base pay, so every worker goes to the first table amount strictly above
  the base pay. Reading B (`repositionB`): n.º 4 applies only to an existing table position with that amount; a worker
  without identity stays at the created position. The readings differ exactly when the base pay is between two table
  amounts (`readings_differ`), and under B a worker paid at a table amount overtakes a worker paid slightly more
  (`readingB_inversion`). If the base pay is at or above the top of the table, n.º 4 has no "posição imediatamente
  seguinte" (`no_next_at_top`): the worker is left at the created position.
* DL 637/74 art. 7 n.º 1 «maiores de 18 anos» is read as having completed 18 (age ≥ 18).
* DL 311/82 art. 1 n.º 1: «exceder até 100 %» = at most twice the portaria rate; rates in milli-percent.
* DL 368-A/83 art. 8 b) says «referidos no número anterior» for what are alíneas: read as alínea a). The buyer's
  maximum is twice the seller's capped maximum (so its ceiling is 20 000 000$00).
* DL 57-B/84 art. 3 n.º 2 b) «período total mínimo diário de 4 horas» is `≥ 4` hours (minutes in the model).
* DL 190/91 art. 8 n.º 3: the ratio is computed as `ceil(pupils / 500)` (`ratioCeil`) or `pupils / 500` floored
  (`ratioFloor`); «tem em conta» makes it an orientation, so both are given.

## Findings
* DL 368-A/83 art. 8 a) (depends on the reading): the frame runs «entre o mínimo de 50000$00 e o
  máximo correspondente ao dobro do valor da mata».
  - If the maximum is twice the value of the woodland in every case, for a mata worth less than
    25 000$00 it is below the minimum, for every arguido (b) and c) scale both ends by the same
    factor), so there is no admissible coima (`frame_empty_for_cheap_mata`). This supposes that the
    «valor da mata» is that of the woodland (or wood) concerned, which can be that low. Art. 9
    removes the general limits of DL 433/82 art. 17, so no general rule repairs the frame. `frame`
    encodes this reading.
  - If the minimum of 50 000$00 is due even when twice the value falls below it, there is always a
    coima to apply and the defect disappears. No definition encodes this reading.

## Notes (not findings)
* DLR 38/2023/M art. 17 n.ºs 5–6 only keep other regimes (DLR 12/2020/M art. 12, DL 84-F/2022 art. 11): references,
  not encoded.
* DL 190/91 art. 14: the DB text has two paragraphs numbered «5» (the second, on coordinators, is the old transitional
  text left between n.ºs 6 and 7): a DB/consolidation artefact.
* DL 190/91 art. 8 n.º 4 guarantees a psychologist only to «escolas não agrupadas» under 500 pupils; under the floor
  reading an agrupamento under 500 gets none from n.º 3 (`agrupamento_floor_gap`). «tem em conta» and n.º 5 leave room,
  so this is noted, not claimed.
* DL 150/88 arts. 4 and 6: the same acquisition contract must be reported within 5 business days to the
  Inspecção-Geral de Navios and within 5 (calendar) days to the Direcção-Geral da Marinha de Comércio.

## Left out
* DL 637/74 art. 7 n.º 2, DL 330/93 art. 5 n.ºs 2–3 and the other a)/b) factors: judgement criteria, kept as `Bool`.
-/

namespace Law.Acts.Varios.P1991
open Law
open Law.Prazos (ateFimEmJuizo emFalta passaFim)

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DLR 38/2023/M art. 17 -/

/-- Facts about an assistente operacional relevant to the automatic transition. -/
structure Worker where
  atSESARAM : Bool
  sesaramTrainingHours : Nat
  /-- other specific training conferring a professional title recognised by ANQEP with the annex III content -/
  recognisedTitleAnnexIII : Bool
  /-- years of effective experience in the functions described in the diploma -/
  yearsExperience : Nat
  /-- years exercising the art. 8 functions with effective service -/
  yearsArt8Functions : Nat
  writtenFavourableOpinionSuperior : Bool
  writtenConfirmationNursingDirection : Bool
  homologatedByBoard : Bool

/-- Source: DLR 38/2023/M [decreto] art. 17 n.º 1 (vigor 1900-01-01). Route 1: ≥ 1 600 h SESARAM training or recognised title, plus ≥ 1 year experience. -/
def route1 (w : Worker) : Bool :=
  w.atSESARAM && (decide (1600 ≤ w.sesaramTrainingHours) || w.recognisedTitleAnnexIII)
    && decide (1 ≤ w.yearsExperience)

/-- Source: DLR 38/2023/M [decreto] art. 17 n.º 2 (vigor 1900-01-01). Route 2: ≥ 3 years in art. 8 functions, written opinion, confirmation and homologation. -/
def route2 (w : Worker) : Bool :=
  w.atSESARAM && decide (3 ≤ w.yearsArt8Functions) && w.writtenFavourableOpinionSuperior
    && w.writtenConfirmationNursingDirection && w.homologatedByBoard

/-- Source: DLR 38/2023/M [decreto] art. 17 n.ºs 1–2 (vigor 1900-01-01). Automatically integrated in the técnico auxiliar de saúde career. -/
def integrated (w : Worker) : Bool := route1 w || route2 w

/-- Route 2 needs no training at all, but needs three years and three written acts. -/
theorem route2_without_training (w : Worker) (h : route2 w = true) :
    integrated w = true := by simp [integrated, h]

/-- First table amount strictly above `x` (if any). -/
def nextAbove (table : List Cents) (x : Cents) : Option Cents := table.find? (fun a => decide (x < a))

/-- Source: DLR 38/2023/M [decreto] art. 17 n.ºs 3–4 (vigor 1900-01-01). Reading A: n.º 4 also applies to the created position; result is the first table amount above the base pay, or the base pay itself (created position) if none exists. -/
def repositionA (table : List Cents) (base : Cents) : Cents :=
  (nextAbove table base).getD base

/-- Source: DLR 38/2023/M [decreto] art. 17 n.ºs 3–4 (vigor 1900-01-01). Reading B: n.º 4 only on an exact table match; otherwise the first table amount if the base is below it, else a created position equal to the base pay. -/
def repositionB (table : List Cents) (base : Cents) : Cents :=
  match table with
  | [] => base
  | first :: _ =>
    if base < first then first
    else if table.contains base then (nextAbove table base).getD base
    else base

def exTable : List Cents := [80000, 90000, 100000]

/-- The readings differ for a base pay between two table amounts. -/
theorem readings_differ : repositionA exTable 85000 = 90000 ∧ repositionB exTable 85000 = 85000 := by decide

/-- Under reading B, a worker on 800 € ends above one on 801 € (order inversion). -/
theorem readingB_inversion :
    repositionB exTable 80000 = 90000 ∧ repositionB exTable 80100 = 80100 := by decide

/-- At or above the top of the table there is no next position: no raise under either reading. -/
theorem no_next_at_top : repositionA exTable 100000 = 100000 ∧ repositionB exTable 100000 = 100000 := by decide

/-- Reading A never lowers pay. -/
theorem repositionA_ge (table : List Cents) (base : Cents) : base ≤ repositionA table base := by
  unfold repositionA nextAbove
  cases h : table.find? (fun a => decide (base < a)) with
  | none => simp
  | some a =>
    have := List.find?_some h
    simp at this
    simp only [Option.getD_some]; unfold Cents at *; omega

/-! ## DL 637/74 art. 7 -/

/-- Source: DL 637/1974 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Persons over 18 may be requisitioned, whatever their military status. -/
def requisitionable (age : Nat) (_exemptFromMilitary : Bool) : Bool := decide (18 ≤ age)

/-- Source: DL 637/1974 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Requisition service never counts as effective military service. -/
def countsAsMilitaryService (_monthsRequisitioned : Nat) : Nat := 0

/-! ## DL 311/82 arts. 1 and 9 -/

inductive LeasedAsset | equipment | industrialBuilding | industrialComplexBuilding | hotelBuilding | other
  deriving DecidableEq

/-- Source: DL 311/1982 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Maximum deductible depreciation rate: up to double the portaria rate for the listed classes. -/
def maxDepreciationRate (a : LeasedAsset) (portariaRate : Rate) : Rate :=
  if a = .other then portariaRate else 2 * portariaRate

/-- Source: DL 311/1982 [corpo] art. 1 n.º 4 (vigor 1900-01-01). Gain taxable in the lessee on transfer of real estate: net value (with the n.º 1 depreciation) minus transfer value, if positive. -/
def transferGain (netValueFiscal transferValue : Cents) : Cents :=
  if transferValue < netValueFiscal then netValueFiscal - transferValue else 0

/-- Source: DL 311/1982 [corpo] art. 1 n.º 4 (vigor 1900-01-01). The gain is added to the transfer value as base for later depreciation under n.º 3. -/
def depreciableBaseAfterTransfer (netValueFiscal transferValue : Cents) : Cents :=
  transferValue + transferGain netValueFiscal transferValue

/-- The depreciable base after transfer is never below the fiscal net value. -/
theorem base_after_transfer_ge_net (n t : Cents) : n ≤ depreciableBaseAfterTransfer n t := by
  unfold depreciableBaseAfterTransfer transferGain; unfold Cents at *; split <;> omega

/-- Source: DL 311/1982 [corpo] art. 9 (vigor 1900-01-01). Stamp duty rate on incorporation of a leasing company, reduced to 50 %. -/
def stampRateIncorporation (generalRate : Rate) : Rate := generalRate / 2

/-! ## DL 368-A/83 arts. 8 and 10 -/

abbrev Escudos := Int

inductive Party | seller | buyer deriving DecidableEq

structure Frame where
  min : Escudos
  max : Escudos

/-- Source: DL 368-A/1983 [corpo] art. 8 (vigor 1986-01-07). Coima frame: seller 50 000$ to min(2 × value, 10 000 000$); buyer double; ×5 for individual entrepreneurs or companies in self-supply. -/
def frame (p : Party) (valorMata : Escudos) (selfSupplyOrSoleTrader : Bool) : Frame :=
  let f1 : Escudos := (if p = .buyer then 2 else 1)
  let f2 : Escudos := (if selfSupplyOrSoleTrader then 5 else 1)
  ⟨50000 * f1 * f2, min (2 * valorMata) 10000000 * f1 * f2⟩

/-- Source: DL 368-A/1983 [corpo] art. 10 (vigor 1986-01-07). Seizure and loss of the wood is always added to an art. 8 coima. -/
def seizureApplies (art8Offence : Bool) : Bool := art8Offence

/-- Finding (depends on the reading): if the maximum is twice the value in every case, for a mata
worth under 25 000$00 it is below the minimum, for every arguido. If the minimum is due even then,
the frame is not empty. -/
theorem frame_empty_for_cheap_mata (p : Party) (s : Bool) (v : Escudos) (h0 : 0 ≤ v) (h : v < 25000) :
    (frame p v s).max < (frame p v s).min := by
  unfold frame; unfold Escudos at *
  have hm : min (2 * v) 10000000 = 2 * v := by omega
  simp only [hm]
  cases p <;> cases s <;> simp <;> omega

/-- Ceiling of the whole scheme: 100 000 000$00 (buyer, ×5). -/
theorem frame_max_bound (p : Party) (s : Bool) (v : Escudos) : (frame p v s).max ≤ 100000000 := by
  unfold frame; unfold Escudos at *
  have : min (2 * v) 10000000 ≤ 10000000 := by omega
  cases p <;> cases s <;> simp <;> omega

/-! ## DL 57-B/84 art. 3 -/

inductive Schedule | complete | incomplete | incompleteNight deriving DecidableEq

/-- Source: DL 57-B/1984 [corpo] art. 3 (vigor 1900-01-01). Meal subsidy of teachers; n.º 4 applies the art. 2 n.º 2 absence exclusions. -/
def mealSubsidy (s : Schedule) (twoDailyPeriods : Bool) (dailyMinutes : Nat) (excludedAbsence : Bool) : Bool :=
  !excludedAbsence &&
  match s with
  | .complete => true
  | .incomplete => twoDailyPeriods && decide (240 ≤ dailyMinutes)
  | .incompleteNight => (twoDailyPeriods && decide (240 ≤ dailyMinutes)) || decide (240 ≤ dailyMinutes)

/-- An incomplete night schedule needs only the 4 hours; a day one also needs two periods. -/
theorem night_needs_only_four_hours :
    mealSubsidy .incompleteNight false 240 false = true ∧ mealSubsidy .incomplete false 240 false = false := by
  decide

/-! ## DL 150/88 -/

/-- Source: DL 150/1988 [corpo] art. 4 (vigor 1900-01-01). Communication to the IGN within 5 business days of the contract (business-day index). -/
def art4Deadline (contractBD : Nat) : Nat := contractBD + 5

/-- Source: DL 150/1988 [corpo] art. 6 (vigor 1900-01-01). Communication to the DGMC within 5 days
of the project approval or of the transfer contract, the end passed from a Sunday or holiday. -/
def art6Deadline (trigger : Date) : Date := passaFim (trigger.addDays 5)

/-- Source: DL 150/1988 [corpo] art. 7 n.ºs 4–5 (vigor 1995-07-29). Definitive registration within 6
months of the provisional consular one, unless an extension is authorised; the end passes from a
Sunday or holiday. -/
def definitiveRegistrationInTime (provisional done : Date) (extendedUntil : Option Date) : Bool :=
  match extendedUntil with
  | some e => decide (done ≤ passaFim e)
  | none => decide (done ≤ passaFim (addMonths provisional 6))

/-- The six months from 8 September 2025 end on Sunday, 8 March 2026. -/
example : definitiveRegistrationInTime ⟨2025, 9, 8⟩ ⟨2026, 3, 9⟩ none = true := by
  decide +kernel

/-- Source: DL 150/1988 [corpo] art. 8 (vigor 1900-01-01). Registering entities report each
registration within 5 days of it, the end passed from a Sunday or holiday. -/
def art8Deadline (registration : Date) : Date := passaFim (registration.addDays 5)

/-- Five days from 3 March 2026 end on Sunday the 8th. -/
example : art6Deadline ⟨2026, 3, 3⟩ = ⟨2026, 3, 9⟩ ∧ art8Deadline ⟨2026, 3, 3⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

/-- Source: DL 150/1988 [corpo] art. 12 (vigor 1900-01-01). Entry into force 30 days after publication (1988-04-28). -/
def dl150_88_inForce : Date := (⟨1988, 4, 28⟩ : Date).addDays 30

example : dl150_88_inForce = ⟨1988, 5, 28⟩ := by decide

/-! ## DL 383/89 -/

/-- Source: DL 383/1989 [corpo] art. 2 n.º 2 b) (vigor 1900-01-01). An anonymous supplier is a
producer once the last day of the 3 months from written notice (passed from a Sunday or holiday) is
over without it having named the producer, importer or previous supplier in writing. -/
def supplierIsProducer (producerOrImporterIdentified : Bool) (notified hoje : Date)
    (answer : Option Date) : Bool :=
  !producerOrImporterIdentified && emFalta (passaFim (addMonths notified 3)) hoje answer

/-- Notified on 8 December 2025: the three months end on Sunday, 8 March 2026, and the last day is
the 9th. An answer of the 9th is in time; one of the 10th is not. -/
example : [9, 10].map (fun d => supplierIsProducer false ⟨2025, 12, 8⟩ ⟨2026, 3, 11⟩
    (some ⟨2026, 3, d⟩)) = [false, true] := by
  decide +kernel

/-- With no answer the supplier is not yet a producer on the last day, and is from the next. -/
example : [9, 10].map (fun d => supplierIsProducer false ⟨2025, 12, 8⟩ ⟨2026, 3, d⟩ none) =
    [false, true] := by
  decide +kernel

/-- Prescription 3 years from knowledge of damage, defect and producer; the end passes from a Sunday
or holiday.

Source: DL 383/1989 [corpo] art. 11 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def prescribed (knowledge today : Date) : Bool := decide (passaFim (addMonths knowledge 36) < today)

/-- Known on 9 March 2022: the three years end on Sunday, 9 March 2025. -/
example : [10, 11].map (fun d => prescribed ⟨2022, 3, 9⟩ ⟨2025, 3, d⟩) = [false, true] := by
  decide +kernel

/-- Source: DL 383/1989 [corpo] art. 12 (vigor 1900-01-01). Caducidade 10 years after circulation, unless an action of the injured party is pending. -/
def lapsed (circulation today : Date) (actionPending : Bool) : Bool :=
  !actionPending && !ateFimEmJuizo (addMonths circulation 120) today

/-- The ten years end on Sunday, 3 August 2025, in the judicial holidays: the last day to sue is
1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (lapsed ⟨2015, 8, 3⟩ · false) = [false, true] := by
  decide +kernel

/-- Source: DL 383/1989 [corpo] arts. 11–12 (vigor 1900-01-01). The right can still be exercised. -/
def claimAlive (circulation knowledge today : Date) (actionPending : Bool) : Bool :=
  !prescribed knowledge today && !lapsed circulation today actionPending

/-- Late knowledge does not help: once the 10 years after circulation have ended (here on 4 January
2010, after the judicial holidays) the claim is dead even if knowledge is recent. -/
theorem late_knowledge_lapsed :
    claimAlive ⟨2000, 1, 1⟩ ⟨2009, 12, 1⟩ ⟨2010, 1, 5⟩ false = false := by decide +kernel

/-! ## DL 312/90 -/

/-- Source: DL 312/1990 [corpo] art. 2 (vigor 1900-01-01). End of a provisional registration: 18 months, plus 18 for each renewal. -/
def provisionalEnd (registered : Date) (renewals : Nat) : Date := addMonths registered (18 * (renewals + 1))

/-- Source: DL 312/1990 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Renewal requires a request and the persistence of the reason. -/
def renewable (requested reasonPersists : Bool) : Bool := requested && reasonPersists

/-- Source: DL 312/1990 [corpo] art. 14 (vigor 1900-01-01). Arts. 3–11 in force 60 days after publication (1990-10-02). -/
def dl312_90_arts3to11InForce : Date := (⟨1990, 10, 2⟩ : Date).addDays 60

example : dl312_90_arts3to11InForce = ⟨1990, 12, 1⟩ := by decide

/-! ## DL 190/91 -/

/-- Source: DL 190/1991 [corpo] art. 8 n.º 3 (vigor 2025-04-11). One psychologist per 500 pupils, rounded up. -/
def ratioCeil (pupils : Nat) : Nat := (pupils + 499) / 500

/-- Source: DL 190/1991 [corpo] art. 8 n.º 3 (vigor 2025-04-11). One psychologist per 500 pupils, rounded down. -/
def ratioFloor (pupils : Nat) : Nat := pupils / 500

/-- Source: DL 190/1991 [corpo] art. 8 n.ºs 3–4 (vigor 2025-04-11). Minimum psychologists: ratio, and at least one in a non-grouped school under 500 pupils. -/
def minPsychologists (ceilReading nonGrouped : Bool) (pupils : Nat) : Nat :=
  let r := if ceilReading then ratioCeil pupils else ratioFloor pupils
  if nonGrouped && pupils < 500 then max 1 r else r

/-- Source: DL 190/1991 [corpo] art. 14 n.º 4 (vigor 2025-04-11). Vacancies created correspond to the art. 8 n.º 3 ratio. -/
def vacancies (ceilReading : Bool) (pupils : Nat) : Nat :=
  if ceilReading then ratioCeil pupils else ratioFloor pupils

/-- Source: DL 190/1991 [corpo] art. 14 n.º 7 (vigor 2025-04-11). Deadline to approve the special career: 6 months after Lei 54/2025 (10 April 2025). -/
def careerDeadline : Date := addMonths ⟨2025, 4, 10⟩ 6

example : careerDeadline = ⟨2025, 10, 10⟩ := by decide

/-- Under the floor reading, an agrupamento under 500 pupils gets no psychologist from n.ºs 3–4. -/
theorem agrupamento_floor_gap : minPsychologists false false 499 = 0 ∧ minPsychologists false true 499 = 1 := by
  decide

/-- The ceiling reading makes n.º 4 redundant for any school with pupils. -/
theorem ceil_makes_n4_redundant (p : Nat) (hp : 0 < p) :
    minPsychologists true true p = minPsychologists true false p := by
  unfold minPsychologists ratioCeil
  by_cases h : p < 500 <;> simp [h] <;> omega

/-! ## DL 330/93 art. 5 -/

/-- Source: DL 330/1993 [corpo] art. 5 n.º 1 a) (vigor 1900-01-01). Load too heavy: over 30 kg in occasional, over 20 kg in frequent operations (grams). -/
def tooHeavy (frequent : Bool) (grams : Nat) : Bool :=
  if frequent then decide (20000 < grams) else decide (30000 < grams)

/-- Source: DL 330/1993 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A risk reference element is present (weight or any listed load / effort characteristic). -/
def riskElement (frequent : Bool) (grams : Nat) (otherLoadFeature effortFeature : Bool) : Bool :=
  tooHeavy frequent grams || otherLoadFeature || effortFeature

/-- A 25 kg load is a risk element only in frequent operations. -/
theorem kg25_only_frequent : tooHeavy true 25000 = true ∧ tooHeavy false 25000 = false := by decide

/-! ## DL 292/95 art. 2 -/

inductive Qual | architect | civilEngineer | landscapeArchitect | urbanist | lawGraduate deriving DecidableEq

structure Member where
  quals : List Qual
  yearsExperience : Nat

/-- Source: DL 292/1995 [corpo] art. 2 n.ºs 2 and 4 (vigor 1900-01-01). Some member with ≥ 3 years has the qualification (one member may cover several). -/
def covered (team : List Member) (q : Qual) : Bool :=
  team.any (fun m => m.quals.contains q && decide (3 ≤ m.yearsExperience))

/-- Source: DL 292/1995 [corpo] art. 2 n.ºs 2, 3 and 7 (vigor 1900-01-01). Minimum composition; the landscape architect may be dispensed by reasoned despacho only for a plano de pormenor (not for safeguard plans, n.º 7). -/
def teamValid (team : List Member) (planoPormenor safeguardPlan landscapeDispensed : Bool) : Bool :=
  let dispensed := planoPormenor && !safeguardPlan && landscapeDispensed
  covered team .architect && covered team .civilEngineer && covered team .urbanist
    && covered team .lawGraduate && (dispensed || covered team .landscapeArchitect)

/-- A single member holding all five qualifications with 3 years suffices (n.º 4). -/
theorem one_member_team :
    teamValid [⟨[.architect, .civilEngineer, .landscapeArchitect, .urbanist, .lawGraduate], 3⟩]
      false false false = true := by decide

end Law.Acts.Varios.P1991
