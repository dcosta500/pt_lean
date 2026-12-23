import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 140/2012 (remuneração da cogeração, DL 23/2010), batch 007

## Articles formalized
* 3.º: quarterly update of the tarifa de referência (Tref); the despacho fixing the updated values must be
  published by the end of the first month of each quarter.
* 5.º: prémio de eficiência PE = PC x PEP/(1 - PEP) x EEPL x K x (EP/EE), PC = 28,71 EUR/MWh, K = 0,5 / 0,3,
  default EP/EE coefficients by installation type; cap of n.º 3 (its table is missing from the DB, "ver
  documento original") taken as a parameter; n.º 4: no premium without the metering equipment.
* 6.º: prémio de energia renovável PR = Tref x 10 % x CR/C x EEPL.
* 7.º: reference market-participation premium = 50 % of Tref.
* 9.º (with the limits 0,8 / 1,3 x Tref of art. 8.º, read from the DB and defined locally): hourly premium.
* 10.º: Tref during the prorogation (1 % per 12-month period for non-renewable <= 20 MWe, x 0,83 above 20 MWe),
  request at least 6 months before the end of the 120-month term, with notice to EEGO and CUR.
* 11.º: CUR communication of the cessation date, electronically, six months in advance, copies to EEGO and
  DGEG, after hearing DGEG (art. 14 exception).
* 12.º: audit report within four months of the trigger (a)-c)), three days' notice of the audit date, content
  of the report.
* 13.º: start of the new regime (month / quarter after the later of report and transition date; option case),
  duration (240 months total for non-renewable), modulation option at transition.
* 14.º: existing cogenerations: scope (term elapsed or expiring within six months of entry into force),
  communication within 30 days, audit within two months.
* 15.º: programa previsional (36 h before the day, changes up to 12 h, adjustable by despacho, hourly basis);
  without a programme the day's energy is paid at OMIE prices.
* 17.º: registration on the EEGO platform within 30 / 30 / 15 days.

## Modelling choices and readings
* Money: Tref and PC in cents per MWh, energy in kWh (Nat). Premiums are exact numerator / denominator
  products, floored once (the Portaria gives no rounding rule). Percentages (PEP, CR/C) are milli-percent
  (`Rate` convention, 100 % = 100000). In art. 9 prices are in tenths of a cent per MWh, so that 0,5 / 0,8 /
  1,3 x Tref are exact (5, 8, 13 x Tref in cents).
* Power is in kW (20 MWe = 20000). Art. 5 n.º 2 f) ii)/iii): "inferior a 20 MWe" / "igual ou superior".
* Art. 5: PEP "expressa em percentagem" is read as a fraction in PEP/(1 - PEP) (the literal percentage would make
  1 - PEP negative); EEPL "megawatts por hora" read as MWh. Drafting slips, notes only. The table of default
  EP/EE can classify one installation twice (e.g. a renewable cogeneration with a steam turbine); the type is an
  input. The certified EP/EE replaces the default when it exists.
* Art. 9 a) "compreendido entre" is modelled both inclusive and exclusive. Inclusive: the four alíneas cover
  every price and agree where they overlap (`art9_cover_inclusive`, `art9_consistent`). Exclusive: exactly the
  point price + premium = upper limit is uncovered (`art9_gap_exclusive`); there a) and d) would give the same
  value, so this is a note, not a finding. Art. 9 b)-d) say "artigo anterior" = art. 8, consistent with a).
* Art. 10 n.º 1 a) "depreciada sucessivamente em 1 % em cada período de 12 meses": the k-th 12-month period
  (k >= 1) carries 0,99^k (compound, `prorogTref`); the linear reading 1 - k % is `prorogTrefLinear`; they differ
  from k = 2 (`art10_readings_differ`). Renewable cogeneration is not addressed by n.º 1, so its Tref is kept.
  Whether the art. 8 limits are computed on the depreciated Tref is not said; all functions take Tref as input.
* "Antecedência mínima de 6 meses" is counted back from the term or the cessation (`mesesAntes`, CC
  279 c)): the last day is the corresponding one, or the end of that month.
* Art. 13 n.º 1 a) uses "superior a 20 MW", art. 10 "MWe"; read as the same threshold. n.º 2 "há menos de um
  ano" is measured at the date of the option communication. Art. 13 n.º 3 a): the start of the 240 months
  (DL 23/2010 art. 5.º n.º 1, not read) is an input; n.º 3 b) duration (DL 23/2010 art. 5.º n.º 2) is a parameter.
* Art. 14 b) shortens the time to carry out the audit to two months; it is silent on the report deadline of
  art. 12 n.º 1 (kept at four months) and on the start of the two months (taken as the art. 12 trigger).
* Art. 15 n.º 6: whether a late programme counts as "não apresentação" is not said; a `Bool` input.
* Judgement facts (DGEG heard, "maior adequação", compliance with DL 23/2010 art. 3.º) are `Bool` inputs.

## Findings
* `art17_deadline_before_platform`: depends on the reading. Art. 17 n.º 1 gives 30 days «a contar da
  data de atribuição da respetiva licença de exploração»; n.º 2 gives 30 days «após a entrada em
  funcionamento da plataforma» to installations already licensed «à data da entrada em vigor da
  presente portaria».
  - If n.º 1 also applies before the platform exists, an installation licensed after the entry into
    force but more than 30 days before the platform starts has a deadline that ends before it can
    register.
  - If the deadline of n.º 1 supposes a working platform, and n.º 2 is the rule for the period
    before it, that installation has 30 days from the start of the platform. No defect. No theorem
    encodes this reading.

## Notes (not findings)
* `art10_small_above_large`: during the at most 120 months of prorogation (240 - 120, arts. 10 n.º 2 and 13 n.º 3)
  the compound factor 0,99^k stays above 0,83, so the <= 20 MWe plant is always better treated; at k = 19 the order
  would flip (`art10_flip_at_19`). The step at exactly 20 MWe (0,99 vs 0,83 in the first year) is a cliff.
* `art5_turbine_cliff`: the default EP/EE drops from 3,70 to 3,12 at 20 MWe, so a gas turbine of exactly 20 MWe
  earns about 16 % less PE than one just below, everything else equal.
* `art13_quarter_after_month`: a <= 20 MW plant never starts the new regime before a > 20 MW plant with the same
  dates, and may start up to three months later (`art13_small_delay_example`).
* Art. 3 n.º 2: the updated Tref for a quarter may be published up to the last day of its first month
  (`art3_deadline_days`), i.e. after the quarter has started.
* Art. 5 n.º 3: the per-type cap table is missing in the DB; the cap is a parameter (not triaged, since the rest
  of the article is a full formula).

## Left out
The update formulas of the annex (art. 3 n.º 1) and the Tref values of art. 2 (inputs here); the content of the
DL 23/2010 provisions referred to.
-/

namespace Law.Acts.Portaria_140_2012.P007

open Law Law.Prazos

/-! ## Article 3.º — quarterly update of the Tref -/

/-- Source: Portaria 140/2012 [decreto] art. 3 n.º 1 (vigor 2012-10-17). Quarter (0..3) of month `m`: the Tref is
updated quarterly, so the value applying in month `m` is the one fixed for its quarter. -/
def quarterOf (m : Nat) : Nat := (m - 1) / 3

/-- Source: Portaria 140/2012 [decreto] art. 3 n.º 1 (vigor 2012-10-17). Tref applying in month `m` of year `y`,
given the quarterly values `vals y q` (computed from Brent, EUR/USD and CPI by the annex formulas). -/
def trefInMonth (vals : Nat → Nat → Nat) (y m : Nat) : Nat := vals y (quarterOf m)

/-- Source: Portaria 140/2012 [decreto] art. 3 n.º 2 (vigor 2012-10-17). Last day for the DGEG despacho with the
updated Tref of quarter `q` of year `y`: end of the quarter's first month. -/
def updateDeadline (y q : Nat) : Date := ⟨y, 3 * q + 1, Date.daysInMonth y (3 * q + 1)⟩

/-- Source: Portaria 140/2012 [decreto] art. 3 n.º 2 (vigor 2012-10-17). Despacho published (on the DGEG site) on
time. -/
def updatePublishedOnTime (pub : Date) (y q : Nat) : Bool := decide (pub ≤ updateDeadline y q)

/-- The publication deadlines are 31 January, 30 April, 31 July and 31 October in every year. -/
theorem art3_deadline_days (y : Nat) :
    updateDeadline y 0 = ⟨y, 1, 31⟩ ∧ updateDeadline y 1 = ⟨y, 4, 30⟩ ∧
    updateDeadline y 2 = ⟨y, 7, 31⟩ ∧ updateDeadline y 3 = ⟨y, 10, 31⟩ := by
  simp [updateDeadline, Date.daysInMonth]

/-! ## Article 5.º — prémio de eficiência -/

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 2 b) (vigor 2012-10-17). PC = 28,71 EUR/MWh, in cents. -/
def pcCents : Nat := 2871

inductive Efficiency | high | efficient
  deriving DecidableEq, Repr

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 2 e) (vigor 2012-10-17). K x 10: 0,5 for high-efficiency,
0,3 for efficient cogeneration. -/
def k10 : Efficiency → Nat
  | .high => 5
  | .efficient => 3

inductive PlantType | gasEngine | gasTurbine | fuelEngine | steamTurbine | combinedCycle | renewable
  deriving DecidableEq, Repr

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 2 f) (vigor 2012-10-17). Default EP/EE x 100 while there is no
EEGO certification; gas turbines split at 20 MWe (`powerKW` in kW). -/
def defaultEpEe100 (t : PlantType) (powerKW : Nat) : Nat :=
  match t with
  | .gasEngine => 286
  | .gasTurbine => if powerKW < 20000 then 370 else 312
  | .fuelEngine => 260
  | .steamTurbine => 500
  | .combinedCycle => 250
  | .renewable => 500

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 2 f) (vigor 2012-10-17). EP/EE x 100: the EEGO-certified ratio
of the previous calendar year, else the default coefficient. -/
def epEe100 (certified : Option Nat) (t : PlantType) (powerKW : Nat) : Nat :=
  certified.getD (defaultEpEe100 t powerKW)

structure PEInput where
  /-- certified primary-energy saving, milli-percent (domain 0 ≤ pep < 100000) -/
  pep : Nat
  /-- net electricity produced in month m, kWh (auxiliary consumption excluded) -/
  eeplKWh : Nat
  eff : Efficiency
  /-- EP/EE x 100 (see `epEe100`) -/
  epee100 : Nat
  /-- n.º 4: meters installed, working and calibrated per the technical guide -/
  metersOk : Bool

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 1 (vigor 2012-10-17). Numerator of PE in cents. -/
def peNum (i : PEInput) : Nat := pcCents * i.pep * i.eeplKWh * k10 i.eff * i.epee100

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 1 (vigor 2012-10-17). Denominator: (1 - PEP) in milli-percent,
kWh -> MWh, K / 10, EP/EE / 100. -/
def peDen (i : PEInput) : Nat := (100000 - i.pep) * 1000 * 10 * 100

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 1 (vigor 2012-10-17). PE of month m, cents (floored). -/
def peRaw (i : PEInput) : Nat := peNum i / peDen i

/-- Source: Portaria 140/2012 [decreto] art. 5 n.º 3, n.º 4 (vigor 2012-10-17). PE paid: capped by the per-type
maximum `cap` (table missing in the DB: parameter), and nil without the metering equipment. -/
def pe (cap : Nat) (i : PEInput) : Nat := if i.metersOk then min (peRaw i) cap else 0

theorem art5_no_meters (cap : Nat) (i : PEInput) (h : i.metersOk = false) : pe cap i = 0 := by
  simp [pe, h]

theorem art5_le_cap (cap : Nat) (i : PEInput) : pe cap i ≤ cap := by
  unfold pe; split <;> omega

/-- High-efficiency PE is exactly 5/3 of the efficient one (before flooring and cap). -/
theorem art5_high_vs_efficient (i : PEInput) :
    3 * peNum { i with eff := .high } = 5 * peNum { i with eff := .efficient } := by
  simp only [peNum, k10]
  generalize pcCents * i.pep * i.eeplKWh = a
  generalize i.epee100 = b
  rw [Nat.mul_assoc a 5 b, Nat.mul_assoc a 3 b, Nat.mul_left_comm 3 a, Nat.mul_left_comm 5 a,
    ← Nat.mul_assoc 3 5 b, ← Nat.mul_assoc 5 3 b]

/-- Cliff at 20 MWe: for a gas turbine with default EP/EE, PEP 10 %, 1000 MWh, high efficiency, the PE falls from
5 901,50 EUR to 4 976,40 EUR when the power goes from 19 999 kW to 20 000 kW. -/
theorem art5_turbine_cliff :
    peRaw ⟨10000, 1000000, .high, epEe100 none .gasTurbine 19999, true⟩ = 590150 ∧
    peRaw ⟨10000, 1000000, .high, epEe100 none .gasTurbine 20000, true⟩ = 497640 := by
  decide

/-! ## Article 6.º — prémio de energia renovável -/

/-- Source: Portaria 140/2012 [decreto] art. 6 n.º 2 c) (vigor 1900-01-01). R = 10 %. -/
def rPct : Nat := 10

/-- Source: Portaria 140/2012 [decreto] art. 6 n.º 1, n.º 2 (vigor 1900-01-01). PR of month m in cents (floored):
Tref (cents/MWh) x R x CR/C (milli-percent, previous year, EEGO-certified) x EEPL (kWh). -/
def prRaw (trefCents crc eeplKWh : Nat) : Nat :=
  trefCents * rPct * crc * eeplKWh / (100 * 100000 * 1000)

/-- PR never exceeds 10 % of Tref x EEPL (reached for a fully renewable fuel mix). -/
theorem art6_le_tenth (t crc e : Nat) (h : crc ≤ 100000) :
    prRaw t crc e ≤ t * rPct * 100000 * e / (100 * 100000 * 1000) :=
  Nat.div_le_div_right (Nat.mul_le_mul (Nat.mul_le_mul (Nat.le_refl _) h) (Nat.le_refl _))

/-! ## Articles 7.º, 8.º, 9.º — prémio de participação no mercado (tenths of a cent per MWh) -/

/-- Source: Portaria 140/2012 [decreto] art. 7 (vigor 1900-01-01). Reference PM = 50 % of Tref; Tref in cents,
result in tenths of a cent. -/
def pmRef (tref : Int) : Int := 5 * tref

/-- Source: Portaria 140/2012 [decreto] art. 8 (vigor 1900-01-01). Lower limit of OMIE price + PM: 0,8 x Tref
(tenths of a cent). -/
def pmLo (tref : Int) : Int := 8 * tref

/-- Source: Portaria 140/2012 [decreto] art. 8 (vigor 1900-01-01). Upper limit of OMIE price + PM: 1,3 x Tref
(tenths of a cent). -/
def pmHi (tref : Int) : Int := 13 * tref

/-- Source: Portaria 140/2012 [decreto] art. 9 a) (vigor 1900-01-01). Case a), "compreendido entre" inclusive. -/
def condAIncl (tref p : Int) : Prop := pmLo tref ≤ p + pmRef tref ∧ p + pmRef tref ≤ pmHi tref
/-- Case a), "compreendido entre" exclusive. -/
def condAExcl (tref p : Int) : Prop := pmLo tref < p + pmRef tref ∧ p + pmRef tref < pmHi tref
/-- Source: Portaria 140/2012 [decreto] art. 9 b) (vigor 1900-01-01). Case b). -/
def condB (tref p : Int) : Prop := p + pmRef tref ≤ pmLo tref
/-- Source: Portaria 140/2012 [decreto] art. 9 c) (vigor 1900-01-01). Case c). -/
def condC (tref p : Int) : Prop := pmHi tref ≤ p
/-- Source: Portaria 140/2012 [decreto] art. 9 d) (vigor 1900-01-01). Case d). -/
def condD (tref p : Int) : Prop := pmHi tref < p + pmRef tref ∧ p < pmHi tref

/-- Source: Portaria 140/2012 [decreto] art. 9 (vigor 1900-01-01). Hourly PM received, given Tref (cents) and the
OMIE day-ahead price `p` (tenths of a cent per MWh). -/
def pmHour (tref p : Int) : Int :=
  if pmHi tref ≤ p then 0
  else if p + pmRef tref ≤ pmLo tref then pmLo tref - p
  else if pmHi tref < p + pmRef tref then pmHi tref - p
  else pmRef tref

/-- Inclusive reading: the four alíneas cover every price. -/
theorem art9_cover_inclusive (tref p : Int) :
    condAIncl tref p ∨ condB tref p ∨ condC tref p ∨ condD tref p := by
  simp only [condAIncl, condB, condC, condD, pmLo, pmHi, pmRef]; omega

/-- Exclusive reading: exactly one point is uncovered, price + reference premium = upper limit. -/
theorem art9_gap_exclusive (tref p : Int) (ht : 0 < tref) :
    ¬ (condAExcl tref p ∨ condB tref p ∨ condC tref p ∨ condD tref p) ↔ p + pmRef tref = pmHi tref := by
  simp only [condAExcl, condB, condC, condD, pmLo, pmHi, pmRef]; omega

/-- `pmHour` gives the value each alínea prescribes whenever that alínea applies (so overlapping alíneas agree). -/
theorem art9_consistent (tref p : Int) (ht : 0 < tref) :
    (condAIncl tref p → pmHour tref p = pmRef tref) ∧ (condB tref p → pmHour tref p = pmLo tref - p) ∧
    (condC tref p → pmHour tref p = 0) ∧ (condD tref p → pmHour tref p = pmHi tref - p) := by
  simp only [condAIncl, condB, condC, condD, pmHour, pmLo, pmHi, pmRef]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> intro h <;> (repeat' split) <;> omega

/-- Below the upper limit, price + premium is clamped to [0,8; 1,3] x Tref. -/
theorem art9_clamped (tref p : Int) (ht : 0 < tref) (hp : p < pmHi tref) :
    pmLo tref ≤ p + pmHour tref p ∧ p + pmHour tref p ≤ pmHi tref := by
  simp only [pmHour, pmLo, pmHi, pmRef] at *; (repeat' split) <;> omega

theorem art9_nonneg (tref p : Int) (ht : 0 ≤ tref) : 0 ≤ pmHour tref p := by
  simp only [pmHour, pmLo, pmHi, pmRef]; (repeat' split) <;> omega

/-- The premium never increases when the market price rises (no perverse incentive across the cases). -/
theorem art9_antitone (tref p q : Int) (ht : 0 ≤ tref) (h : p ≤ q) : pmHour tref q ≤ pmHour tref p := by
  simp only [pmHour, pmLo, pmHi, pmRef]; (repeat' split) <;> omega

/-! ## Article 10.º — prorogation -/

/-- Source: Portaria 140/2012 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Tref (cents/MWh) in the k-th 12-month
period of prorogation (k ≥ 1): non-renewable ≤ 20 MWe: compound 1 % per period; > 20 MWe: x 0,83; renewable:
unchanged. -/
def prorogTref (renewable : Bool) (powerKW k tref : Nat) : Nat :=
  if renewable then tref
  else if powerKW ≤ 20000 then tref * 99 ^ k / 100 ^ k
  else tref * 83 / 100

/-- Source: Portaria 140/2012 [decreto] art. 10 n.º 1 a) (vigor 1900-01-01). Linear reading of "depreciada
sucessivamente em 1 %": 1 - k %. -/
def prorogTrefLinear (renewable : Bool) (powerKW k tref : Nat) : Nat :=
  if renewable then tref
  else if powerKW ≤ 20000 then tref * (100 - k) / 100
  else tref * 83 / 100

theorem art10_readings_differ :
    prorogTref false 10000 2 1000000 = 980100 ∧ prorogTrefLinear false 10000 2 1000000 = 980000 := by
  decide

/-- Throughout the (at most ten) prorogation years the ≤ 20 MWe factor 0,99^k stays above 0,83. -/
theorem art10_small_above_large : ∀ k, k < 11 → 83 * 100 ^ k < 100 * 99 ^ k := by decide

theorem art10_flip_at_19 : 100 * 99 ^ 19 < 83 * 100 ^ 19 := by decide

/-- Source: Portaria 140/2012 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The 120-month term (DL 23/2010 art. 5.º
n.º 1) counted from `regimeStart`. -/
def remunerationTerm (regimeStart : Date) : Date := addMonths regimeStart 120

/-- Source: Portaria 140/2012 [decreto] art. 10 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Prorogation request to DGEG at least six months before the
end of the 120-month term, with notice to EEGO and CUR. -/
def prorogRequestOk (regimeStart request : Date) (toldEEGO toldCUR : Bool) : Bool :=
  decide (request ≤ mesesAntes (remunerationTerm regimeStart) 6) && toldEEGO && toldCUR

/-- The term ends on 28 February 2023: a request of 31 August is late, the last day was 28 August.
-/
example : prorogRequestOk ⟨2013, 2, 28⟩ ⟨2022, 8, 31⟩ true true = false := by decide

/-! ## Articles 11.º and 14.º — CUR communication, existing cogenerations -/

/-- Source: Portaria 140/2012 [decreto] art. 14 (vigor 1900-01-01). Art. 14 applies when the old-regime term had
elapsed at entry into force or expires in the following six months. -/
def art14Applies (entry oldTermEnd : Date) : Bool := decide (oldTermEnd ≤ addMonths entry 6)

structure CurNotice where
  sent : Date
  cessation : Date
  dgegHeard : Bool
  electronic : Bool
  ccEEGO : Bool
  ccDGEG : Bool

/-- Source: Portaria 140/2012 [decreto] art. 11 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01); DL
47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. CUR communication valid: DGEG
heard, electronic, copies to EEGO and DGEG, and six months before cessation, or, under art. 14 a),
within the 30 days following entry into force.
Source: Portaria 140/2012 [decreto] art. 14 a) (vigor 1900-01-01). -/
def curNoticeOk (n : CurNotice) (entry oldTermEnd : Date) : Bool :=
  n.dgegHeard && n.electronic && n.ccEEGO && n.ccDGEG &&
  (if art14Applies entry oldTermEnd then
      decide (entry.toDays ≤ n.sent.toDays ∧ n.sent.toDays ≤ entry.toDays + 30)
    else decide (n.sent ≤ mesesAntes n.cessation 6))

/-! ## Article 12.º — audit -/

inductive AuditTrigger | curCommunication | optionNewRegime | prorogationRequest
  deriving DecidableEq, Repr

structure Audit where
  trigger : AuditTrigger
  /-- date of the triggering event (communication / EEGO informed) -/
  triggerDate : Date
  noticeSent : Date
  noticeElectronic : Bool
  auditDate : Date
  reportDate : Date
  /-- report sent electronically to cogenerator, CUR and DGEG -/
  reportDelivered : Bool
  /-- report concludes on DL 23/2010 art. 3.º -/
  concludes : Bool
  compliant : Bool
  classified : Bool
  goIssued : Bool
  coIssued : Bool

/-- Source: Portaria 140/2012 [decreto] art. 12 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5 (vigor 1900-01-01). Report within
four months of the trigger; audit date notified electronically at least three days before; report delivered;
it concludes on compliance and, if compliant, classifies and issues the guarantee and certificate of origin.
Source: Portaria 140/2012 [decreto] art. 14 b) (vigor 1900-01-01). Under art. 14 the audit is carried out within
two months. -/
def auditOk (a : Audit) (art14 : Bool) : Bool :=
  decide (a.reportDate ≤ addMonths a.triggerDate 4) &&
  (!art14 || decide (a.auditDate ≤ addMonths a.triggerDate 2)) &&
  a.noticeElectronic && decide (a.noticeSent.toDays + 3 ≤ a.auditDate.toDays) &&
  a.reportDelivered && a.concludes &&
  (!a.compliant || (a.classified && a.goIssued && a.coIssued))

/-- With the six-month notice of art. 11 n.º 2 the four-month audit report is due before cessation (example). -/
example : addMonths ⟨2013, 1, 15⟩ 4 < (⟨2013, 7, 15⟩ : Date) := by decide

/-! ## Article 13.º — transition to the new regime -/

/-- First day of the month after `t`. -/
def monthStartAfter (t : Date) : Date := if 12 ≤ t.m then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- First day of the quarter after the one containing `t`. -/
def quarterStartAfter (t : Date) : Date :=
  if 12 < 3 * ((t.m - 1) / 3) + 4 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, 3 * ((t.m - 1) / 3) + 4, 1⟩

def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: Portaria 140/2012 [decreto] art. 13 n.º 1 a), b) (vigor 1900-01-01). Start of the new regime when the
old one ceases (DL 23/2010 art. 33.º n.º 4): > 20 MW from the month after, ≤ 20 MW from the quarter after, the
later of the audit report and the due transition date. -/
def transitionStart (powerKW : Nat) (report due : Date) : Date :=
  if 20000 < powerKW then monthStartAfter (maxDate report due) else quarterStartAfter (maxDate report due)

/-- Source: Portaria 140/2012 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Option under DL 23/2010 art. 34.º: month
after the option communication if the last audit report is less than one year old at that date, else month after
the new report. -/
def optionTransitionStart (option lastReport newReport : Date) : Date :=
  if option < addMonths lastReport 12 then monthStartAfter option else monthStartAfter newReport

/-- Source: Portaria 140/2012 [decreto] art. 13 n.º 3 a), b) (vigor 1900-01-01). End of the new regime:
non-renewable until 240 months from `regimeStart` (under the art. 10 n.º 1 conditions); renewable after
`renewMonths` (DL 23/2010 art. 5.º n.º 2, parameter) from the transition. -/
def newRegimeEnd (renewable : Bool) (regimeStart start : Date) (renewMonths : Nat) : Date :=
  if renewable then addMonths start renewMonths else addMonths regimeStart 240

/-- Source: Portaria 140/2012 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Modulation (art. 4.º) may be chosen at
the transition by plants that had not chosen it under the old regime. -/
def mayOptModulationAtTransition (transits hadModulation : Bool) : Bool := transits && !hadModulation

theorem art13_quarter_after_month (t : Date) (h : t.m ≤ 12) : monthStartAfter t ≤ quarterStartAfter t := by
  obtain ⟨y, m, d⟩ := t
  simp only at h
  show Date.key _ ≤ Date.key _
  simp only [monthStartAfter, quarterStartAfter]
  (repeat' split) <;> simp only [Date.key] <;> omega

/-- ≤ 20 MW vs > 20 MW with a report of 1 January 2013: 1 April vs 1 February. -/
theorem art13_small_delay_example :
    transitionStart 20000 ⟨2013, 1, 1⟩ ⟨2012, 12, 1⟩ = ⟨2013, 4, 1⟩ ∧
    transitionStart 20001 ⟨2013, 1, 1⟩ ⟨2012, 12, 1⟩ = ⟨2013, 2, 1⟩ := by decide

/-! ## Article 15.º — programa previsional -/

/-- Source: Portaria 140/2012 [decreto] art. 15 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Hour limits: 36 h before
the day for the programme, 12 h for changes; adjustable by despacho of the DGEG director-general. -/
structure ProgLimits where
  lead : Nat := 36
  change : Nat := 12

structure Programme where
  /-- absolute hour of submission / start of the day concerned -/
  submitHour : Nat
  dayStartHour : Nat
  /-- hourly injections, one per hour of the day (n.º 5) -/
  hourly : List Nat
  hoursInDay : Nat
  sentToGrid : Bool
  sentToCUR : Bool
  /-- n.º 2 "maior adequação" to actual supply: judgement -/
  bestFit : Bool
  /-- hours of the changes communicated after submission (n.º 3) -/
  changeHours : List Nat

/-- Source: Portaria 140/2012 [decreto] art. 15 n.º 1, n.º 2, n.º 3, n.º 5 (vigor 1900-01-01). Programme valid. -/
def programmeOk (L : ProgLimits) (p : Programme) : Bool :=
  decide (p.submitHour + L.lead ≤ p.dayStartHour) && p.sentToGrid && p.sentToCUR && p.bestFit &&
  decide (p.hourly.length = p.hoursInDay) &&
  p.changeHours.all (fun h => decide (h + L.change ≤ p.dayStartHour))

/-- Source: Portaria 140/2012 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Without a programme the energy of the day
is paid at OMIE prices. -/
def dayPayment (presented : Bool) (regimeValue omieValue : Nat) : Nat :=
  if presented then regimeValue else omieValue

/-! ## Article 17.º — registration on the EEGO platform -/

inductive RegCase | newLicence | licensedAtEntry | ceasedBeforePlatform
  deriving DecidableEq, Repr

/-- Source: Portaria 140/2012 [decreto] art. 17 n.º 1, n.º 2, n.º 3 (vigor 2012-10-17). Which número applies (day
numbers): licensed at entry into force -> n.º 2 (n.º 3 if the old remuneration ceased before the platform
started), otherwise n.º 1. -/
def regCase (licenceDay entryDay : Nat) (ceasedBeforePlatform : Bool) : RegCase :=
  if licenceDay ≤ entryDay then (if ceasedBeforePlatform then .ceasedBeforePlatform else .licensedAtEntry)
  else .newLicence

/-- Source: Portaria 140/2012 [decreto] art. 17 n.º 1, n.º 2, n.º 3 (vigor 2012-10-17). Registration deadline (day
number): 30 days from the licence; 30 days from the platform start; 15 days from the platform start. -/
def regDeadline (c : RegCase) (licenceDay platformDay : Nat) : Nat :=
  match c with
  | .newLicence => licenceDay + 30
  | .licensedAtEntry => platformDay + 30
  | .ceasedBeforePlatform => platformDay + 15

/-- Finding that depends on the reading: if art. 17 n.º 1 also applies before the platform exists, a
plant licensed after entry into force but more than 30 days before the platform starts must register
before it exists. If n.º 2 is the rule for that period, there is no defect. -/
theorem art17_deadline_before_platform (entry licence platform : Nat) (c : Bool)
    (h1 : entry < licence) (h2 : licence + 30 < platform) :
    regDeadline (regCase licence entry c) licence platform < platform := by
  have : ¬ licence ≤ entry := by omega
  simp [regCase, regDeadline, this]; omega

end Law.Acts.Portaria_140_2012.P007
