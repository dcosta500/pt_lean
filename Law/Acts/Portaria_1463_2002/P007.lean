import Law.Common

/-!
# Portaria 1463/2002 (Regulamento de Tarifas do Instituto Portuário do Norte), batch 007

## Articles formalized
* 5 n.º 5: no invoice for amounts below 5,3872 €, paid as cash sale.
* 7 n.º 2 a) and n.º 3: who is subject to TUP/navio (sea-going ships; local craft only above 5 GT) and the
  concession/licence exemption.
* 8: TUP/navio by R = QT/GT (n.os 1-4, 6, with the missing tables U1j, U2j, U3j, Kj as parameters), n.º 5
  (U1P = U2P), n.º 7 (apportionment between successive taxpayers by tonnage).
* 10: n.os 1, 2 (berthing / anchorage formulas, with the missing factor tables as parameters), n.º 5 (avença for
  pleasure / maritime-tourist craft, factor table as parameter), n.os 8, 9 (repair and fishing berths, complete),
  n.º 10 (concession/licence exemption).
* 11: TUP/navio reductions (purpose, green award, regular line, call-count tiers, short distance, cabotage,
  transshipment, outboard berthing 40 %, exclusions of n.º 11, cumulation of n.º 13).
* 14: pilotage reductions (n.º 1 a)-f), n.º 3 pilot late 25 %, cumulation of n.º 4).
* 15: pilotage cancellation fee, 25 % aggravation, hourly fee beyond the maximum duration.
* 16: mooring: 10 % reduction, cancellation fee TAC = 21,2888 € × H, late-start and overtime surcharges.
* 18: 1,5 % on fresh fish sold or valued at auction, paid by the buyer.
* 22 n.os 3-4, 31 n.º 2, 32 n.º 2: invoice / cost + 20 %.
* 23 n.os 3, 5 and 24 n.os 2, 4: equipment on standby (−30 % / −40 %), two standby hours on late notice.
* 25 n.os 4-7: container reductions (70 %, 30 %, 20 %) and hatch covers.
* 28: electricity, reefer power and water supply, with minimum quantities.

## Units and modelling choices
* Money in units of 10⁻⁴ € (`Q4`), because the portaria uses four decimals (5,3872 € = `53872`). Products with
  a rate (`Rate`, milli-percent) are kept exact, scaled by 10⁵ (`reduced`); the portaria gives no rounding rule.
* Formulas with "GT/10" are returned ×10, i.e. in 10⁻⁵ € (`Q5`), so they stay exact.
* "Períodos indivisíveis de vinte e quatro horas" / "hora indivisível" / "hora ou fracção": ceiling of minutes
  divided by 1440 / 60 (`ceilDiv`).
* Cumulative reductions ("são cumulativas", 11 n.º 13, 14 n.º 4) are added, not compounded (the text does not say).
* Non-cumulable cabotage (11 n.º 8, 14 f)): the ship gets the better of cabotage alone, or the regular-line and
  short-distance reductions it otherwise has.
* 11 n.os 2 and 3 both require entry "exclusivamente" for a purpose, so they are one `Purpose` input (exclusive).
* 11 n.º 7 / 14 e) "a partir da sexta escala efectuada nos 365 dias imediatamente anteriores": read as "the current
  call is at least the sixth within the window" (`priorCalls + 1 ≥ 6`).
* 14 n.º 3 (pilot late, 25 %) is added to the n.º 1 reductions; n.º 4 covers only n.º 1, so this is a reading.
* 15 n.º 3: the 25 % aggravation is applied once, whichever and however many of a)-c) occur.
* 16 n.º 5: the delay "por cada hora ou fracção de atraso" is counted from the confirmed hour (reading A); counting
  from the end of the 60/30-minute tolerance is reading B. `mooring_late_readings_differ` shows they differ.
* 23 n.º 5 / 24 n.º 4: the two hours "à ordem" are charged at the standby rate (reduced as in n.º 3 / n.º 2).
* 28: quantities are whole kWh / m³ (no rule on fractions is given).
* Judgment facts (autoridade portuária decisions, "motivos justificados", certificates, conditions of regular line
  defined elsewhere) are `Bool` inputs.

## Findings
* 8 n.º 3 (`art8_n3_literal_overlaps_n2_n4`, `art8_n3_conjunctive_disjoint`; depends on the
  reading): «Sempre que a embarcação ou navio não carregue ou descarregue quaisquer cargas (R = 0),
  ou não embarque nem desembarque passageiros, ... é-lhe aplicada a tarifa de uso do porto nos
  termos do artigo 10.º».
  - If the second «ou» is an independent alternative (`n3Literal`), every call without passenger
    movement, i.e. every pure cargo call, falls under art. 10, which overlaps n.º 4 (0 < R < Kj,
    reduced tariff) and n.º 2 (R ≥ Kj, maximum tariff) and leaves them without object for cargo
    ships.
  - If n.º 3 asks for a call with neither cargo nor passengers (`n3Conjunctive`), there is no
    overlap and the defect disappears. `tupNavioBranch` uses this reading.

## Notes (not findings)
* Missing tables ("ver quadro/tabela/fórmula no documento original"): U1j, U2j/U3j, Kj (8 n.os 2, 4, 6), the
  aggravation table of 8 n.º 12 (with TU3/TU4 of 12.1), FAi/FFi (10 n.os 1-2), formula and table of 10 n.º 3,
  formula of 10 n.º 4, the factors of 10 n.º 6, fees per GT class (16 n.º 1), equipment tables (22-24), container
  tables (25 n.os 2-3). Parameters where the surrounding rule is formalized; 8 n.º 12 and 10 n.os 3-4 left out.
* 8 n.º 5 (U1P = U2P): for passenger ships with 0 < R < KP, URP = U1P·GT + U3P·QT ≥ U1P·GT, so a passenger
  call below the reference value never pays less than one above it (`passenger_reduced_ge_max`), strictly more if
  U3P > 0. Whether U3P > 0 is in the missing table, so this is only a note.
* 28 n.º 4: the anchorage water rate (5,3872 €/m³) equals the art. 5 invoice threshold; a reefer hour (1,6120 €)
  is below it and is paid as cash sale, while every minimum supply of 28 n.os 1, 3, 4 is invoiced
  (`reefer_hour_cash_sale`, `minimum_supplies_invoiced`).
* 11: cabotage (7,5 %) equals regular line + short distance (5 % + 2,5 %) (`art11_cabotage_ties`); in 14 the
  cabotage reduction never beats regular line alone (10 %) (`art14_cabotage_dominated`).

## Left out
* 5 n.os 1-4, 7 n.º 1, 8 n.os 8-11, 10 n.º 7, 11 n.º 1, 15 n.º 1, 16 n.º 3, 22 n.º 2, 23 n.os 2, 4,
  24 n.º 3, 25 n.os 1, 8, 28 n.os 5-6, 31 n.os 1, 3, 32 n.º 1 (procedure / referrals with no
  decidable content).
* 7 n.º 2 b): TUP/carga, charged by tonne or cargo unit under art. 12, which is not in this batch.
* 8 n.º 12, 10 n.os 3-4, 16 n.º 1, 22 n.º 1, 23 n.º 1, 24 n.º 1 and 25 n.os 2-3: their formula or
  table is missing.
* 11 n.º 10 and 14 n.º 2 (tankers with segregated ballast: the reduced GT is the `gt` given).
* 11 n.º 5 retroactivity to the first civil year of a line (needs the line's call history, left as
  the `regularLine` input).
-/

namespace Law.Acts.Portaria_1463_2002.P007

open Law

/-- Money in units of 10⁻⁴ €. -/
abbrev Q4 := Int
/-- Money in units of 10⁻⁵ €. -/
abbrev Q5 := Int

/-- Ceiling division (indivisible periods). -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Amount `x` reduced by rate `r` (milli-percent), scaled by 10⁵ (exact). -/
def reduced (x : Int) (r : Rate) : Int := x * (100000 - r)

/-- `x` if `b`, else 0. -/
def when (b : Bool) (x : Rate) : Rate := if b then x else 0

theorem when_bounds (b : Bool) (x : Rate) (h : 0 ≤ x) : 0 ≤ when b x ∧ when b x ≤ x := by
  simp only [Rate] at *
  cases b <;> simp [when] <;> omega

/-! ## Art. 5 — invoicing threshold -/

/-- Source: Portaria 1463/2002 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Threshold 5,3872 € below which no invoice is issued. -/
def invoiceThreshold : Q4 := 53872

/-- Source: Portaria 1463/2002 [corpo] art. 5 n.º 5 (vigor 1900-01-01). An invoice is issued iff the amount is at least 5,3872 €; otherwise cash sale right after the service. -/
def invoiceIssued (amount : Q4) : Bool := decide (amount ≥ invoiceThreshold)

/-! ## Art. 7 — subjects of TUP/navio -/

inductive CraftKind where
  | seagoing      -- navios e embarcações que entrem na zona do porto
  | localCraft    -- tráfego fluvial e local, pesca, marítimo-turísticas, rebocadores
  deriving DecidableEq, Repr

/-- Source: Portaria 1463/2002 [corpo] art. 7 n.º 2 a) (vigor 1900-01-01). TUP/navio applies to every ship entering the port and to local craft above 5 GT. -/
def tupNavioApplies (k : CraftKind) (gt : Nat) : Bool :=
  match k with
  | .seagoing => true
  | .localCraft => decide (gt > 5)

/-- Source: Portaria 1463/2002 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Arts. 8-10 fees are always due unless a concession contract or licence exempts. -/
def arts8to10Due (exemptByConcessionOrLicence : Bool) : Bool := !exemptByConcessionOrLicence

/-! ## Art. 8 — TUP/navio by R = QT/GT -/

/-- Per-ship-type parameters of art. 8 (tables missing from the DB). `kMilli` is Kj in thousandths. -/
structure Art8Params where
  u1 : Q4      -- U1j, € per GT
  u2 : Q4      -- U2j, € per GT
  u3 : Q4      -- U3j, € per tonne
  kMilli : Nat -- Kj × 1000

/-- A call: gross tonnage, cargo moved (t), passengers embarked or disembarked. -/
structure Call where
  gt : Nat
  qt : Nat
  passengers : Nat

inductive Art8Branch where
  | art10      -- n.º 3: charged under art. 10
  | maximum    -- n.º 2: R ≥ Kj
  | reduced    -- n.º 4: 0 < R < Kj
  deriving DecidableEq, Repr

/-- R ≥ Kj, i.e. QT/GT ≥ Kj, compared exactly as 1000·QT ≥ Kmilli·GT. -/
def rAtLeastK (p : Art8Params) (c : Call) : Bool := decide (1000 * c.qt ≥ p.kMilli * c.gt)

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Literal (disjunctive) condition: no cargo, or no passengers. -/
def n3Literal (c : Call) : Bool := c.qt == 0 || c.passengers == 0

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Conjunctive reading: neither cargo nor passengers. -/
def n3Conjunctive (c : Call) : Bool := c.qt == 0 && c.passengers == 0

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Condition of the reduced tariff: 0 < R < Kj. -/
def n4Applies (p : Art8Params) (c : Call) : Bool := c.qt > 0 && !rAtLeastK p c

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Condition of the maximum tariff: R ≥ Kj. -/
def n2Applies (p : Art8Params) (c : Call) : Bool := rAtLeastK p c

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.os 1-4 (vigor 1900-01-01). Branch selection, conjunctive reading of n.º 3. -/
def tupNavioBranch (p : Art8Params) (c : Call) : Art8Branch :=
  if n3Conjunctive c then .art10
  else if rAtLeastK p c then .maximum
  else .reduced

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.os 2 e 4 (vigor 1900-01-01). TUP/navio amount: U1j·GT at maximum, U2j·GT + U3j·QT reduced; `none` when art. 10 applies. -/
def tupNavio (p : Art8Params) (c : Call) : Option Q4 :=
  match tupNavioBranch p c with
  | .art10 => none
  | .maximum => some (p.u1 * c.gt)
  | .reduced => some (p.u2 * c.gt + p.u3 * c.qt)

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Passenger ships: maximum and minimum unit rates are equal. -/
def passengerParamsOk (p : Art8Params) : Prop := p.u1 = p.u2

/-- Source: Portaria 1463/2002 [corpo] art. 8 n.º 7 (vigor 1900-01-01). Share of the total TUP/navio for a taxpayer who moved `t` of `total` tonnes, as numerator over `total` (exact pro rata). -/
def apportionNumerator (tup : Q4) (t : Nat) : Int := tup * t

/-- Finding (depends on the reading): if the second «ou» of n.º 3 is an independent alternative,
n.º 3 overlaps n.º 4 and n.º 2 for cargo calls without passengers. If n.º 3 asks for neither cargo
nor passengers, there is no overlap (`art8_n3_conjunctive_disjoint`). -/
theorem art8_n3_literal_overlaps_n2_n4 :
    ∃ p c, n3Literal c = true ∧ n4Applies p c = true ∧
    ∃ c', n3Literal c' = true ∧ n2Applies p c' = true ∧ c'.qt > 0 := by
  refine ⟨⟨100, 50, 10, 1000⟩, ⟨1000, 500, 0⟩, by decide, by decide, ⟨1000, 2000, 0⟩, by decide, by decide, by decide⟩

/-- On the conjunctive reading, n.º 3 never overlaps n.º 2 (with Kj > 0) or n.º 4. -/
theorem art8_n3_conjunctive_disjoint (p : Art8Params) (c : Call) (hk : p.kMilli > 0) (hgt : c.gt > 0) :
    n3Conjunctive c = true → n4Applies p c = false ∧ n2Applies p c = false := by
  intro h
  simp [n3Conjunctive] at h
  obtain ⟨hq, _⟩ := h
  have : ¬ (p.kMilli * c.gt ≤ 1000 * c.qt) := by
    rw [hq]; have := Nat.mul_pos hk hgt; omega
  have hm := Nat.mul_pos hk hgt
  simp [n4Applies, n2Applies, rAtLeastK, hq]
  omega

/-- Note: with U1P = U2P, the reduced passenger tariff is never below the maximum one. -/
theorem passenger_reduced_ge_max (p : Art8Params) (h : passengerParamsOk p) (hu3 : p.u3 ≥ 0) (c : Call) :
    p.u2 * c.gt + p.u3 * c.qt ≥ p.u1 * c.gt := by
  unfold passengerParamsOk at h
  rw [h]
  have : p.u3 * (c.qt : Int) ≥ 0 := Int.mul_nonneg hu3 (Int.natCast_nonneg _)
  simp only [Q4] at *
  omega

/-! ## Art. 10 — time-based TUP/navio and avenças -/

/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 1 (vigor 1900-01-01). UA1 = 0,4264 € per 24 h berthed. -/
def ua1 : Q4 := 4264
/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 2 (vigor 1900-01-01). UF1 = 0,2184 € per 24 h at anchor. -/
def uf1 : Q4 := 2184
/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 5 (vigor 1900-01-01). UV2 = 0,0832 € daily avença rate per m² of water. -/
def uv2 : Q4 := 832
/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 8 (vigor 1900-01-01). UE2 = 0,3120 € daily, ships under repair. -/
def ue2 : Q4 := 3120
/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 9 (vigor 1900-01-01). UE4 = 0,2704 € daily, fishing vessels at waiting berths. -/
def ue4 : Q4 := 2704

/-- Indivisible 24-hour periods in a stay of `minutes`. -/
def periods24 (minutes : Nat) : Nat := ceilDiv minutes 1440

/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Berthed: Σ UA1 × TAi × FAi × GT/10, intervals given as (TAi, FAi in thousandths); result in 10⁻⁸ € (×10 for GT/10, ×1000 for the factor). -/
def berthed (gt : Nat) (intervals : List (Nat × Nat)) : Int :=
  (intervals.map (fun (t, f) => ua1 * t * f * gt)).foldl (· + ·) 0

/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 2 (vigor 1900-01-01). At anchor, armed for voyage: Σ TFi × FFi × UF1 × GT/10, same scaling as `berthed`. -/
def anchored (gt : Nat) (intervals : List (Nat × Nat)) : Int :=
  (intervals.map (fun (t, f) => uf1 * t * f * gt)).foldl (· + ·) 0

/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Avença: UV2 × TVi × FVi × S, FVi in thousandths, S in m² (LOA × beam); result in 10⁻⁷ €. -/
def avencaRecreio (tvDays fvMilli areaM2 : Nat) : Int := uv2 * tvDays * fvMilli * areaM2

/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 8 (vigor 1900-01-01). Repair: UE2 × TE × GT/10, TE in indivisible 24 h; result in 10⁻⁵ €. -/
def repairFee (gt minutes : Nat) : Q5 := ue2 * periods24 minutes * gt

/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 9 (vigor 1900-01-01). Fishing at waiting berth (active, registered in port): UE4 × TE × GT/10; result in 10⁻⁵ €. -/
def fishingBerthFee (gt minutes : Nat) (activeAndRegistered : Bool) : Option Q5 :=
  if activeAndRegistered then some (ue4 * periods24 minutes * gt) else none

/-- Source: Portaria 1463/2002 [corpo] art. 10 n.º 10 (vigor 1900-01-01). Art. 10 fees always due unless exempted by concession or licence. -/
def art10Due (exemptByConcessionOrLicence : Bool) : Bool := !exemptByConcessionOrLicence

/-- One minute over a 24-hour period already costs a full extra period. -/
theorem repair_cliff (gt : Nat) : repairFee gt 1441 = 2 * repairFee gt 1440 := by
  simp only [repairFee, periods24, ceilDiv, ue2, Q4, Q5]
  have h1 : (1441 + 1440 - 1) / 1440 = 2 := by decide
  have h2 : (1440 + 1440 - 1) / 1440 = 1 := by decide
  rw [h1, h2]; push_cast; omega

/-! ## Art. 11 — TUP/navio reductions -/

inductive Purpose where
  | none
  | cleaningEtc     -- n.º 2: limpeza, resíduos, desgaseificação, aprestamento, desmantelamento, agulhas
  | supplies        -- n.º 3: mantimentos, aguada, combustíveis, lubrificantes, sobressalentes
  deriving DecidableEq, Repr

structure TupRedInput where
  purpose : Purpose
  greenAwardTanker : Bool      -- n.º 4 (requested, requirements met)
  regularLine : Bool           -- n.º 5 conditions met in the previous 365 days
  eligibleType : Bool          -- n.º 6 ship type and kept name
  priorCalls : Nat             -- calls in the 365 days before this one
  shortSea : Bool              -- n.º 7, requested
  cabotage : Bool              -- n.º 8, requested
  transshipment : Bool         -- n.º 9, requested

/-- Source: Portaria 1463/2002 [corpo] art. 11 n.º 6 (vigor 1900-01-01). Call-count tiers: 6-11 → 2,5 %, 12-17 → 5 %, 18+ → 7,5 %. -/
def callTier11 (n : Nat) : Rate :=
  if n ≥ 18 then 7500 else if n ≥ 12 then 5000 else if n ≥ 6 then 2500 else 0

/-- Source: Portaria 1463/2002 [corpo] art. 11 n.os 2 e 3 (vigor 1900-01-01). 10 % for exclusive entry for cleaning etc. or for supplies. -/
def purposeRed (p : Purpose) : Rate := when (p != .none) 10000

/-- Source: Portaria 1463/2002 [corpo] art. 11 n.os 4-9 e 13 (vigor 1900-01-01). Reductions of n.os 4-9 (added; cabotage not cumulable with short-sea or regular line: the better alternative). -/
def tupRed4to9 (i : TupRedInput) : Rate :=
  when i.greenAwardTanker 5000 + when i.eligibleType (callTier11 i.priorCalls)
  + max (when i.regularLine 5000 + when (i.shortSea && decide (i.priorCalls + 1 ≥ 6)) 2500) (when i.cabotage 7500)
  + when i.transshipment 10000

inductive ParcelKind where
  | art8Base         -- n.os 1-6 of art. 8
  | art8Aggravated   -- n.º 12 of art. 8
  | art10Time        -- n.os 1-3 of art. 10
  deriving DecidableEq, Repr

/-- Source: Portaria 1463/2002 [corpo] art. 11 n.os 11, 12 e 13 (vigor 1900-01-01). Total reduction of a parcel: n.os 2-3 always; n.os 4-9 not on art. 8 n.º 12 or art. 10 n.os 1-3 parcels; 40 % for outboard berthing on art. 10 n.º 1 parcels. -/
def tupRedTotal (k : ParcelKind) (i : TupRedInput) (outboardBerthed : Bool) : Rate :=
  purposeRed i.purpose + when (k == .art8Base) (tupRed4to9 i) + when (k == .art10Time && outboardBerthed) 40000

theorem callTier11_monotone : ∀ a b : Fin 40, a ≤ b → callTier11 a ≤ callTier11 b := by decide

theorem callTier11_bounds (n : Nat) : 0 ≤ callTier11 n ∧ callTier11 n ≤ 7500 := by
  unfold callTier11; simp only [Rate]; split <;> (try split) <;> (try split) <;> decide

theorem tupRed4to9_bounds (i : TupRedInput) : 0 ≤ tupRed4to9 i ∧ tupRed4to9 i ≤ 30000 := by
  have ht := callTier11_bounds i.priorCalls
  have h1 := when_bounds i.greenAwardTanker 5000 (by decide)
  have h2 := when_bounds i.eligibleType (callTier11 i.priorCalls) ht.1
  have h3 := when_bounds i.regularLine 5000 (by decide)
  have h4 := when_bounds (i.shortSea && decide (i.priorCalls + 1 ≥ 6)) 2500 (by decide)
  have h5 := when_bounds i.cabotage 7500 (by decide)
  have h6 := when_bounds i.transshipment 10000 (by decide)
  unfold tupRed4to9
  simp only [Rate] at *
  omega

/-- The total reduction on any parcel stays at or below 50 % (30 % + 10 % on an art. 8 parcel; 40 % + 10 % on an
art. 10 n.º 1 parcel berthed outboard). -/
theorem tupRedTotal_le (k : ParcelKind) (i : TupRedInput) (o : Bool) : tupRedTotal k i o ≤ 50000 := by
  have h0 := tupRed4to9_bounds i
  have h1 := when_bounds (i.purpose != .none) 10000 (by decide)
  have h2 := when_bounds (k == .art8Base) (tupRed4to9 i) h0.1
  have h3 := when_bounds (k == .art10Time && o) 40000 (by decide)
  unfold tupRedTotal purposeRed
  simp only [Rate] at *
  cases k <;> simp_all [when] <;> omega

/-- Cabotage (7,5 %) ties with regular line + short sea (5 % + 2,5 %). -/
theorem art11_cabotage_ties (i : TupRedInput) (hr : i.regularLine = true) (hs : i.shortSea = true)
    (hn : i.priorCalls ≥ 5) :
    tupRed4to9 i = tupRed4to9 { i with cabotage := false } := by
  have : decide (i.priorCalls + 1 ≥ 6) = true := by simp; omega
  simp only [tupRed4to9, hr, hs, this, when]
  cases i.cabotage <;> simp <;> rfl

/-! ## Art. 14 — pilotage reductions -/

structure PilotRedInput where
  cleaningEtc : Bool      -- a)
  greenAwardTanker : Bool -- b)
  regularLine : Bool      -- c)
  eligibleType : Bool     -- d)
  priorCalls : Nat
  shortSea : Bool         -- e)
  cabotage : Bool         -- f)
  pilotLateMinutes : Nat  -- n.º 3

/-- Source: Portaria 1463/2002 [corpo] art. 14 n.º 1 d) (vigor 1900-01-01). Pilotage call tiers: 6-11 → 5 %, 12-17 → 10 %, 18+ → 15 %. -/
def callTier14 (n : Nat) : Rate :=
  if n ≥ 18 then 15000 else if n ≥ 12 then 10000 else if n ≥ 6 then 5000 else 0

/-- Source: Portaria 1463/2002 [corpo] art. 14 n.os 1 e 4 (vigor 1900-01-01). Reductions a)-f), added; f) not cumulable with c) or e) (better alternative). -/
def pilotRed1 (i : PilotRedInput) : Rate :=
  when i.cleaningEtc 5000 + when i.greenAwardTanker 5000 + when i.eligibleType (callTier14 i.priorCalls)
  + max (when i.regularLine 10000 + when (i.shortSea && decide (i.priorCalls + 1 ≥ 6)) 2500) (when i.cabotage 7500)

/-- Source: Portaria 1463/2002 [corpo] art. 14 n.º 3 (vigor 1900-01-01). 25 % if the pilot boards more than 30 minutes late (added to n.º 1, reading). -/
def pilotRedTotal (i : PilotRedInput) : Rate :=
  pilotRed1 i + when (decide (i.pilotLateMinutes > 30)) 25000

/-- In art. 14 a regular-line ship never gains from cabotage. -/
theorem art14_cabotage_dominated (i : PilotRedInput) (h : i.regularLine = true) :
    pilotRed1 i = pilotRed1 { i with cabotage := false } := by
  have h4 := when_bounds (i.shortSea && decide (i.priorCalls + 1 ≥ 6)) 2500 (by decide)
  simp only [pilotRed1, h]
  generalize when (i.shortSea && decide (i.priorCalls + 1 ≥ 6)) 2500 = x at h4 ⊢
  simp only [Rate] at *
  cases i.cabotage <;> simp [when] <;> omega

theorem callTier14_bounds (n : Nat) : 0 ≤ callTier14 n ∧ callTier14 n ≤ 15000 := by
  unfold callTier14; simp only [Rate]; split <;> (try split) <;> (try split) <;> decide

/-- Maximum combined pilotage reduction: 5 + 5 + 15 + 12,5 (n.º 1) + 25 (n.º 3) = 62,5 %. -/
theorem pilotRedTotal_le (i : PilotRedInput) : pilotRedTotal i ≤ 62500 := by
  have ht := callTier14_bounds i.priorCalls
  have h1 := when_bounds i.cleaningEtc 5000 (by decide)
  have h2 := when_bounds i.greenAwardTanker 5000 (by decide)
  have h3 := when_bounds i.eligibleType (callTier14 i.priorCalls) ht.1
  have h4 := when_bounds i.regularLine 10000 (by decide)
  have h5 := when_bounds (i.shortSea && decide (i.priorCalls + 1 ≥ 6)) 2500 (by decide)
  have h6 := when_bounds i.cabotage 7500 (by decide)
  have h7 := when_bounds (decide (i.pilotLateMinutes > 30)) 25000 (by decide)
  unfold pilotRedTotal pilotRed1
  simp only [Rate] at *
  omega

/-! ## Art. 15 — pilotage: cancellation, aggravation, excess time -/

/-- Source: Portaria 1463/2002 [corpo] art. 15 n.os 2 e 4 (vigor 1900-01-01). Fixed fee 215,3840 € (cancellation; per excess hour). -/
def pilotFixedFee : Q4 := 2153840

/-- Source: Portaria 1463/2002 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Cancellation/alteration fee when notice is under two hours (`none` = no notice); cumulative with services actually rendered. -/
def pilotCancelFee (noticeMinutes : Option Nat) : Q4 :=
  match noticeMinutes with
  | some m => if m ≥ 120 then 0 else pilotFixedFee
  | none => pilotFixedFee

/-- Source: Portaria 1463/2002 [corpo] art. 15 n.º 3 (vigor 1900-01-01). 25 % aggravation if a) compass adjustment, b) ship leaves >30 min after confirmed hour with pilot timely aboard, or c) manoeuvre only by tugs; result scaled by 10⁵. -/
def pilotAggravated (base : Q4) (compass : Bool) (shipLateMinutes : Nat) (pilotTimely : Bool) (tugsOnly : Bool) : Int :=
  if compass || (pilotTimely && shipLateMinutes > 30) || tugsOnly then base * 125000 else base * 100000

/-- Source: Portaria 1463/2002 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Additional 215,3840 € per indivisible hour beyond the maximum duration of art. 13 n.º 2 (a parameter: that table is missing). -/
def pilotExcessFee (durationMinutes maxMinutes : Nat) : Q4 :=
  pilotFixedFee * ceilDiv (durationMinutes - maxMinutes) 60

/-! ## Art. 16 — mooring and unmooring -/

inductive MooringOp where
  | mooring | other   -- other: desamarração, correr ao longo do cais, mudanças
  deriving DecidableEq, Repr

/-- Source: Portaria 1463/2002 [corpo] art. 16 n.º 4 (vigor 1900-01-01). TAC unit 21,2888 € per man. -/
def tacUnit : Q4 := 212888

/-- Source: Portaria 1463/2002 [corpo] art. 16 n.º 2 (vigor 1900-01-01). 10 % reduction if the team is more than 30 minutes late; scaled by 10⁵. -/
def mooringFee (base : Q4) (teamLateMinutes : Nat) : Int :=
  reduced base (if teamLateMinutes > 30 then 10000 else 0)

/-- Source: Portaria 1463/2002 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Cancellation: after the scheduled start, charged as performed (`base`); otherwise TAC = 21,2888 € × H when notice is under two hours. -/
def mooringCancelFee (base : Q4) (men : Nat) (noticeMinutes : Int) : Q4 :=
  if noticeMinutes < 0 then base
  else if noticeMinutes < 120 then tacUnit * men else 0

/-- Source: Portaria 1463/2002 [corpo] art. 16 n.º 5 (vigor 1900-01-01). Tolerance: 60 min for mooring, 30 min otherwise. -/
def tolerance : MooringOp → Nat
  | .mooring => 60
  | .other => 30

/-- Source: Portaria 1463/2002 [corpo] art. 16 n.º 5 (vigor 1900-01-01). Late start with staff present, reading A (delay from the confirmed hour): 25 % of the class fee per hour or fraction; in hundredths of `base`. -/
def lateStartA (op : MooringOp) (base : Q4) (delayMinutes : Nat) : Int :=
  if delayMinutes > tolerance op then base * 25 * ceilDiv delayMinutes 60 else 0

/-- Source: Portaria 1463/2002 [corpo] art. 16 n.º 5 (vigor 1900-01-01). Reading B: delay counted after the tolerance. -/
def lateStartB (op : MooringOp) (base : Q4) (delayMinutes : Nat) : Int :=
  if delayMinutes > tolerance op then base * 25 * ceilDiv (delayMinutes - tolerance op) 60 else 0

/-- Source: Portaria 1463/2002 [corpo] art. 16 n.º 6 (vigor 1900-01-01). Overtime beyond two hours from the effective start: 25 % per hour or fraction; in hundredths of `base`. -/
def overtime (base : Q4) (durationMinutes : Nat) : Int :=
  base * 25 * ceilDiv (durationMinutes - 120) 60

theorem mooring_late_readings_differ (base : Q4) (h : base > 0) :
    lateStartA .mooring base 61 = 2 * lateStartB .mooring base 61 ∧ lateStartB .mooring base 61 > 0 := by
  simp only [Q4] at *
  simp [lateStartA, lateStartB, tolerance, ceilDiv]; omega

theorem overtime_zero_within_two_hours (base : Q4) (d : Nat) (h : d ≤ 120) : overtime base d = 0 := by
  simp [overtime, ceilDiv, Nat.sub_eq_zero_of_le h]

/-! ## Art. 18 — fish -/

/-- Source: Portaria 1463/2002 [corpo] art. 18 (vigor 1900-01-01). 1,5 % of the value of fresh fish sold or valued at auction, due by the buyer; value in cents, result in 10⁻⁵ €. -/
def fishFee (valueCents : Cents) : Q5 := valueCents * 15

/-! ## Arts. 22, 31, 32 — invoice or cost plus 20 % -/

/-- Source: Portaria 1463/2002 [corpo] art. 22 n.os 3 e 4 (vigor 1900-01-01). Provider invoice, or repair cost (except normal wear) of equipment operated by the user, plus 20 %; cents in, 10⁻⁴ € out. -/
def equipmentPassThrough (cents : Cents) (normalWear : Bool) : Q4 := if normalWear then 0 else cents * 120

/-- Source: Portaria 1463/2002 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Waste collection by a provider: invoice plus 20 %; cents in, 10⁻⁴ € out. -/
def wastePassThrough (cents : Cents) : Q4 := cents * 120

/-- Source: Portaria 1463/2002 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Services not in the regulations: cost plus 20 %; cents in, 10⁻⁴ € out. -/
def otherServiceCharge (cents : Cents) : Q4 := cents * 120

/-! ## Arts. 23, 24 — equipment on standby -/

/-- Source: Portaria 1463/2002 [corpo] art. 23 n.os 3 e 5 (vigor 1900-01-01). Maritime equipment on standby: rate −30 % per hour; late notice → two standby hours. Scaled by 10⁵. -/
def maritimeStandby (hourly : Q4) (standbyHours : Nat) (noticeOk : Bool) : Int :=
  reduced hourly 30000 * (standbyHours + if noticeOk then 0 else 2)

/-- Source: Portaria 1463/2002 [corpo] art. 24 n.os 2 e 4 (vigor 1900-01-01). Land equipment on standby: rate −40 % per hour; late notice → two standby hours. Scaled by 10⁵. -/
def landStandby (hourly : Q4) (standbyHours : Nat) (noticeOk : Bool) : Int :=
  reduced hourly 40000 * (standbyHours + if noticeOk then 0 else 2)

/-! ## Art. 25 — containers -/

/-- Source: Portaria 1463/2002 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Ship's or external gear authorised: 70 % reduction on the n.º 2 rate; scaled by 10⁵. -/
def ownGearRate (n2Rate : Q4) : Int := reduced n2Rate 70000

/-- Source: Portaria 1463/2002 [corpo] art. 25 n.º 5 (vigor 1900-01-01). Land in, land out without shipment: embark rate −30 %; scaled by 10⁵. -/
def landInOutRate (embark : Q4) : Int := reduced embark 30000

/-- Source: Portaria 1463/2002 [corpo] art. 25 n.º 6 (vigor 1900-01-01). Transshipment (no exit, no cargo handling): (disembark + embark) −20 %; scaled by 10⁵. -/
def transshipRate (disembark embark : Q4) : Int := reduced (disembark + embark) 20000

/-- Source: Portaria 1463/2002 [corpo] art. 25 n.º 7 (vigor 1900-01-01). Hatch cover movement: same rate as on-board restow of a loaded container. -/
def hatchCoverRate (restowLoaded : Q4) : Q4 := restowLoaded

/-! ## Art. 28 — electricity and water -/

/-- Source: Portaria 1463/2002 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Electricity to ships at quay: 0,3328 €/kWh, minimum 100 kWh. -/
def electricityFee (kwh : Nat) : Q4 := 3328 * max kwh 100

/-- Source: Portaria 1463/2002 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Reefer power: 1,6120 € per container and indivisible hour. -/
def reeferFee (containers minutes : Nat) : Q4 := 16120 * containers * ceilDiv minutes 60

/-- Source: Portaria 1463/2002 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Water at quay: 2,8288 €/m³, minimum 10 m³. -/
def quayWaterFee (m3 : Nat) : Q4 := 28288 * max m3 10

/-- Source: Portaria 1463/2002 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Water at anchorage: 5,3872 €/m³, minimum 50 m³. -/
def anchorWaterFee (m3 : Nat) : Q4 := 53872 * max m3 50

theorem reefer_hour_cash_sale : invoiceIssued (reeferFee 1 60) = false := by decide

theorem minimum_supplies_invoiced (k w a : Nat) :
    invoiceIssued (electricityFee k) = true ∧ invoiceIssued (quayWaterFee w) = true ∧
    invoiceIssued (anchorWaterFee a) = true := by
  simp only [invoiceIssued, electricityFee, quayWaterFee, anchorWaterFee, invoiceThreshold, decide_eq_true_eq, Q4]
  omega

end Law.Acts.Portaria_1463_2002.P007
