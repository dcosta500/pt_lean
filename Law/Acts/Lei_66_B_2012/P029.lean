import Law.Common

/-!
# Lei 66-B/2012 (Orçamento do Estado para 2013), batch 029: transport documents, surcharge on ISP

## Articles formalized
* art. 201 (regime transitório, DL 147/2003): taxpayers bound by art. 1 of DL 147/2003 may use, up to 2013-12-31,
  transport documents printed under the regime in force until 2013-05-01; the communication duty of art. 5 of that
  decree-law still applies.
* art. 210 (adicional ao ISP): the 2013 surcharge per litre (0,005 € gasoline; 0,0025 € road diesel and coloured and
  marked diesel), the 30 000 000 € yearly ceiling on the fund's revenue, and the 3 % retention for the AT.

## Modelling choices and readings
* Art. 201: "até 31 de dezembro de 2013" is inclusive. Being covered by art. 1 of DL 147/2003, having printed the
  document under the earlier regime, and having met the art. 5 communication duty are `Bool` inputs (those provisions
  are not encoded here). The article only grants a permission; it says nothing about use after the deadline, which is
  modelled as "not covered by this permission" (`usePermitted` is `false`).
* Art. 210: the surcharge is stored in units of 10⁻⁴ euro per litre (0,005 € = 50, 0,0025 € = 25); the rate is `none`
  for other fuels and for years other than 2013 (n.º 1 "Mantém-se em vigor em 2013"). Revenue amounts are in units of
  10⁻⁶ euro so that the 3 % retention is exact.
* Art. 210 n.ºs 1 and 3: the text does not say whether the 30 000 000 € ceiling of n.º 1 applies to the product before
  or after the 3 % retention of n.º 3 (which is a share of "produto do adicional", the whole product). Reading A
  (default): the fund receives the net product (97 %) up to the ceiling. Reading B: the ceiling caps the share of the
  product allotted to the fund, and the 3 % comes off that share. They agree when the product does not exceed the
  ceiling (`readings_agree_below_cap`), B never gives more than A (`readingB_le_readingA`), and they differ above it
  (`readings_differ`). The destination of any excess over the ceiling is not stated; it is left out. This is an
  ambiguity of application, not reported as a finding.
* Year-over-year (read from the DB this session): Lei 64-B/2011 art. 135 (2012) had the same per-litre amounts and
  ceiling, but the retention was "entre 2 % e 3 %" fixed by despacho; Lei 83-C/2013 art. 196 (2014) keeps the same
  amounts, ceiling and a fixed 3 %. `rates_same_2012_2013_2014` and `retention_2013_within_2012_range` state this.
  Note: the 2013 n.º 3 drops the words "a qual constitui sua receita própria" that both the 2012 and 2014 texts have;
  the destination of the 3 % is therefore not stated in 2013 (a drafting difference, no rule to compute).
* Art. 210 n.º 2 (the surcharge is part of the unit rates fixed under art. 92 n.º 1 of the Código dos IEC) is a
  qualification with no number; it is not encoded.

## Findings
None.
-/

namespace Law.Acts.Lei_66_B_2012.P029

open Law

/-! ### Art. 201 -/

/-- Last day on which old-regime transport documents may be used. -/
def oldDocumentsDeadline : Date := ⟨2013, 12, 31⟩

/-- Source: Lei 66-B/2012 [corpo] art. 201 (vigor 1900-01-01). A taxpayer bound by art. 1 of DL 147/2003 may use a
transport document printed under the regime in force until 2013-05-01 on a date up to 2013-12-31 inclusive. -/
def usePermitted (abrangidoArt1 impressoRegimeAnterior : Bool) (dataUso : Date) : Bool :=
  abrangidoArt1 && impressoRegimeAnterior && decide (dataUso ≤ oldDocumentsDeadline)

/-- Source: Lei 66-B/2012 [corpo] art. 201 (vigor 1900-01-01). Use is lawful under the transitional rule only if it is
permitted and the communication duty of art. 5 of DL 147/2003 ("sem prejuízo") is also met. -/
def useCompliant (abrangidoArt1 impressoRegimeAnterior comunicacaoArt5Cumprida : Bool) (dataUso : Date) : Bool :=
  usePermitted abrangidoArt1 impressoRegimeAnterior dataUso && comunicacaoArt5Cumprida

/-- No use of old documents is covered after 2013-12-31. -/
theorem not_permitted_after_deadline (a i : Bool) (d : Date) (h : oldDocumentsDeadline < d) :
    usePermitted a i d = false := by
  unfold usePermitted
  have : ¬ (d ≤ oldDocumentsDeadline) := fun h2 => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h2)
  simp [this]

/-- The transitional rule does not waive the communication duty. -/
theorem compliant_requires_communication (a i c : Bool) (d : Date) (h : useCompliant a i c d = true) :
    c = true := by
  unfold useCompliant at h; simp at h; exact h.2

/-! ### Art. 210 -/

inductive Fuel where
  | gasolina
  | gasoleoRodoviario
  | gasoleoColoridoMarcado
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 210 n.º 1 (vigor 1900-01-01). Surcharge per litre in 2013, in 10⁻⁴ euro:
0,005 € (50) for gasoline, 0,0025 € (25) for road diesel and coloured and marked diesel; `none` otherwise. -/
def surchargeRate (year : Nat) : Fuel → Option Nat
  | .gasolina => if year = 2013 then some 50 else none
  | .gasoleoRodoviario => if year = 2013 then some 25 else none
  | .gasoleoColoridoMarcado => if year = 2013 then some 25 else none
  | .outro => none

/-- Source: Lei 66-B/2012 [corpo] art. 210 n.º 1 (vigor 1900-01-01). Product of the 2013 surcharge in 10⁻⁶ euro for the
litres of gasoline and of diesel (road plus coloured and marked) released in the year. -/
def grossProduct (litrosGasolina litrosGasoleo : Nat) : Nat :=
  (litrosGasolina * 50 + litrosGasoleo * 25) * 100

/-- Source: Lei 66-B/2012 [corpo] art. 210 n.º 1 (vigor 1900-01-01). Ceiling on the fund's yearly revenue: 30 000 000 €,
in 10⁻⁶ euro. -/
def fundCeiling : Nat := 30000000 * 1000000

/-- Source: Lei 66-B/2012 [corpo] art. 210 n.º 3 (vigor 1900-01-01). Retention for the AT's assessment and collection
costs: 3 % of the product of the surcharge. -/
def atRetention (gross : Nat) : Nat := gross * 3 / 100

/-- Source: Lei 66-B/2012 [corpo] art. 210 n.ºs 1 e 3 (vigor 1900-01-01). Reading A: the fund receives the product net of
the 3 % retention, up to the ceiling. -/
def fundRevenueA (gross : Nat) : Nat := min (gross - atRetention gross) fundCeiling

/-- Source: Lei 66-B/2012 [corpo] art. 210 n.ºs 1 e 3 (vigor 1900-01-01). Reading B: the ceiling caps the share of the
product allotted to the fund, and the 3 % retention comes off that share. -/
def fundRevenueB (gross : Nat) : Nat :=
  let share := min gross fundCeiling
  share - atRetention share

/-- The fund never receives more than the ceiling (reading A). -/
theorem fundRevenueA_le_ceiling (g : Nat) : fundRevenueA g ≤ fundCeiling := Nat.min_le_right _ _

/-- The two readings coincide while the product does not exceed the ceiling. -/
theorem readings_agree_below_cap (g : Nat) (h : g ≤ fundCeiling) : fundRevenueA g = fundRevenueB g := by
  unfold fundRevenueA fundRevenueB atRetention
  have h1 : min g fundCeiling = g := Nat.min_eq_left h
  have h2 : g - g * 3 / 100 ≤ fundCeiling := by omega
  rw [h1, Nat.min_eq_left h2]

/-- Reading B never gives the fund more than reading A. -/
theorem readingB_le_readingA (g : Nat) : fundRevenueB g ≤ fundRevenueA g := by
  unfold fundRevenueA fundRevenueB atRetention
  dsimp only
  by_cases h : g ≤ fundCeiling
  · rw [Nat.min_eq_left h]; omega
  · have h' : fundCeiling ≤ g := by omega
    rw [Nat.min_eq_right h']
    have : fundCeiling - fundCeiling * 3 / 100 ≤ g - g * 3 / 100 := by omega
    exact Nat.le_min.mpr ⟨this, Nat.sub_le _ _⟩

/-- With a product of 31 000 000 € the readings differ: A gives the full ceiling, B gives 29 100 000 €. -/
theorem readings_differ :
    fundRevenueA (31000000 * 1000000) = 30000000 * 1000000 ∧
    fundRevenueB (31000000 * 1000000) = 29100000 * 1000000 := by
  decide

/-! ### Comparison with the 2012 and 2014 versions -/

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 1 (vigor 1900-01-01). 2012 surcharge per litre in 10⁻⁴ euro: 0,005 €
for gasoline, 0,0025 € for road diesel and coloured and marked diesel. -/
def surchargeRate2012 : Fuel → Option Nat
  | .gasolina => some 50
  | .gasoleoRodoviario => some 25
  | .gasoleoColoridoMarcado => some 25
  | .outro => none

/-- Source: Lei 83-C/2013 [decreto] art. 196 n.º 1 (vigor 1900-01-01). 2014 surcharge per litre in 10⁻⁴ euro: 0,005 €/l
for gasoline, 0,0025 €/l for road diesel and coloured and marked diesel. -/
def surchargeRate2014 : Fuel → Option Nat
  | .gasolina => some 50
  | .gasoleoRodoviario => some 25
  | .gasoleoColoridoMarcado => some 25
  | .outro => none

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 3 (vigor 1900-01-01). 2012 retention: a percentage between 2 % and 3 %
fixed by despacho of the Minister of Finance (inclusive bounds, in percent). -/
def retention2012Admissible (pct : Nat) : Bool := 2 ≤ pct && pct ≤ 3

/-- The per-litre amounts are identical in the 2012, 2013 and 2014 budget laws. -/
theorem rates_same_2012_2013_2014 (f : Fuel) :
    surchargeRate 2013 f = surchargeRate2012 f ∧ surchargeRate 2013 f = surchargeRate2014 f := by
  cases f <;> decide

/-- The fixed 3 % of 2013 is the top of the 2012 range: the 2013 law removed the Minister's discretion to retain less. -/
theorem retention_2013_within_2012_range :
    retention2012Admissible 3 = true ∧ ∀ p, retention2012Admissible p = true → p ≤ 3 := by
  refine ⟨by decide, ?_⟩
  intro p h; simp [retention2012Admissible] at h; omega

end Law.Acts.Lei_66_B_2012.P029
