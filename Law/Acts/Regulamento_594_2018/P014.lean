import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Regulamento 594/2018 (ERSAR, relações comerciais dos serviços de águas e resíduos) — batch 014

Regulamento n.º 594/2018, DR n.º 170/2018, II série, 2018-09-04, [corpo].

## Articles formalized
79 (denúncia by the user and by the entidade gestora), 81 (tariff structure, fossas séticas, four decimals),
88 (meter verification and replacement, billing correction), 91 (wastewater flow meters: notice),
92 (reading frequency, third-visit notice, rounding of readings), 97 (billing periodicity, fractioned payment,
pro-rata of the availability tariff and tier limits), 98 n.º 5 (only the final invoice value is rounded),
99 (acertos: values not volumes, rotura, credits, phased payment), 101 (payment period),
104 (interruption for non-payment), 106 (caução), 108 (prescrição / caducidade), 109 (complaints),
115 (one-year aditamento period), 117 (entry into force).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`); "dias úteis" are counted with `Law.Prazos.addC` over a
  calendar parameter `C : Cal` (start day excluded, `C.biz` = Monday–Friday non-holiday). The
  other periods run in consecutive days: «Sem prejuízo de outra indicação específica, os prazos
  estabelecidos no presente Regulamento são contados em dias corridos» (art. 116). Periods in
  months use `Law.Prazos.addMonths`. The notice of art. 106 n.º 3 is counted back from the
  suspension: there are at least ten "dias úteis" from the day of the notice, which counts, to the
  eve. The ten of art. 101 n.º 1 run forward, "contados da sua apresentação".
* Money: tariffs in 10⁻⁴ € (art. 81 n.º 5: four decimals), volumes in hundredths of m³ (art. 97 n.º 10: two
  decimals), so a tier charge is in 10⁻⁶ € (micro-euro). Rounding to cents (art. 98 n.º 5) is half-up; the
  Regulamento sends the method to "legislação em vigor", not read here.
* Art. 97 n.º 9–10: adjusted tier limits are rounded half-up to two decimals (the text says only "são
  consideradas duas casas decimais"). Art. 97 n.º 4: the number of instalments is `period / 30` truncated
  (the text does not say how to round).
* Art. 99 n.º 11: "não ultrapasse, em mais de 25 %, o consumo médio mensal" read as instalment ≤ 125 % of the
  six-month average.
* Art. 88 n.º 11: the reference average and the months compared are the measured (billed) consumptions; the
  correction itself ("tem por base a percentagem de erro") is a function parameter.
* Art. 108 n.º 4: the effect of a payment agreement on prescrição is left to civil law and not modelled; on
  caducidade the text says it "impede a contagem", modelled as blocking the bar. The end of the n.º 3
  suspension is not stated; the suspended days are an input.
* Art. 117: "90 dias após a sua publicação" read as publication date + 90 days (2018-12-03).
* Judgment-based facts (imputability, "motivo imputável", user finds the option "mais favorável",
  satisfactory answer) are Bool inputs.
* Art. 116 does not say what happens to an end on a closed day, so the Código Civil applies (art.
  296): the periods for an act of arts. 79 n.º 2 and 115 n.º 2 move from a Sunday or a holiday to
  the first working day (art. 279 e)), and a Saturday counts as one. The 15 days of art. 79 n.º 2
  are two weeks (d)); counted to the letter, they end one day later. Notices in advance and the
  entry into force do not move.
* Art. 108 n.ºs 1 and 2: the prescription of the price and the caducidade of the difference are
  rights exercised by an act, so their end passes from a Sunday or holiday too (CC arts. 279 e) and
  296); the suspended days of n.º 3 are added first. The other reading: both are durations, and
  their end does not pass.

## Notes (not findings)
* Art. 92 n.º 4 repeats the ten-day notice of n.º 3 (`thirdVisit_n4_redundant`).
* Art. 91 n.º 4 says "acesso ao contador" in an article about flow meters (medidores); read as medidor.
* Art. 99 n.º 9 "no prazo de 15 quinze dias": doubled numeral, 15 days.
* Art. 99 n.º 11 (reading above): for a debit between 100 % and 125 % of the monthly average the duty to offer
  phased payment is met by a single instalment (`phasing_band_single_instalment`).
* Art. 79: n.º 3 says what happens when the reading fails through the user's fault; when it fails for another
  reason the date from which the denúncia takes effect is not stated (`userDenunciaEffect` returns `none`).
* Art. 98 n.º 5 matters: rounding each line instead of the total gives a different invoice
  (`line_rounding_differs`). Art. 99 n.º 3 matters with tiered tariffs (`acerto_values_vs_volumes`).
* Art. 101: with weekends only, an invoice issued ≥ 20 days before its due date and presented within 6 days
  of issue always leaves ≥ 10 dias úteis (`issue20_covers_10_business_days`).

## Findings
* `availability_readings_differ` (depends on the reading): art. 81 n.º 3 says the availability
  tariff "é expressa em euros por dia", while art. 97 n.º 8 obtains its daily value "dividindo o
  valor da tarifa pelos 30 dias para os quais foi definida" (n.º 7 cites art. 81 n.º 3 for those 30
  days). If the tariff `T` is already set per day, the charge for `d` days is `d × T` by art. 81
  (`availA30`) and `d × T / 30` by art. 97 (`availB30`); they differ by a factor of 30 for every
  non-zero tariff and period. If it is set for 30 days and only stated in euros per day after that
  division, both articles give `d × T / 30` and the defect disappears. Both articles refer to the
  RT, which is not in the DB.
* `uniform_error_no_correction` (depends on the reading): art. 88 n.º 10 says that an anomaly «dá
  lugar à correção da faturação emitida», but the correction of n.º 11 «afeta apenas os meses em que
  os consumos se afastem mais de 25 % do valor médio relativo» to the six months before the
  replacement (or to the operating period, if shorter). If the months and the average are both the
  consumptions measured by the faulty meter, a uniform error (any percentage) on a steady
  consumption leaves every month equal to the average and no month is corrected; the test is
  invariant under a uniform error (`deviates_scale`). If the measured months are compared with an
  average already corrected by the «percentagem de erro apurada», a uniform error above 25 % of that
  average is corrected, a smaller one stays out by the limit that n.º 11 sets, and the defect
  disappears. No paragraph says which consumptions form the average.

## Left out
Art. 81 n.º 4 (large-family tier adjustment: defined in the RT), art. 88 n.º 1/5/8, art. 91 n.º 1/2/5,
art. 92 n.º 2/6 (beyond the Bool), art. 98 n.º 1–4 (lists of invoice contents), art. 109 n.º 1–3/7/8,
art. 115 n.º 1 (beyond the Bool). Amounts of caução (art. 76), estimates (art. 93/94) and the RT are not
in this batch.
-/

namespace Law.Acts.Regulamento_594_2018.P014

open Law Law.Prazos

/-! ## Art. 79 — denúncia -/

inductive ReadingOutcome
  | readAt (day : Nat)          -- access given and meter read on that day
  | impossibleUserFault         -- n.º 3
  | notDoneOther                -- not read, for a reason not imputable to the user
  deriving DecidableEq, Repr

/-- Source: Regulamento 594/2018 [corpo] art. 79 n.º 1-3 (vigor 1900-01-01). User denúncia on vacating the
premises: written communication plus new address; effect from the reading date; no effect if the reading is
impossible through the user's fault. `none` = no effect (or effect date not given by the text). -/
def userDenunciaEffect (written newAddress : Bool) : ReadingOutcome → Option Nat
  | .readAt d => if written && newAddress then some d else none
  | .impossibleUserFault => none
  | .notDoneOther => none

/-- Source: Regulamento 594/2018 [corpo] art. 79 n.º 2 (vigor 1900-01-01). The user must give access within the
15 days following the communication.

Source: Regulamento 594/2018 [corpo] art. 116 (vigor 1900-01-01).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def userAccessInTime (C : Cal) (commDay accessDay : Nat) : Bool :=
  commDay ≤ accessDay && accessDay ≤ ccEnd C commDay 15

/-- Told on Sunday, 8 March 2026: the two weeks end on Sunday, the 22nd, and pass to Monday. Told on
Monday, the 2nd, they end on Monday, the 16th. -/
example :
    let access := fun told day : Date => userAccessInTime pt told.toDays day.toDays
    access ⟨2026, 3, 8⟩ ⟨2026, 3, 23⟩ = true ∧ access ⟨2026, 3, 8⟩ ⟨2026, 3, 24⟩ = false ∧
    access ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ = true ∧ access ⟨2026, 3, 2⟩ ⟨2026, 3, 17⟩ = false := by
  decide +kernel

/-- Source: Regulamento 594/2018 [corpo] art. 79 n.º 4-5 (vigor 1900-01-01). The entidade gestora may denounce
when, after interruption for mora, the debt is not paid within two months, by written notice at least twenty
days before the effect date. -/
def entityMayDenounce (interruptedForMora paidInTime writtenNotice : Bool) (interruption today : Date)
    (noticeDay effectDay : Nat) : Bool :=
  interruptedForMora && !paidInTime && decide (addMonths interruption 2 < today) && writtenNotice &&
    decide (noticeDay + 20 ≤ effectDay)

/-! ## Art. 81 — tariffs -/

/-- Source: Regulamento 594/2018 [corpo] art. 81 n.º 1 (vigor 1900-01-01). Amount billed to final users:
availability tariff + variable tariff + taxa de recursos hídricos + taxa de gestão de resíduos + IVA
(all in micro-euro; the last three are inputs). -/
def billMicro (availability variableCharge trh tgr iva : Nat) : Nat :=
  availability + variableCharge + trh + tgr + iva

/-- Source: Regulamento 594/2018 [corpo] art. 81 n.º 2 (vigor 1900-01-01). Fossas séticas: the monthly tariffs
cover the contractual annual maximum of cleanings; each additional one is billed autonomously. -/
def extraCleanings (maxAnnual done : Nat) : Nat := done - maxAnnual

/-- Source: Regulamento 594/2018 [corpo] art. 81 n.º 3 (vigor 1900-01-01). Reading A: the availability tariff
`T` (10⁻⁴ €) is per day, so `d` days cost `d × T`; scaled by 30 to compare with reading B. -/
def availA30 (days T : Nat) : Nat := 30 * (days * T)

/-- Source: Regulamento 594/2018 [corpo] art. 97 n.º 7-8 (vigor 1900-01-01). Reading B: daily value = tariff / 30,
times the number of days billed; in units of 10⁻⁴ € / 30. -/
def availB30 (days T : Nat) : Nat := days * T

/-- FINDING (depends on the reading): art. 81 n.º 3 vs art. 97 n.º 8 — the two readings of the
availability charge differ by a factor of 30 for every non-zero tariff and period. The articles
conflict if the tariff is set per day; if it is set for 30 days and only stated per day, both give
reading B. -/
theorem availability_readings_differ (days T : Nat) (hd : 0 < days) (hT : 0 < T) :
    availA30 days T = 30 * availB30 days T ∧ availA30 days T ≠ availB30 days T := by
  have : 0 < days * T := Nat.mul_pos hd hT
  unfold availA30 availB30; omega

/-! ## Art. 97 — billing -/

/-- Source: Regulamento 594/2018 [corpo] art. 97 n.º 2 (vigor 1900-01-01). Monthly billing, unless another
periodicity is expressly agreed and the user considers it more favourable. -/
def periodicityOk (monthly agreedExpressly userFindsBetter : Bool) : Bool :=
  monthly || (agreedExpressly && userFindsBetter)

/-- Source: Regulamento 594/2018 [corpo] art. 97 n.º 3 (vigor 1900-01-01). Fractioned payment must be offered
when the invoice covers at least twice the due period. -/
def mustOfferFraction (duePeriodDays invoicedDays : Nat) : Bool := decide (2 * duePeriodDays ≤ invoicedDays)

/-- Source: Regulamento 594/2018 [corpo] art. 97 n.º 4-5 (vigor 1900-01-01). Number of interest-free
instalments: invoiced days / 30 (truncated); the user may still pay in full (n.º 5). -/
def instalments (invoicedDays : Nat) : Nat := invoicedDays / 30

theorem fraction_at_least_two (due days : Nat) (h30 : 30 ≤ due) (h : mustOfferFraction due days = true) :
    2 ≤ instalments days := by
  simp [mustOfferFraction, instalments] at *; omega

/-- Source: Regulamento 594/2018 [corpo] art. 97 n.º 9-10 (vigor 1900-01-01). Tier limit `L` (hundredths of m³,
defined for 30 days) adjusted to `days`, rounded half-up to two decimals. -/
def adjLimit (days L : Nat) : Nat := (2 * days * L + 30) / 60

theorem adjLimit_30 (L : Nat) : adjLimit 30 L = L := by unfold adjLimit; omega

theorem adjLimit_mono (L : Nat) {d d' : Nat} (h : d ≤ d') : adjLimit d L ≤ adjLimit d' L := by
  unfold adjLimit; exact Nat.div_le_div_right (by have := Nat.mul_le_mul_right L (Nat.mul_le_mul_left 2 h); omega)

/-- Art. 97 n.º 11 / art. 99 n.º 5: splitting a 30-day period changes the summed tier limits by rounding. -/
theorem adjLimit_split_not_additive : adjLimit 1 500 + adjLimit 1 500 + adjLimit 28 500 ≠ adjLimit 30 500 := by
  decide

/-- Source: Regulamento 594/2018 [corpo] art. 81 n.º 1 (vigor 1900-01-01). Variable tariff by tiers: `widths`
(hundredths of m³) with unit prices (10⁻⁴ €/m³), `last` for the remainder; result in micro-euro. -/
def tiered : List (Nat × Nat) → Nat → Nat → Nat
  | [], last, v => v * last
  | (w, p) :: ts, last, v => min v w * p + tiered ts last (v - w)

/-! ## Art. 98 — rounding -/

/-- Source: Regulamento 594/2018 [corpo] art. 98 n.º 5 (vigor 1900-01-01). Only the final value, IVA included,
is rounded to cents (micro-euro → cents, half-up). -/
def roundCents (micro : Nat) : Nat := (micro + 5000) / 10000

/-- Source: Regulamento 594/2018 [corpo] art. 98 n.º 5 (vigor 1900-01-01). Invoice value in cents. -/
def invoiceCents (lines : List Nat) : Nat := roundCents lines.sum

theorem line_rounding_differs :
    invoiceCents [4999, 4999] ≠ (([4999, 4999].map roundCents).sum) := by decide

/-! ## Art. 88 — meter verification and replacement -/

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 2 (vigor 1900-01-01). The verification fee is refunded iff
irregular functioning is proven and not imputable to the user. -/
def feeRefunded (irregular imputableToUser : Bool) : Bool := irregular && !imputableToUser

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 3-4 (vigor 1900-01-01). Last day to replace the meter after
the user's request, and to send the verification report after receiving it: 5 dias úteis. -/
def fiveBusinessDays (C : Cal) (trigger : Nat) : Nat := addC C.biz trigger 5

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 6-7 (vigor 1900-01-01). Notice of meter replacement: at
least ten days, visit window ≤ 2 h; waived if the meter is accessible and the user is present. -/
def replacementNoticeOk (accessibleAndPresent : Bool) (noticeDay visitDay windowMin : Nat) : Bool :=
  accessibleAndPresent || decide (noticeDay + 10 ≤ visitDay ∧ windowMin ≤ 120)

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 9 (vigor 1900-01-01). The entidade gestora bears the cost
of replacement or repair for an anomaly not imputable to the user. -/
def entityBearsCost (anomaly imputableToUser : Bool) : Bool := anomaly && !imputableToUser

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 11 a)-b) (vigor 1900-01-01). Reference average: the six
months before replacement, or the operating period if shorter (`history` most recent first). -/
def refAvg (history : List Nat) : Nat := (history.take 6).sum / (history.take 6).length

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 11 (vigor 1900-01-01). A month is corrected only if its
consumption deviates more than 25 % from the reference average. -/
def deviates (avg c : Nat) : Bool := decide (25 * avg < 100 * (c - avg + (avg - c)))

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 10-11 (vigor 1900-01-01). Corrected series: `correct`
(based on the error percentage) is applied only to deviating months. -/
def correctedSeries (correct : Nat → Nat) (history : List Nat) : List Nat :=
  history.map fun c => if deviates (refAvg history) c then correct c else c

/-- Source: Regulamento 594/2018 [corpo] art. 88 n.º 12 (vigor 1900-01-01). Stopped meter: daily average
between the two readings after replacement, applied to the days the meter was stopped. -/
def stoppedCorrection (r1 r2 d1 d2 stoppedDays : Nat) : Nat := (r2 - r1) * stoppedDays / (d2 - d1)

theorem refAvg_replicate (n c : Nat) (hn : 0 < n) : refAvg (List.replicate n c) = c := by
  have hm : 0 < min 6 n := by omega
  simp only [refAvg, List.take_replicate, List.length_replicate, List.sum_replicate_nat]
  exact Nat.mul_div_cancel_left c hm

/-- FINDING (depends on the reading): art. 88 n.º 10 vs 11. If the average is of measured
consumption, on a steady measured consumption no month is corrected, whatever the meter's error and
whatever the correction. There is no defect if the average is of consumption already corrected. -/
theorem uniform_error_no_correction (correct : Nat → Nat) (n c : Nat) (hn : 0 < n) :
    correctedSeries correct (List.replicate n c) = List.replicate n c := by
  unfold correctedSeries
  rw [refAvg_replicate n c hn]
  have : deviates c c = false := by simp [deviates]
  simp [this]

/-- With the month and the average both measured by the same meter, the deviation test is invariant
under a uniform multiplicative meter error `k`. -/
theorem deviates_scale (k avg c : Nat) (hk : 0 < k) : deviates (k * avg) (k * c) = deviates avg c := by
  unfold deviates
  have e1 : k * c - k * avg = k * (c - avg) := (Nat.mul_sub k c avg).symm
  have e2 : k * avg - k * c = k * (avg - c) := (Nat.mul_sub k avg c).symm
  rw [e1, e2, ← Nat.mul_add]
  apply decide_eq_decide.mpr
  constructor
  · intro h
    have h' : k * (25 * avg) < k * (100 * (c - avg + (avg - c))) := by
      rw [Nat.mul_left_comm k 25, Nat.mul_left_comm k 100]; exact h
    exact Nat.lt_of_mul_lt_mul_left h'
  · intro h
    have := Nat.mul_lt_mul_of_pos_left h hk
    rw [Nat.mul_left_comm k 25, Nat.mul_left_comm k 100] at this; exact this

/-! ## Art. 91 — wastewater flow meters -/

/-- Source: Regulamento 594/2018 [corpo] art. 91 n.º 3-4 (vigor 1900-01-01). Notice of flow-meter replacement:
at least 10 days, window ≤ 2 h; waived if accessible and the user is present. -/
def meterNoticeOk (accessibleAndPresent : Bool) (noticeDay visitDay windowMin : Nat) : Bool :=
  accessibleAndPresent || decide (noticeDay + 10 ≤ visitDay ∧ windowMin ≤ 120)

/-! ## Art. 92 — readings -/

/-- Source: Regulamento 594/2018 [corpo] art. 92 n.º 1 (vigor 1900-01-01). Consecutive real readings at most
six months apart. -/
def gapsOk : List Date → Bool
  | a :: b :: rest => decide (b ≤ addMonths a 6) && gapsOk (b :: rest)
  | _ => true

/-- Source: Regulamento 594/2018 [corpo] art. 92 n.º 1 (vigor 1900-01-01). At least two real readings per year
and at most six months between two, unless technological systems ensure the same effect. -/
def readingScheduleOk (tech : Bool) (years : List Nat) (ds : List Date) : Bool :=
  tech || (gapsOk ds && years.all fun y => decide (2 ≤ (ds.filter (·.y == y)).length))

/-- Source: Regulamento 594/2018 [corpo] art. 92 n.º 3 (vigor 1900-01-01). After two consecutive failed
accesses through the user's unavailability: registered-letter notice ≥ 10 days before the third visit, window
≤ 2 h, and a period ≥ 5 days to propose another date. -/
def thirdVisitNoticeOk (registered : Bool) (noticeDay visitDay windowMin altPeriodDays : Nat) : Bool :=
  registered && decide (noticeDay + 10 ≤ visitDay ∧ windowMin ≤ 120 ∧ 5 ≤ altPeriodDays)

/-- Source: Regulamento 594/2018 [corpo] art. 92 n.º 4 (vigor 1900-01-01). Ten-day notice of the third
attempt. -/
def thirdVisitN4Ok (noticeDay visitDay : Nat) : Bool := decide (noticeDay + 10 ≤ visitDay)

theorem thirdVisit_n4_redundant (r : Bool) (n v w a : Nat) (h : thirdVisitNoticeOk r n v w a = true) :
    thirdVisitN4Ok n v = true := by
  simp [thirdVisitNoticeOk, thirdVisitN4Ok] at *; omega

/-- Source: Regulamento 594/2018 [corpo] art. 92 n.º 5 (vigor 1900-01-01). Estimation under art. 93 n.º 1 c) is
allowed, even with reading history, after that notice and while supply is not suspended. -/
def mayEstimateDespiteHistory (noticeGiven accessImpossible suspended : Bool) : Bool :=
  noticeGiven && accessImpossible && !suspended

/-- Source: Regulamento 594/2018 [corpo] art. 92 n.º 6 (vigor 1900-01-01). A user-communicated reading counts for
billing if made on the indicated dates and the entity has no more recent information nor sign it is wrong. -/
def userReadingCounts (onIndicatedDates newerInfo signOfError : Bool) : Bool :=
  onIndicatedDates && !newerInfo && !signOfError

/-- Source: Regulamento 594/2018 [corpo] art. 92 n.º 7 (vigor 1900-01-01). Readings rounded down to the whole
m³ (input in litres). -/
def readM3 (litres : Nat) : Nat := litres / 1000

/-- Rounding each reading down never misbills the consumption between two readings by a whole m³. -/
theorem readM3_consumption_error (l1 l2 : Nat) (h : l1 ≤ l2) :
    (readM3 l2 - readM3 l1) * 1000 < l2 - l1 + 1000 ∧ l2 - l1 < (readM3 l2 - readM3 l1) * 1000 + 1000 := by
  unfold readM3; omega

/-! ## Art. 99 — acertos -/

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 2 (vigor 1900-01-01). An invoice carrying an acerto of
estimates from a real reading may not include a new estimate. -/
def acertoInvoiceOk (acertoFromRealReading includesNewEstimate : Bool) : Bool :=
  !(acertoFromRealReading && includesNewEstimate)

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 3, 5 (vigor 1900-01-01). Acerto = tariff on the real
consumption (tiers already adjusted to the period) minus the values previously billed (signed, micro-euro). -/
def acertoValues (tiers : List (Nat × Nat)) (last real : Nat) (billedValue : Nat) : Int :=
  (tiered tiers last real : Int) - billedValue

/-- The rejected method: tariff applied to the real volume minus the volumes billed. -/
def acertoVolumes (tiers : List (Nat × Nat)) (last real billedVolume : Nat) : Int :=
  tiered tiers last (real - billedVolume)

/-- Art. 99 n.º 3 matters: with tiers 0–5 m³ at 0,5 €, 5–15 m³ at 1,5 €, beyond at 3 €, an estimate of 10 m³
corrected to a real 20 m³ costs 22,50 € by values and 10 € by volumes. -/
theorem acerto_values_vs_volumes :
    let ts := [(500, 5000), (1000, 15000)]
    acertoValues ts 30000 2000 (tiered ts 30000 1000) = 22500000 ∧
    acertoVolumes ts 30000 2000 1000 = 10000000 := by decide

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 6 a) (vigor 1900-01-01). Rotura: average consumption at the
tier tariffs, the remaining volume at the cost-recovery tier tariff. -/
def roturaWaterCharge (tiers : List (Nat × Nat)) (last costRecovery avg v : Nat) : Nat :=
  tiered tiers last (min avg v) + (v - avg) * costRecovery

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 6 b) (vigor 1900-01-01). Lost water not collected is
excluded from sanitation / waste billing indexed to water consumption. -/
def roturaIndexedVolume (v lost : Nat) : Nat := v - lost

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 7 (vigor 1900-01-01). The acerto goes in the first invoice
after the situation is verified. -/
def acertoInRightInvoice (verifiedDay : Nat) (invoiceDays : List Nat) (chosen : Nat) : Bool :=
  decide (verifiedDay < chosen) && invoiceDays.contains chosen &&
    invoiceDays.all fun d => !(decide (verifiedDay < d ∧ d < chosen))

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 8-9 (vigor 1900-01-01). A credit is set off in the acerto
invoice; the remainder may be paid out within 15 days, or else set off in later periods. -/
def creditRemainder (credit invoiceValue : Nat) : Nat := credit - invoiceValue

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 9 (vigor 1900-01-01). Payout period for the remainder. -/
def creditPayoutDays : Nat := 15

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 11-12 (vigor 1900-01-01). Phased payment must be offered
when the debit exceeds the monthly average (fraud cases: only with the entity's agreement); the user may pay
in full. -/
def mustOfferPhasing (fraud entityAgrees : Bool) (debit avgMonthly : Nat) : Bool :=
  decide (avgMonthly < debit) && (!fraud || entityAgrees)

/-- Source: Regulamento 594/2018 [corpo] art. 99 n.º 11 (vigor 1900-01-01). A plan complies if it pays the debit
and each monthly instalment is ≤ 125 % of the six-month average. -/
def planOk (avg6 debit : Nat) (plan : List Nat) : Bool :=
  decide (plan.sum = debit) && plan.all fun x => decide (100 * x ≤ 125 * avg6)

theorem phasing_band_single_instalment (a d : Nat) (h : 100 * d ≤ 125 * a) :
    mustOfferPhasing false false d a = decide (a < d) ∧ planOk a d [d] = true := by
  simp [mustOfferPhasing, planOk]; omega

/-! ## Art. 101 — payment period -/

/-- Source: Regulamento 594/2018 [corpo] art. 101 n.º 1-2 (vigor 1900-01-01). Due date at least ten dias úteis
after presentation and at least 20 days after issue. -/
def dueDateOk (C : Cal) (issue presentation due : Nat) : Bool :=
  decide (addC C.biz presentation 10 ≤ due ∧ issue + 20 ≤ due)

/-- Source: Regulamento 594/2018 [corpo] art. 101 n.º 3 (vigor 1900-01-01). A written complaint alleging
measurement errors suspends the payment period if the user, informed of the tariff, requests extraordinary
verification. -/
def paymentSuspended (writtenComplaint allegesMeasurementError requestsVerification informedOfTariff : Bool) :
    Bool :=
  writtenComplaint && allegesMeasurementError && requestsVerification && informedOfTariff

theorem issue20_covers_10_business_days (issue presentation due : Nat)
    (hp : issue ≤ presentation) (h6 : presentation ≤ issue + 6) (hd : issue + 20 ≤ due) :
    addC bizW presentation 10 ≤ due := by
  have := (bizW_bounds presentation 10 (by decide)).2
  omega

/-! ## Art. 104 — interruption for non-payment -/

/-- Source: Regulamento 594/2018 [corpo] art. 104 n.º 1, 3, 4 (vigor 1900-01-01). Interruption for late payment:
registered (or equivalent) written notice ≥ 20 days before; not on a date that prevents regularising on the
next day; never when prescrição or caducidade is invoked. -/
def interruptionAllowed (registeredNotice nextDayAllowsPayment prescriptionInvoked : Bool)
    (noticeDay interruptDay : Nat) : Bool :=
  registeredNotice && decide (noticeDay + 20 ≤ interruptDay) && nextDayAllowsPayment && !prescriptionInvoked

/-! ## Art. 106 — caução -/

/-- Source: Regulamento 594/2018 [corpo] art. 106 n.º 1 (vigor 1900-01-01). A caução may be required as a
condition for restoring service only after interruption for mora. -/
def mayRequireCaucao (interruptedForMora : Bool) : Bool := interruptedForMora

/-- After the caução is used on a new late payment, suspension for not reconstituting it needs
registered notice ≥ 10 dias úteis before, counted back from it.

Source: Regulamento 594/2018 [corpo] art. 106 n.º 2-3 (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 b) (vigor 1900-01-01), counted back. -/
def suspensionForCaucaoAllowed (C : Cal) (caucaoUsed registeredNotice reconstituted : Bool)
    (noticeDay suspensionDay : Nat) : Bool :=
  caucaoUsed && registeredNotice && !reconstituted &&
    decide (addC C.biz (noticeDay - 1) 10 < suspensionDay)

/-- For a suspension on Friday 27 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let noticed := fun day : Date =>
      suspensionForCaucaoAllowed pt true true false day.toDays (Date.toDays ⟨2026, 3, 27⟩)
    noticed ⟨2026, 3, 15⟩ = false ∧ noticed ⟨2026, 3, 13⟩ = true := by decide +kernel

/-! ## Art. 108 — prescrição and caducidade -/

/-- The price of a service prescribes six months after it was provided; the end passes from a Sunday
or holiday.

Source: Regulamento 594/2018 [corpo] art. 108 n.º 1 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def prescribed (provided today : Date) : Bool := decide (passaFim (addMonths provided 6) < today)

/-- Provided on 8 September 2025: the six months end on Sunday, 8 March 2026. -/
example : [9, 10].map (fun d => prescribed ⟨2025, 9, 8⟩ ⟨2026, 3, d⟩) = [false, true] := by
  decide +kernel

/-- The right to an underpaid difference lapses six months after the payment, plus days suspended
under n.º 3 (reading impossible through the user's fault, from the third-visit date); a payment
agreement prevents the count (n.º 4). The end, with those days, passes from a Sunday or holiday.

Source: Regulamento 594/2018 [corpo] art. 108 n.º 2-4 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def differenceLapsed (paid : Date) (suspendedDays : Nat) (agreement : Bool) (today : Nat) : Bool :=
  !agreement && decide (ccEnd calendario ((addMonths paid 6).toDays + suspendedDays) 0 < today)

/-- Paid on 1 September 2025 with seven days suspended: the period ends on Sunday, 8 March 2026. -/
example : [9, 10].map (fun d =>
    differenceLapsed ⟨2025, 9, 1⟩ 7 false (Date.toDays ⟨2026, 3, d⟩)) = [false, true] := by
  decide +kernel

/-! ## Art. 109 — complaints -/

/-- Source: Regulamento 594/2018 [corpo] art. 109 n.º 4 (vigor 1900-01-01). Written, reasoned answer within
22 dias úteis; 15 dias úteis for complaints in the livro de reclamações / digital platform (n.º 2). -/
def answerDeadline (C : Cal) (livro : Bool) (received : Nat) : Nat :=
  addC C.biz received (if livro then 15 else 22)

theorem livro_deadline_earlier (C : Cal) (r : Nat) : answerDeadline C true r ≤ answerDeadline C false r :=
  addC_mono_k C.biz r (by decide)

/-- Source: Regulamento 594/2018 [corpo] art. 109 n.º 5 (vigor 1900-01-01). A complaint suspends only in the case
of art. 101 n.º 3. -/
def complaintSuspends (art101n3Case : Bool) : Bool := art101n3Case

/-- Source: Regulamento 594/2018 [corpo] art. 109 n.º 6 (vigor 1900-01-01). ERSAR may be asked when the answer
is late, unreasoned, or does not satisfactorily resolve the complaint. -/
def mayAskErsar (timely reasoned satisfactory : Bool) : Bool := !timely || !reasoned || !satisfactory

/-! ## Art. 115 and 117 — application in time, entry into force -/

/-- Source: Regulamento 594/2018 [corpo] art. 117 (vigor 1900-01-01). Entry into force 90 days after
publication (DR of 2018-09-04). -/
def entryIntoForce : Date := Date.addDays ⟨2018, 9, 4⟩ 90

/-- Source: Regulamento 594/2018 [corpo] art. 115 n.º 1 (vigor 1900-01-01). The conditions apply to contracts
existing at entry into force, saving effects already produced. -/
def appliesToContract (effectAlreadyProduced : Bool) : Bool := !effectAlreadyProduced

/-- Source: Regulamento 594/2018 [corpo] art. 115 n.º 2 (vigor 1900-01-01). Existing contracts must be amended,
where needed, within at most one year (from entry into force).

Source: DL 47344/1966 [anexo] arts. 279 e) and 296 (vigor 1900-01-01). The end, a Tuesday, does not
move. -/
def aditamentoDeadline : Date :=
  Date.ofDays (roll (ccOpen pt) (addMonths entryIntoForce 12).toDays)

theorem entry_and_aditamento :
    entryIntoForce = ⟨2018, 12, 3⟩ ∧ aditamentoDeadline = ⟨2019, 12, 3⟩ := by
  decide +kernel

end Law.Acts.Regulamento_594_2018.P014
