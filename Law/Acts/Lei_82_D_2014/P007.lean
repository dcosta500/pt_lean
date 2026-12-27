import Law.Common
import Law.LGT.Deadlines
import Law.Prazos.Suspensos

/-!
# Lei 82-D/2014 (green tax reform), batch 007

## Articles formalized
All `[corpo]`: 12 (amended art. 2 of Lei 63/2012, IMI reduction for farmed rustic land),
25 (ISV incentive for plug-in hybrids), 31 (incidence of the plastic-bag contribution), 40 (payment date of
that contribution), 44 (allocation of its revenue), 46 (contraordenações), 48 (deadline to regulate),
49-I, 49-J, 49-K, 49-N (contribution on single-use packaging: exemptions, amount and pass-through, liquidation
and payment, revenue), 49-Q and 49-R (carbon fees on air / sea / river travel and on aircraft of up to 19 seats).

Triaged: 50 (programmatic duties and working groups; see the triage file).

## Conventions
* Money in integer cents, rates in milli-percent (`Law.Common`). Shares of revenue are milli-percent.
* Facts left to judgment or to other acts are `Bool` inputs named after what must be established.
* Values in other acts (the IMI rate of CIMI art. 112 n.º 1 a), the coima frames of Lei 50/2006 and of RGIT
  art. 114, customs deadlines, the date of entry into force, the "mês da globalização") are parameters.
* Periods in months use `Law.LGT.Deadlines.addMonths` (CC art. 279 c)); days use `Date.addDays`.

## Readings
* 12: the reduction percentage `r` is chosen within [50 %, 100 %]; the reduced rate is kept exact as
  `base * (100 % - r)` (units 10⁻⁵ milli-percent). Recognition (n.º 2) is a yearly condition.
  An `r` outside those limits gives no rate (`none`) to a property that gets the reduction.
* 25 n.º 1: "redução do ISV até 562,5" is read as a reduction equal to the ISV due, capped at 562,50 EUR, so it never
  turns the ISV negative (`isvReduction_le_isv`).
* 31 n.º 3: the very light bag is defined only by the sale in which it is acquired (bulk bakery, fresh fruit and
  vegetables); no thickness is required. It is read as a plastic bag, and the specific definition is given
  precedence over the light one (so the 0,04 EUR value of art. 38 n.º 2 applies). On this reading a plastic bag
  thicker than 50 µm is outside the contribution unless it is handed out in such a sale (`thick_bag_only_taxed_in_bulk`);
  this is a consequence of the definitions, noted, not a finding.
* 40 n.º 2 and 49-K n.º 3: "até ao dia 15 do segundo mês seguinte ao trimestre" is day 15 of the month two months
  after the last month of the quarter (Q4 -> 15 February of the next year). Art. 40 anchors the quarter to the
  "exigibilidade", art. 49-K to the "liquidação"; both use `quarterPaymentDue`.
* 40 n.º 2 and 49-K n.ºs 1 to 3 are dates of the tax procedure: one on a Saturday, Sunday or
  national holiday passes to the next working day (DL 433/1999 [anexo] art. 20 n.º 1, through LGT
  art. 57 n.º 3). The other reading, Código Civil art. 279 e) alone, leaves a Saturday. A payment
  whose named day is in August runs to the 31st, working day or not (LGT art. 57-A n.º 1, applied
  from 2021, the year in which the article was added; the «vigor 2022-06-28» of the database is the
  date of Lei 12/2022, which changed only n.º 2). Municipal holidays are not in the calendar.
* 25 n.º 5: the right is exercised in the tax procedure, so the end of the six months passes as in
  40 n.º 2 (`openDay`). Other reading: Código Civil art. 279 e) alone, which leaves a Saturday.
* 48: the end of the 90 days passes from a Sunday or holiday (Código Civil art. 279 e)). Other
  reading: working days of the CPA (art. 87), which end later.
* 49-J n.º 2: «acrescida de um montante que não pode ser inferior a 0,20 (euro)» is read as 0,20
  EUR on top of the contribution of 0,10 EUR, so the final buyer is charged at least 0,30 EUR, three
  times the contribution (`passThrough_at_least_three_contributions`). Other reading: the 0,20 EUR
  already includes the contribution (n.º 3 c)), and 0,20 EUR would be enough.
* 49-J n.º 4: "Para efeitos do disposto no n.º 1" (the value) excludes the sale-at-a-loss regime of DL 166/2013. The
  parallel art. 39 n.º 3 ties the same exclusion to the pass-through; here n.º 1 is the value and n.º 2 the
  pass-through. Read as "the contribution of n.º 1 is not counted for the sale-at-a-loss test", the reference
  works, so it is noted, not a finding.
* 49-K n.ºs 1-2: the "mês da globalização" is not defined in the article; it is a parameter. If it
  were the month of the payment, the day named for the postal notice (20) would come after the one
  named for the payment (15) (`postal_notice_day_after_payment_day_if_same_month`), except that in
  August the payment runs to the 31st; no finding is claimed since the month is not fixed here.
* 49-R n.º 2 d): D is the distance in thousands of km rounded to one decimal; it is kept in tenths
  (`dTenths km = round(km / 100)`, half up, the statute giving no rounding direction). Then
  `TC × CP × L × (D + 1) = 200 × L × (dTenths + 10)` cents exactly.
* 49-R n.º 8: the reduction "proporcional" to low-carbon fuel is read linearly in the share of such fuel.
* 49-Q / 49-R: neither article excludes the other, so a commercial passenger flight of up to 19 seats from Portugal
  falls under both incidences (`both_carbon_fees_apply`). 49-R n.º 2 a) uses the 49-Q fee as its TC, which
  suggests cumulation is intended; noted, not a finding.

## Findings
None.

## Left out
46 n.º 4 (punished under RGIT art. 114: the frame is a parameter), 46 n.º 7 and 40 n.º 1 (procedure by reference
to the CPPT / CIEC and a portaria), 49-K n.º 4 (customs rules: the date is a parameter), 49-Q n.º 3 and 49-R n.º 5
(the share kept by collecting entities is not fixed), the regulating portarias (49-Q n.º 5, 49-R n.º 9).
-/

namespace Law.Acts.Lei_82_D_2014.P007
open Law Law.Date Law.LGT.Deadlines

/-! ## Art. 12 — IMI reduction for rustic land in use (Lei 63/2012 art. 2, as amended) -/

/-- A rustic property (or rustic part of a mixed property). -/
structure RusticProperty where
  rusticOrRusticPart : Bool
  usedAgriForestSilvopastoral : Bool
  inscribedInCadastro : Bool
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Eligibility for the mandatory IMI rate reduction. -/
def imiReductionEligible (p : RusticProperty) : Bool :=
  p.rusticOrRusticPart && p.usedAgriForestSilvopastoral && p.inscribedInCadastro

/-- Source: Lei 82-D/2014 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The reduction must lie between 50 % and 100 %. -/
def validImiReduction (r : Rate) : Prop := 50000 ≤ r ∧ r ≤ 100000

/-- Yearly recognition request (art. 12 n.º 2). -/
structure RecognitionRequest where
  filedAtLocalTaxOffice : Bool
  proofOfUsePreviousYear : Bool
  proofOfCadastro : Bool
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Recognition for the year by the head of the tax office. -/
def recognised (q : RecognitionRequest) : Bool :=
  q.filedAtLocalTaxOffice && q.proofOfUsePreviousYear && q.proofOfCadastro

instance (r : Rate) : Decidable (validImiReduction r) := by
  unfold validImiReduction; infer_instance

/-- Source: Lei 82-D/2014 [corpo] art. 12 n.ºs 1-2 (vigor 1900-01-01). IMI rate applied, exact, in
units of 10⁻⁵ milli-percent; `none` when the reduction due is set outside 50 % to 100 %. -/
def imiAppliedRateScaled (p : RusticProperty) (q : RecognitionRequest) (base r : Rate) :
    Option Int :=
  if imiReductionEligible p && recognised q then
    if validImiReduction r then some (base * (100000 - r)) else none
  else some (base * 100000)

/-- A reduction of 40 % or of 110 % gives no rate. -/
example : [40000, 50000, 100000, 110000].map
      (imiAppliedRateScaled ⟨true, true, true⟩ ⟨true, true, true⟩ 800) =
    [none, some 40000000, some 0, none] := by decide

/-- Any rate applied to an eligible and recognised property is at most half the base rate. -/
theorem imi_at_most_half (p : RusticProperty) (q : RecognitionRequest) (base r : Rate) (x : Int)
    (hb : 0 ≤ base) (he : (imiReductionEligible p && recognised q) = true)
    (hx : imiAppliedRateScaled p q base r = some x) : x ≤ base * 50000 := by
  unfold imiAppliedRateScaled at hx; rw [if_pos he] at hx
  split at hx
  · rename_i hr
    unfold validImiReduction at hr; unfold Rate at *
    rw [← Option.some.inj hx]
    exact Int.mul_le_mul_of_nonneg_left (by omega) hb
  · cases hx

/-! ## Art. 25 — ISV incentive for new plug-in hybrids -/

/-- A date of the tax procedure, passed from a Saturday, Sunday or holiday to the next working day.
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27). -/
def openDay (d : Date) : Date :=
  Date.ofDays (Law.Prazos.roll Law.Prazos.calendario.opn d.toDays)

/-- Source: Lei 82-D/2014 [corpo] art. 25 n.º 1 (vigor 2017-01-01). Cap of the ISV reduction, 562,50 EUR. -/
def isvReductionCap : Cents := 56250

structure PlugInCase where
  plugInHybrid : Bool
  isNew : Bool
  unregistered : Bool
  viaFinancialLeasing : Bool
  lesseeIdentifiedInDocs : Bool
  requestToATWithProforma : Bool   -- n.º 3: pro-forma with chassis number and CO2 emissions
  isvIucRegularisedAllVehicles : Bool  -- n.º 7
  taxSituationRegularised : Bool       -- n.º 7
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 25 n.ºs 1, 2, 3, 7 (vigor 2017-01-01). Eligibility for the incentive. -/
def plugInEligible (c : PlugInCase) : Bool :=
  c.plugInHybrid && c.isNew && c.unregistered &&
  (!c.viaFinancialLeasing || c.lesseeIdentifiedInDocs) &&
  c.requestToATWithProforma && c.isvIucRegularisedAllVehicles && c.taxSituationRegularised

/-- Source: Lei 82-D/2014 [corpo] art. 25 n.º 1 (vigor 2017-01-01). ISV reduction: the ISV due, capped at 562,50 EUR. -/
def isvReduction (c : PlugInCase) (isv : Cents) : Cents :=
  if plugInEligible c then min (max isv 0) isvReductionCap else 0

/-- Source: Lei 82-D/2014 [corpo] art. 25 n.º 5 (vigor 2017-01-01). Last day to exercise the right,
six months after the notice, passed to the next working day. -/
def plugInExerciseDeadline (notified : Date) : Date := openDay (addMonths notified 6)

/-- Source: Lei 82-D/2014 [corpo] art. 25 n.º 5 (vigor 2017-01-01). The right lapses if exercised after the deadline. -/
def plugInRightLapsed (notified exercised : Date) : Bool :=
  decide (plugInExerciseDeadline notified < exercised)

theorem isvReduction_le_cap (c : PlugInCase) (isv : Cents) : isvReduction c isv ≤ isvReductionCap := by
  unfold isvReduction isvReductionCap; simp only [Cents] at *; split <;> omega

theorem isvReduction_le_isv (c : PlugInCase) (isv : Cents) (h : 0 ≤ isv) : isvReduction c isv ≤ isv := by
  unfold isvReduction isvReductionCap; simp only [Cents] at *; split <;> omega

example : plugInExerciseDeadline ⟨2024, 8, 31⟩ = ⟨2025, 2, 28⟩ := by decide +kernel

/-- Notified on 15 August 2025, the six months end on Sunday, 15 February 2026: the 16th is still in
time. -/
example : plugInRightLapsed ⟨2025, 8, 15⟩ ⟨2026, 2, 16⟩ = false ∧
    plugInRightLapsed ⟨2025, 8, 15⟩ ⟨2026, 2, 17⟩ = true := by decide +kernel

/-! ## Art. 31 — incidence of the contribution on light and very light plastic bags -/

structure Bag where
  packagingPerDir9462 : Bool    -- packaging within Directive 94/62/CE
  plasticPerReg102011 : Bool    -- wholly or partly plastic (Reg. 10/2011 art. 3 n.º 1)
  wallThicknessMicron : Nat
  acquiredInBulkBakeryFruitVeg : Bool
  deriving Repr, DecidableEq

structure BagTerritory where
  producedImportedOrAcquiredInMainland : Bool
  shippedToMainland : Bool
  deriving Repr, DecidableEq

inductive BagClass | veryLight | light | outside
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 31 n.º 2 (vigor 2024-01-01). Light plastic bag: plastic packaging, wall ≤ 50 µm. -/
def isLightBag (b : Bag) : Bool :=
  b.packagingPerDir9462 && b.plasticPerReg102011 && decide (b.wallThicknessMicron ≤ 50)

/-- Source: Lei 82-D/2014 [corpo] art. 31 n.º 3 (vigor 2024-01-01). Very light: a plastic bag acquired in a bulk sale of
bakery products or fresh fruit and vegetables. -/
def isVeryLightBag (b : Bag) : Bool := b.plasticPerReg102011 && b.acquiredInBulkBakeryFruitVeg

/-- Source: Lei 82-D/2014 [corpo] art. 31 n.ºs 1-3 (vigor 2024-01-01). Classification, specific (very light) first,
restricted to the territorial incidence of n.º 1. -/
def classifyBag (b : Bag) (t : BagTerritory) : BagClass :=
  if !(t.producedImportedOrAcquiredInMainland || t.shippedToMainland) then .outside
  else if isVeryLightBag b then .veryLight
  else if isLightBag b then .light
  else .outside

/-- Source: Lei 82-D/2014 [corpo] art. 38 n.ºs 1-2 (vigor 2024-01-01). Contribution per bag: 0,08 EUR light, 0,04 EUR very light. -/
def bagContribution : BagClass → Cents
  | .light => 8
  | .veryLight => 4
  | .outside => 0

/-- On the reading of n.º 3, a plastic bag over 50 µm pays only when handed out in a bulk sale. -/
theorem thick_bag_only_taxed_in_bulk (b : Bag) (t : BagTerritory) (h : 50 < b.wallThicknessMicron) :
    bagContribution (classifyBag b t) ≠ 0 → b.acquiredInBulkBakeryFruitVeg = true := by
  rcases b with ⟨pk, pl, th, bulk⟩
  rcases t with ⟨a, s⟩
  have hn : ¬ th ≤ 50 := by simp only at h; omega
  unfold classifyBag isVeryLightBag isLightBag
  cases bulk <;> cases pl <;> cases a <;> cases s <;> simp [bagContribution, hn]

/-! ## Arts. 40 and 49-K — payment and liquidation dates -/

/-- Quarter (1..4) of a month. -/
def quarterOf (m : Nat) : Nat := (m - 1) / 3 + 1

/-- Day 15 of the second month after quarter `q`, as arts. 40 n.º 2 and 49-K n.º 3 name it. -/
def quarterPaymentNamedDay (y q : Nat) : Date :=
  if 3 * q + 2 ≤ 12 then ⟨y, 3 * q + 2, 15⟩ else ⟨y + 1, 3 * q + 2 - 12, 15⟩

/-- Source: Lei 82-D/2014 [corpo] art. 40 n.º 2 (vigor 1900-01-01). Plastic-bag contribution due by
day 15 of the second month after the quarter of exigibility; an end in August runs to the 31st.
Source: DL 398/1998 [anexo] art. 57-A n.º 1 (vigor 2022-06-28). -/
def quarterPaymentDue (y q : Nat) : Date :=
  let named := quarterPaymentNamedDay y q
  if named.m = 8 ∧ 2021 ≤ named.y then ⟨named.y, 8, 31⟩ else openDay named

/-- Source: Lei 82-D/2014 [corpo] art. 40 n.º 2 (vigor 1900-01-01). Payment on time. -/
def bagPaidOnTime (exigibility paid : Date) : Bool :=
  decide (paid ≤ quarterPaymentDue exigibility.y (quarterOf exigibility.m))

/-- The named day always falls after any day of the quarter it relates to. -/
theorem quarterPaymentNamedDay_after (t : Date) (hv : t.valid = true) :
    t < quarterPaymentNamedDay t.y (quarterOf t.m) := by
  have hm : 1 ≤ t.m ∧ t.m ≤ 12 ∧ t.d ≤ 31 := by
    unfold valid at hv
    have := dim_bounds t.y t.m
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hv; omega
  unfold quarterPaymentNamedDay quarterOf
  show t.key < Date.key _
  unfold Date.key
  split <;> simp only <;> omega

theorem quarterPaymentNamedDay_valid (y q : Nat) (h1 : 1 ≤ q) (h4 : q ≤ 4) :
    (quarterPaymentNamedDay y q).valid = true := by
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;>
    simp [quarterPaymentNamedDay, valid, daysInMonth] <;> split <;> omega

/-- Source: Lei 82-D/2014 [corpo] art. 49-K n.º 1 (vigor 1900-01-01). Electronic notice of liquidation by day 15 of
the "mês da globalização" (year `gy`, month `gm`, a parameter). -/
def electronicNoticeDeadline (gy gm : Nat) : Date := openDay ⟨gy, gm, 15⟩

/-- Source: Lei 82-D/2014 [corpo] art. 49-K n.º 2 (vigor 1900-01-01). Postal notice by day 20 of that month, only when
electronic notice is impossible. -/
def noticeDeadline (electronicPossible : Bool) (gy gm : Nat) : Date :=
  if electronicPossible then electronicNoticeDeadline gy gm else openDay ⟨gy, gm, 20⟩

/-- Source: Lei 82-D/2014 [corpo] art. 49-K n.ºs 3-4 (vigor 1900-01-01). Packaging contribution due by day 15 of the
second month after the quarter of liquidation; on import with release for consumption, the customs date applies. -/
def packagingPaymentDue (importRelease : Bool) (customsDue : Date) (liquidation : Date) : Date :=
  if importRelease then customsDue else quarterPaymentDue liquidation.y (quarterOf liquidation.m)

/-- 15 November 2026 is a Sunday and 15 May 2027 a Saturday. 15 August 2020 was a
Saturday, and from 2021 a payment of August runs to the 31st. 20 September 2026 is a Sunday. -/
example : quarterPaymentDue 2026 3 = ⟨2026, 11, 16⟩ ∧ quarterPaymentDue 2027 1 = ⟨2027, 5, 17⟩ ∧
    quarterPaymentDue 2020 2 = ⟨2020, 8, 17⟩ ∧ quarterPaymentDue 2021 2 = ⟨2021, 8, 31⟩ ∧
    noticeDeadline false 2026 9 = ⟨2026, 9, 21⟩ := by
  decide +kernel

/-- If the "mês da globalização" were the month of the payment, the day named for the postal notice
would come after the day named for the payment. -/
theorem postal_notice_day_after_payment_day_if_same_month (y q : Nat) :
    quarterPaymentNamedDay y q <
      ⟨(quarterPaymentNamedDay y q).y, (quarterPaymentNamedDay y q).m, 20⟩ := by
  show Date.key _ < Date.key _
  unfold quarterPaymentNamedDay
  split <;> simp [Date.key]

/-! ## Arts. 44, 46, 49-N — allocation of revenue and of coimas (shares in milli-percent) -/

inductive Recipient
  | estado | fcnb | apa | at | igamaot | fundoAmbiental | fundoModernizacaoComercio | asae
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 44 n.º 1 (vigor 2024-01-01). Revenue of the light-bag contribution (art. 38 n.º 1). -/
def lightBagRevenueShares : List (Recipient × Rate) :=
  [(.estado, 75000), (.fcnb, 13500), (.apa, 8500), (.at, 2000), (.igamaot, 1000)]

/-- Source: Lei 82-D/2014 [corpo] art. 44 n.º 2 (vigor 2024-01-01). Revenue of the very-light-bag contribution (art. 38 n.º 2). -/
def veryLightBagRevenueShares : List (Recipient × Rate) :=
  [(.estado, 50000), (.fundoAmbiental, 20000), (.fundoModernizacaoComercio, 20000), (.apa, 5000),
   (.at, 3000), (.igamaot, 1000), (.asae, 1000)]

/-- Source: Lei 82-D/2014 [corpo] art. 49-N (vigor 1900-01-01). Revenue of the packaging contribution (ready meals). -/
def packagingRevenueShares : List (Recipient × Rate) :=
  [(.estado, 50000), (.fundoAmbiental, 20000), (.fundoModernizacaoComercio, 20000), (.apa, 5000),
   (.at, 3000), (.igamaot, 1000), (.asae, 1000)]

def totalShare (l : List (Recipient × Rate)) : Rate := (l.map Prod.snd).foldl (· + ·) 0

theorem lightBag_shares_total : totalShare lightBagRevenueShares = 100000 := by decide
theorem veryLightBag_shares_total : totalShare veryLightBagRevenueShares = 100000 := by decide
theorem packaging_shares_total : totalShare packagingRevenueShares = 100000 := by decide
/-- The packaging revenue (49-N) is split exactly like the very-light-bag revenue (44 n.º 2). -/
theorem packaging_same_split_as_veryLight : packagingRevenueShares = veryLightBagRevenueShares := rfl

inductive BagInfraction
  | breachOfArt39          -- n.º 1: contraordenação ambiental muito grave (Lei 50/2006)
  | lateDelivery (crime : Bool)  -- n.º 4: failure to deliver on time
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 46 n.ºs 1, 4 (vigor 1900-01-01). Breach of art. 39 is a very serious environmental
contraordenação; late delivery is an RGIT art. 114 contraordenação unless it is a crime. -/
def isVeryGraveEnvironmental : BagInfraction → Bool
  | .breachOfArt39 => true
  | .lateDelivery _ => false

/-- Source: Lei 82-D/2014 [corpo] art. 46 n.ºs 2, 5 (vigor 1900-01-01). Authority that handles the case (`none`: crime). -/
def competentAuthority : BagInfraction → Option Recipient
  | .breachOfArt39 => some .igamaot
  | .lateDelivery false => some .at
  | .lateDelivery true => none

/-- Source: Lei 82-D/2014 [corpo] art. 46 n.ºs 3, 6 (vigor 1900-01-01). Destination of coimas: 60 % State, 40 % the
authority that handled the case. -/
def coimaShares (i : BagInfraction) : List (Recipient × Rate) :=
  match competentAuthority i with
  | some a => [(.estado, 60000), (a, 40000)]
  | none => []

theorem coima_shares_total (i : BagInfraction) (h : i ≠ .lateDelivery true) :
    totalShare (coimaShares i) = 100000 := by
  cases i with
  | breachOfArt39 => decide
  | lateDelivery c => cases c <;> simp_all <;> decide

/-! ## Art. 48 — deadline to regulate -/

/-- Source: Lei 82-D/2014 [corpo] art. 48 (vigor 1900-01-01). Regulations due within 90 days of
entry into force (date a parameter); an end on a Sunday or holiday passes. -/
def regulationDeadline (entryIntoForce : Date) : Date :=
  Law.Prazos.passaFim (entryIntoForce.addDays 90)

/-- Day 90 after 1 January 2015 is a Wednesday; after 5 January it is Easter Sunday. -/
example : regulationDeadline ⟨2015, 1, 1⟩ = ⟨2015, 4, 1⟩ ∧
    regulationDeadline ⟨2015, 1, 5⟩ = ⟨2015, 4, 6⟩ := by decide +kernel

/-! ## Arts. 49-I and 49-J — single-use packaging -/

structure PackagingOp where
  exportedByTaxpayer : Bool                        -- n.º 1 a)
  shippedToEUByTaxpayerOrOnItsBehalf : Bool        -- n.º 1 b)
  toAutonomousRegions : Bool                       -- n.º 1 c)
  soldToOperatorWhoExportsShipsOrSendsToRA : Bool  -- n.º 2
  socialOrHumanitarianMealDonation : Bool          -- n.º 1 d)
  fullyRecyclable : Bool
  monomaterial : Bool
  avgRecycledContent : Rate                        -- milli-percent
  meetsFoodSafety : Bool
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 49-I n.ºs 1-2 (vigor 1900-01-01). Exemption from the packaging contribution. -/
def packagingExempt (o : PackagingOp) : Bool :=
  o.exportedByTaxpayer || o.shippedToEUByTaxpayerOrOnItsBehalf || o.toAutonomousRegions ||
  o.soldToOperatorWhoExportsShipsOrSendsToRA || o.socialOrHumanitarianMealDonation ||
  (o.fullyRecyclable && o.monomaterial && decide (25000 ≤ o.avgRecycledContent) && o.meetsFoodSafety)

/-- Source: Lei 82-D/2014 [corpo] art. 49-J n.º 1 (vigor 1900-01-01). Contribution per single-use packaging, 0,10 EUR. -/
def packagingContribution : Cents := 10

/-- Source: Lei 82-D/2014 [corpo] art. 49-J n.º 2 (vigor 1900-01-01). Minimum amount charged to the
final buyer for the packaging: the contribution plus at least 0,20 EUR. -/
def minPassThrough : Cents := packagingContribution + 20

structure PackagingSale where
  readyMealNotPackedAtPointOfSale : Bool   -- n.º 5 a)
  mobileCatering : Bool                    -- n.º 5 b)
  vendingMachineReadyMeal : Bool           -- n.º 5 c)
  surcharge : Cents                        -- amount added to the price, contribution included
  invoiceDesignation : Bool                -- n.º 3 a)
  invoiceUnits : Bool                      -- n.º 3 b)
  invoiceAmountCharged : Bool              -- n.º 3 c)
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 49-J n.º 5 (vigor 1900-01-01). Sales excluded from the pass-through. -/
def passThroughExcluded (s : PackagingSale) : Bool :=
  s.readyMealNotPackedAtPointOfSale || s.mobileCatering || s.vendingMachineReadyMeal

/-- Source: Lei 82-D/2014 [corpo] art. 49-J n.ºs 2-3, 5 (vigor 1900-01-01). A sale complies when
excluded, or when at least 0,30 EUR is charged and the invoice shows the three elements. -/
def passThroughCompliant (s : PackagingSale) : Bool :=
  passThroughExcluded s ||
  (decide (minPassThrough ≤ s.surcharge) && s.invoiceDesignation && s.invoiceUnits && s.invoiceAmountCharged)

theorem passThrough_at_least_three_contributions (s : PackagingSale)
    (hc : passThroughCompliant s = true) (hx : passThroughExcluded s = false) :
    3 * packagingContribution ≤ s.surcharge := by
  simp only [passThroughCompliant, hx, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at hc
  unfold minPassThrough packagingContribution at hc; unfold packagingContribution
  simp only [Cents] at *; omega

/-- A charge of 20 or 29 cents is not enough; 30 is. -/
example : [20, 29, 30].map (fun c => passThroughCompliant
      ⟨false, false, false, c, true, true, true⟩) = [false, false, true] := by decide

/-! ## Arts. 49-Q and 49-R — carbon fees on travel -/

/-- Source: Lei 82-D/2014 [corpo] art. 49-Q n.º 1 (vigor 2024-01-01). Carbon fee per passenger, 2 EUR. -/
def carbonFeePerPassenger : Cents := 200

inductive TravelMode | air | sea
  deriving Repr, DecidableEq

structure Passage where
  mode : TravelMode
  commercialAirTicketDepartingPT : Bool    -- air incidence
  shipDocksMainlandForServiceOrPassengers : Bool  -- sea incidence
  passengerAge : Nat
  publicServiceObligation : Bool
  airToAutonomousRegions : Bool            -- destination in Madeira or Azores
  airFromAutonomousRegionsToNational : Bool
  humanitarian : Bool
  publicMaritimeFluvialTransport : Bool
  roroPassengerShip : Bool
  technicalOrWeatherStop : Bool
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 49-Q n.ºs 1, 4 (vigor 2024-01-01). Fee per passenger: 2 EUR when the air or sea
incidence holds and no exemption applies. -/
def fee49Q (p : Passage) : Cents :=
  let incid := match p.mode with
    | .air => p.commercialAirTicketDepartingPT
    | .sea => p.shipDocksMainlandForServiceOrPassengers
  let exempt := decide (p.passengerAge < 2) || p.publicServiceObligation ||
    (p.mode == .air && (p.airToAutonomousRegions || p.airFromAutonomousRegionsToNational)) ||
    (p.mode == .air && p.humanitarian) ||
    (p.mode == .sea && (p.publicMaritimeFluvialTransport || p.roroPassengerShip)) ||
    p.technicalOrWeatherStop
  if incid && !exempt then carbonFeePerPassenger else 0

/-- The exemption is for «voos» with humanitarian ends: a ship still pays 2 EUR, a flight
nothing. -/
example : fee49Q ⟨.sea, false, true, 30, false, false, false, true, false, false, false⟩ = 200 ∧
    fee49Q ⟨.air, true, false, 30, false, false, false, true, false, false, false⟩ = 0 := by decide

/-- Source: Lei 82-D/2014 [corpo] art. 49-R n.º 2 b) (vigor 2024-01-01). Aggravated per capita pollution coefficient, 10. -/
def pollutionCoefficient : Int := 10

/-- Source: Lei 82-D/2014 [corpo] art. 49-R n.º 2 d) (vigor 2024-01-01). D in tenths: thousands of km rounded to one
decimal (half up). -/
def dTenths (km : Nat) : Nat := (km + 50) / 100

structure SmallFlight where
  seats : Nat                    -- factory configuration, L
  greatCircleKm : Nat
  departsPT : Bool
  fullyElectric : Bool           -- n.º 6 a)
  publicServiceObligation : Bool -- b)
  stateFlight : Bool             -- c)
  instruction : Bool             -- d)
  medicalEmergency : Bool        -- e)
  searchAndRescue : Bool         -- f)
  takeoffAfterTechnicalLanding : Bool -- g)
  humanitarian : Bool            -- h)
  localFlight : Bool             -- i)
  deriving Repr, DecidableEq

/-- Source: Lei 82-D/2014 [corpo] art. 49-R n.ºs 3, 6 (vigor 2024-01-01). Incidence (≤ 19 seats, departure in Portugal)
and no exemption. -/
def fee49RApplies (f : SmallFlight) : Bool :=
  decide (f.seats ≤ 19) && f.departsPT &&
  !(f.fullyElectric || f.publicServiceObligation || f.stateFlight || f.instruction || f.medicalEmergency ||
    f.searchAndRescue || f.takeoffAfterTechnicalLanding || f.humanitarian || f.localFlight)

/-- Source: Lei 82-D/2014 [corpo] art. 49-R n.ºs 1-2 (vigor 2024-01-01). Valor final = TC × CP × L × (D + 1), in cents:
`200 × 10 × L × (dTenths + 10) / 10`. -/
def fee49R (f : SmallFlight) : Cents :=
  if fee49RApplies f then
    carbonFeePerPassenger * pollutionCoefficient * f.seats * ((dTenths f.greatCircleKm : Int) + 10) / 10
  else 0

/-- Source: Lei 82-D/2014 [corpo] art. 49-R n.º 8 (vigor 2024-01-01). Reduction proportional to the share of low-carbon
fuel (milli-percent); exact, in units of 10⁻⁵ cent. -/
def fee49RReducedScaled (f : SmallFlight) (lowCarbonShare : Rate) : Int :=
  fee49R f * (100000 - lowCarbonShare)

/-- The division by 10 is exact: the fee is 200 × L × (D-tenths + 10) cents. -/
theorem fee49R_closed (f : SmallFlight) (h : fee49RApplies f = true) :
    fee49R f = 200 * f.seats * ((dTenths f.greatCircleKm : Int) + 10) := by
  unfold fee49R carbonFeePerPassenger pollutionCoefficient; rw [if_pos h]
  have : (200 : Int) * 10 * f.seats * ((dTenths f.greatCircleKm : Int) + 10)
      = (200 * f.seats * ((dTenths f.greatCircleKm : Int) + 10)) * 10 := by
    simp only [Int.mul_comm, Int.mul_assoc, Int.mul_left_comm]
  rw [this, Int.mul_ediv_cancel _ (by decide)]

/-- The aircraft fee is at least ten times the per-passenger fee of 49-Q times the seats (equal when D = 0). -/
theorem fee49R_ge_ten_per_seat (f : SmallFlight) (h : fee49RApplies f = true) :
    10 * carbonFeePerPassenger * f.seats ≤ fee49R f := by
  rw [fee49R_closed f h]; unfold carbonFeePerPassenger
  have : (0 : Int) ≤ f.seats := Int.natCast_nonneg _
  have hd : (0 : Int) ≤ dTenths f.greatCircleKm := Int.natCast_nonneg _
  have : (10 : Int) * 200 * f.seats = 200 * f.seats * 10 := by omega
  rw [this]
  exact Int.mul_le_mul_of_nonneg_left (by omega) (by omega)

theorem fee49R_nonneg (f : SmallFlight) : 0 ≤ fee49R f := by
  by_cases h : fee49RApplies f = true
  · rw [fee49R_closed f h]
    have := Int.natCast_nonneg f.seats
    have := Int.natCast_nonneg (dTenths f.greatCircleKm)
    exact Int.mul_nonneg (by omega) (by omega)
  · unfold fee49R; simp [h]

/-- The fee grows with distance. -/
theorem fee49R_mono_km (f : SmallFlight) (km' : Nat) (hk : f.greatCircleKm ≤ km') :
    fee49R f ≤ fee49R { f with greatCircleKm := km' } := by
  by_cases h : fee49RApplies f = true
  · have h' : fee49RApplies { f with greatCircleKm := km' } = true := by
      simpa [fee49RApplies] using h
    rw [fee49R_closed f h, fee49R_closed _ h']
    have hd : dTenths f.greatCircleKm ≤ dTenths km' := Nat.div_le_div_right (by omega)
    have : (0 : Int) ≤ 200 * f.seats := by have := Int.natCast_nonneg f.seats; omega
    exact Int.mul_le_mul_of_nonneg_left (by simp only; omega) this
  · have h0 : fee49R f = 0 := by unfold fee49R; simp [h]
    rw [h0]; exact fee49R_nonneg _

/-- A commercial passenger flight of up to 19 seats from Portugal falls under both 49-Q and 49-R. -/
theorem both_carbon_fees_apply :
    ∃ (p : Passage) (f : SmallFlight), fee49Q p = 200 ∧ fee49R f = 200 * 9 * 22 := by
  refine ⟨⟨.air, true, false, 30, false, false, false, false, false, false, false⟩,
    ⟨9, 1200, true, false, false, false, false, false, false, false, false, false⟩, by decide, by decide⟩

end Law.Acts.Lei_82_D_2014.P007
