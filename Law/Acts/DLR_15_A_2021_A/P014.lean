import Law.Common

/-!
# Azores Regional Budget 2021 (DLR 15-A/2021/A), batch 014: health incentives, collections, transitional regimes

## Articles formalized
DLR 15-A/2021/A arts. 69 (10 % update of the CEDO daily allowance), 71 (incentives for doctors in the Serviço
Regional de Saúde), 86 (revenue collected in 2021 and deposited by 31 January 2022), 88 (transitional maritime
regime under DL 166/2019 art. 19), 89 (six-month suspension of Lei 39/2009 cap. III sec. II), 91 (15 % minimum
self-financing in PIAJ / PAESAJ).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Amounts fixed outside this batch are parameters: the CEDO
  daily allowance before the update (set by DLR 1/2020/A, not read here), the base pay of the first remuneration
  position of "assistente" (art. 71 n.º 3), the legal interest due on refund (art. 71 n.º 6).
* Judgment calls are named `Bool` inputs: "especialmente carenciadas" (fixed by joint despacho, art. 71 n.º 2),
  "factos imputáveis ao trabalhador" (art. 71 n.º 6), "manifesta imprevisibilidade", "devidamente justificadas",
  the authorisation itself (art. 88: "possa ser autorizado" is a permission), and art. 86 "podem excecionalmente".
* Art. 69: the update is 10 % of the allowance as it stood, exact in 10⁻⁵ cent; "no ano de 2021" limits it to 2021
  (it could have been triaged `superseded` but is a computable rule, so it is formalized).
* Art. 71: the zone of each island is total and exclusive by construction (`zoneOf`). The three-year incentive period
  of n.º 4 and the three-year service commitment of n.º 5 coincide. "Três anos após a celebração" is read as the
  window [contract date, same date three years later), with 29 February clamped to 28 February.
* Art. 86: read as allowing the reference date 31-12-2021 for a revenue collected in 2021 and deposited no later than
  31-01-2022 (inclusive).
* Art. 88: "a vigorar até 31 de dezembro de 2021" read inclusive. All conditions are cumulative.
* Art. 89: the text gives no start for "pelo período de seis meses". Two readings: from the effects date of the act,
  1 January 2021 (art. 93, read from the DB), or from publication, 31 May 2021 (DB header; entry into force is not in
  the DB text). Under the effects reading the suspension ended on 1 July 2021, one month after publication
  (`art89_effects_reading_ends_july`); the two readings differ for every day in [2021-07-01, 2021-11-29]
  (`art89_readings_differ`). Note only: the act is retroactive by design and the start is a matter of reading.
  Month arithmetic clamps the day to the end of the target month (modelling choice, Civil Code rule not read).
* Art. 91: "limite mínimo de autofinanciamento em 15 % do valor do projeto" is `selfFinancing ≥ 15 % · project`.

## Findings
None.

## Left out
Art. 71 n.º 2 (competence to define the carenciadas areas) beyond its role as a `Bool` input. Art. 88: the content of
DL 166/2019 art. 19 and art. 89: the content of the suspended section of Lei 39/2009 are not read or modelled.
-/

namespace Law.Acts.DLR_15_A_2021_A.P014

open Law

/-! ### Date helpers -/

/-- Add `k` months, clamping the day to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years, clamping 29 February to 28 February in a non-leap year (modelling choice). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-! ### Art. 69 — CEDO daily allowance -/

/-- Source: DLR 15-A/2021/A [corpo] art. 69 (vigor 1900-01-01). CEDO daily allowance update rate in 2021: 10 %. -/
def art69_updateRate : Rate := 10000

/-- Source: DLR 15-A/2021/A [corpo] art. 69 (vigor 1900-01-01). CEDO daily allowance for a trip in `year`, in
10⁻⁵ cent: in 2021 the previous value (`prev`, set by DLR 1/2020/A, a parameter) plus 10 %; otherwise this
article does not apply and the previous value is returned. -/
def art69_daily (year : Nat) (prev : Cents) : Int :=
  if year = 2021 then prev * (100000 + art69_updateRate) else prev * 100000

/-- The update never lowers a non-negative allowance, and raises any positive one. -/
theorem art69_raises (prev : Cents) (h : 0 < prev) : prev * 100000 < art69_daily 2021 prev := by
  show prev * 100000 < prev * (100000 + 10000)
  simp only [Cents] at *
  omega

/-! ### Art. 71 — Incentives for doctors in the Serviço Regional de Saúde -/

inductive Island
  | saoMiguel | terceira | faial | pico | santaMaria | graciosa | saoJorge | flores | corvo
  deriving DecidableEq, Repr

inductive Zone | A | B | C
  deriving DecidableEq, Repr

/-- Source: DLR 15-A/2021/A [corpo] art. 71 n.º 3 (vigor 1900-01-01). Zone of each island: A (São Miguel,
Terceira), B (Faial, Pico), C (Santa Maria, Graciosa, São Jorge, Flores, Corvo). -/
def zoneOf : Island → Zone
  | .saoMiguel | .terceira => .A
  | .faial | .pico => .B
  | .santaMaria | .graciosa | .saoJorge | .flores | .corvo => .C

/-- Source: DLR 15-A/2021/A [corpo] art. 71 n.º 3 a) a c) (vigor 1900-01-01). Incentive as a percentage of the base
pay of the first remuneration position of "assistente": A 35 %, B 40 %, C 45 %. -/
def zoneRate : Zone → Rate
  | .A => 35000
  | .B => 40000
  | .C => 45000

/-- Facts of a doctor's hiring relevant to art. 71. -/
structure Hiring where
  /-- hired by the Serviço Regional de Saúde (any type of bond) -/
  hiredBySRS : Bool
  /-- specialty defined as "especialmente carenciada" by joint despacho (n.º 2) -/
  scarceSpecialty : Bool
  /-- doctor undertook to serve three years where admitted (n.º 5) -/
  commitment : Bool
  island : Island
  contractDate : Date

/-- Source: DLR 15-A/2021/A [corpo] art. 71 n.º 1, n.º 5 (vigor 1900-01-01). Entitlement: doctor hired by the SRS in
a specialty considered especially scarce, who undertook the three-year service commitment. -/
def art71_entitled (h : Hiring) : Bool :=
  h.hiredBySRS && h.scarceSpecialty && h.commitment

/-- Source: DLR 15-A/2021/A [corpo] art. 71 n.º 4 (vigor 1900-01-01). Incentive period: three years from the
contract, after which it ceases; read as [contract date, contract date + 3 years). -/
def art71_inPeriod (h : Hiring) (d : Date) : Bool :=
  decide (h.contractDate ≤ d) && decide (d < addYears h.contractDate 3)

/-- Source: DLR 15-A/2021/A [corpo] art. 71 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Monthly incentive owed on date
`d`, in 10⁻⁵ cent: zone rate times `basePay` (first position of "assistente", a parameter) while entitled and within
the three-year period; zero otherwise. -/
def art71_incentive (h : Hiring) (basePay : Cents) (d : Date) : Int :=
  if art71_entitled h && art71_inPeriod h d then scaled basePay (zoneRate (zoneOf h.island)) else 0

/-- Source: DLR 15-A/2021/A [corpo] art. 71 n.º 6 (vigor 1900-01-01). Refund on breach of the commitment for reasons
attributable to the doctor: all incentives received plus legal interest (`interest`, a parameter); no refund
otherwise. -/
def art71_refund (breach attributable : Bool) (received interest : Cents) : Cents :=
  if breach && attributable then received + interest else 0

/-- The rate rises strictly with remoteness: A < B < C. -/
theorem art71_rate_increasing : zoneRate .A < zoneRate .B ∧ zoneRate .B < zoneRate .C := by decide

/-- For the same base pay, a doctor in a more remote zone receives more. -/
theorem art71_zoneC_beats_A (basePay : Cents) (hp : 0 < basePay) :
    scaled basePay (zoneRate .A) < scaled basePay (zoneRate .C) := by
  unfold scaled zoneRate
  simp only [Cents] at *
  omega

/-- The incentive ceases at the third anniversary of the contract (for a valid non-29-February date). -/
theorem art71_ceases (h : Hiring) (basePay : Cents) (hd : h.contractDate.d ≤ 28) :
    art71_incentive h basePay ⟨h.contractDate.y + 3, h.contractDate.m, h.contractDate.d⟩ = 0 := by
  have hmin : min h.contractDate.d (Date.daysInMonth (h.contractDate.y + 3) h.contractDate.m)
      = h.contractDate.d := by
    have : 28 ≤ Date.daysInMonth (h.contractDate.y + 3) h.contractDate.m := by
      unfold Date.daysInMonth
      split <;> (try split) <;> omega
    omega
  have hlt : ¬ ((⟨h.contractDate.y + 3, h.contractDate.m, h.contractDate.d⟩ : Date) < addYears h.contractDate 3) := by
    show ¬ ((⟨h.contractDate.y + 3, h.contractDate.m, h.contractDate.d⟩ : Date).key < (addYears h.contractDate 3).key)
    unfold addYears
    rw [hmin]
    exact Nat.lt_irrefl _
  simp [art71_incentive, art71_inPeriod, hlt]

/-- No refund is due when the breach is not attributable to the doctor. -/
theorem art71_no_refund_without_fault (b : Bool) (r i : Cents) : art71_refund b false r i = 0 := by
  cases b <;> rfl

/-! ### Art. 86 — Collections -/

/-- Source: DLR 15-A/2021/A [corpo] art. 86 (vigor 1900-01-01). Last deposit date for a 2021 collection to count
as of 31 December 2021. -/
def art86_depositLimit : Date := ⟨2022, 1, 31⟩

/-- Source: DLR 15-A/2021/A [corpo] art. 86 (vigor 1900-01-01). A revenue may (exceptionally, `exceptional` being the
discretionary decision) be recorded with reference to 31-12-2021 iff it was collected in 2021 and deposited in the
Region's coffers by 31-01-2022. -/
def art86_mayReferTo2021 (collected deposited : Date) (exceptional : Bool) : Bool :=
  exceptional && collected.y == 2021 && decide (deposited ≤ art86_depositLimit)

/-- A revenue collected in 2022 never qualifies, whatever the deposit date. -/
theorem art86_needs_2021_collection (c d : Date) (e : Bool) (hc : c.y = 2022) :
    art86_mayReferTo2021 c d e = false := by
  simp [art86_mayReferTo2021, hc]

/-! ### Art. 88 — Transitional regime for DL 166/2019 art. 19 -/

/-- Source: DLR 15-A/2021/A [corpo] art. 88 (vigor 1900-01-01). End of the transitional regime (inclusive). -/
def art88_end : Date := ⟨2021, 12, 31⟩

/-- Facts of an art. 88 request. -/
structure SeafarerCase where
  date : Date
  localTrafficVessel : Bool
  manifestlyUnforeseeable : Bool
  dulyJustified : Bool
  informedAndFamiliarized : Bool
  qualifiedSeafarerAvailable : Bool

/-- Source: DLR 15-A/2021/A [corpo] art. 88 (vigor 1900-01-01). A seafarer may be authorised to perform functions
of a different category (even another section or navigation area) on a local-traffic vessel iff, until 31-12-2021,
the situation is manifestly unforeseeable and duly justified, he was previously informed and familiarized with those
functions, and no qualified seafarer is available. -/
def art88_mayAuthorise (c : SeafarerCase) : Bool :=
  decide (c.date ≤ art88_end) && c.localTrafficVessel && c.manifestlyUnforeseeable && c.dulyJustified &&
    c.informedAndFamiliarized && !c.qualifiedSeafarerAvailable

/-- Availability of a qualified seafarer always bars the authorisation. -/
theorem art88_qualified_bars (c : SeafarerCase) (h : c.qualifiedSeafarerAvailable = true) :
    art88_mayAuthorise c = false := by
  simp [art88_mayAuthorise, h]

/-- After 2021 the regime is spent. -/
theorem art88_spent (c : SeafarerCase) (h : 2022 ≤ c.date.y) : art88_mayAuthorise c = false := by
  have : ¬ c.date ≤ art88_end := by
    show ¬ c.date.key ≤ art88_end.key
    unfold Date.key art88_end
    simp only
    omega
  simp [art88_mayAuthorise, this]

/-! ### Art. 89 — Six-month suspension of Lei 39/2009 cap. III sec. II -/

/-- Source: DLR 15-A/2021/A [corpo] art. 89 (vigor 1900-01-01). Length of the suspension in months. -/
def art89_months : Nat := 6

/-- Source: DLR 15-A/2021/A [corpo] art. 89 (vigor 1900-01-01). Section II of chapter III of Lei 39/2009 is
suspended in the Azores on date `d`, for six months counted from `start` (start not fixed by the text). -/
def art89_suspended (start d : Date) : Bool :=
  decide (start ≤ d) && decide (d < addMonths start art89_months)

/-- Source: DLR 15-A/2021/A [corpo] art. 93 (vigor 1900-01-01). Effects date of the act: 1 January 2021. -/
def effectsDate : Date := ⟨2021, 1, 1⟩

/-- Publication date of DLR 15-A/2021/A (DR n.º 105/2021, 1.º suplemento, 2021-05-31, DB header). -/
def publicationDate : Date := ⟨2021, 5, 31⟩

/-- Under the effects-date reading the suspension ends on 1 July 2021. -/
theorem art89_effects_reading_ends_july : addMonths effectsDate art89_months = ⟨2021, 7, 1⟩ := by decide

/-- The two readings of the start differ for every day from 1 July to 29 November 2021. -/
theorem art89_readings_differ (d : Date)
    (h1 : (⟨2021, 7, 1⟩ : Date) ≤ d) (h2 : d ≤ (⟨2021, 11, 29⟩ : Date)) :
    art89_suspended effectsDate d = false ∧ art89_suspended publicationDate d = true := by
  have e1 : addMonths effectsDate art89_months = ⟨2021, 7, 1⟩ := by decide
  have e2 : addMonths publicationDate art89_months = ⟨2021, 11, 30⟩ := by decide
  have k1 : 20210701 ≤ d.key := h1
  have k2 : d.key ≤ 20211129 := h2
  have r : ∀ s, art89_suspended s d =
      (decide (s.key ≤ d.key) && decide (d.key < (addMonths s art89_months).key)) := fun _ => rfl
  rw [r, r, e1, e2]
  have ke : effectsDate.key = 20210101 := rfl
  have kp : publicationDate.key = 20210531 := rfl
  have k7 : (⟨2021, 7, 1⟩ : Date).key = 20210701 := rfl
  have k11 : (⟨2021, 11, 30⟩ : Date).key = 20211130 := rfl
  rw [ke, kp, k7, k11]
  constructor
  · simp; omega
  · simp; omega

/-! ### Art. 91 — PIAJ / PAESAJ minimum self-financing -/

/-- Source: DLR 15-A/2021/A [corpo] art. 91 (vigor 1900-01-01). Minimum self-financing: 15 % of the project value. -/
def art91_minRate : Rate := 15000

/-- Source: DLR 15-A/2021/A [corpo] art. 91 (vigor 1900-01-01). An association meets the self-financing floor iff
its own funding is at least 15 % of the project value (exact comparison). -/
def art91_meetsFloor (selfFinancing projectValue : Cents) : Bool :=
  decide (projectValue * art91_minRate ≤ selfFinancing * 100000)

/-- The support covers at most 85 % of a project: if public support plus self-financing equals the project value
and the floor is met, support is at most 85 %. -/
theorem art91_support_at_most_85 (sf support project : Cents) (hsum : sf + support = project)
    (h : art91_meetsFloor sf project = true) : support * 100000 ≤ project * 85000 := by
  simp [art91_meetsFloor, art91_minRate] at h
  simp only [Cents] at *
  omega

end Law.Acts.DLR_15_A_2021_A.P014
