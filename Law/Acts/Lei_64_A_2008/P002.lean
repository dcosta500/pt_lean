import Law.Common
import Law.Prazos.Counting

/-!
# Orçamento do Estado para 2009 (Lei 64-A/2008), part 2: travellers' allowances, VAT/IRS authorisations, debt ceilings

## Articles formalized (source: `Lei 64-A/2008`, ctx `[decreto]`, consolidated text in `data/dre.sqlite3`)
* art. 110 (binding information: date of effect, four-year lapse), art. 116 (the whole quoted regime of VAT/IEC exemption
  on travellers' baggage, cited as "regime art. k", with Mapa I and Mapa II), art. 118 (VAT authorisation: n.º 2 a)-d)
  place-of-supply rules, n.º 4 b)-d) refund thresholds and deadlines), art. 122 b) (stamp-duty rate up to 10 %),
  art. 124 (report to the Assembleia), art. 125 (tax-court authorisation), art. 126 (non-habitual residents),
  art. 129, 130, 131, 134, 136 (budget-execution rules), art. 139, 140, 141, 142, 143, 144, 149, 151 (borrowing ceilings),
  art. 157, 163, 168, 170.
* No article of the batch is triaged: all contain at least one figure, date or condition.

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Common`); "milhões de euros" use `millionTenths` (tenths of a million euros).
* Art. 116, regime art. 1 n.º 2: "caso o viajante não faça prova ..." is read as attaching to both limbs of the n.º 2 (journey
  from a Member State through a third country; journey from a third territory). The other reading (proviso only on the
  second limb) is `scopeReadingB`; `scope_readings_differ` gives the case where they diverge. The date of the "transit"
  is decided by the caller (`overflightOnly`, regime art. 1 n.º 3).
* Regime art. 4: a "mercadoria" cannot be split, so a partial exemption is a choice of whole goods
  (`admissibleExemption`); the statute does not say which goods are chosen. Goods of regime art. 4
  n.º 5 do not count against the threshold.
* The products of regime art. 5 are never in the list of art. 4 ("com excepção das referidas no
  artigo 5.º"), not even the part above their limits: 100 cigarettes too many are taxed even if
  they are worth less than 300 €.
* Regime art. 5 n.º 1: the exemption is worked out for each group of Mapa I (tobacco, alcohol,
  still wine, beer) and for each fuel tank. Above a limit, only the excess is taxed
  (`onlyExcess`): the products are exempt "dentro dos limites". In the other reading
  (`wholeGroup`) the whole group loses the exemption. On which products of a combination the
  excess falls is not said, so it is measured on the scale of the group.
* Regime art. 5 n.º 3: the "100 %" combination rule is applied to the tobacco group (a) and the alcohol group (b) of Mapa I
  separately, with a common denominator (e.g. 1000 = 200 cigarettes = 100 cigarillos = 50 cigars = 250 g). Wine and beer
  have separate allowances.
* Regime art. 6: the crew's total (200 €) is read as the same counted value as in art. 4; the tobacco limits of Mapa II are
  combined proportionally as for Mapa I (the text says "ou", the combination rule of art. 5 n.º 3 names only Mapa I).
  A crew member satisfying art. 6 then receives the arts. 4 and 5 exemptions (so the lower art. 4 n.º 3 limit still applies).
* Regime art. 7: the 10 € minimum is tested separately for each tax ("os respectivos montantes").
* The Lei entered into force on 1 January 2009 (art. 174, `entryIntoForce`).
* Art. 110 n.º 2: "quatro anos" is `addMonths 48` (CC art. 279 c)), and the binding information is
  valid through the last day, 1 January 2013. That day extinguishes a right and does not move. The
  renewal must be requested by then; what a renewed information is worth, and until when, is in
  LGT art. 68 and is not modelled. In the other reading, CC art. 279 e) also applies here (art.
  296): 1 January is a holiday, the end passes to 2 January, and a request of that day is in time.
* Art. 118: only the sense of the future legislation is modelled (it is an authorisation). n.º 2
  d) v)-vi), e), f), g) (long lists of services and obligations) are left out. Place rules: c)
  overrides a)/b) whatever the recipient; d) overrides b) only for non-taxable recipients. More
  than two requests for information (n.º 4 c)) are read as the eight-month case. The end of the
  decision period follows LGT art. 57 n.º 3 and CC art. 279 e): a Sunday or holiday passes to the
  next working day. The wording of CPPT art. 20 n.º 1 in force since 27 February 2021 also moves
  an end on a Saturday.
* Art. 125 n.º 4: the 180 days run from the entry into force. If 1 January 2009 is not counted (CC
  art. 279 b)) they end on 30 June 2009; if it is, on 29 June (`authorisationLastDayB`). The end
  of an authorisation does not move.
* Art. 170 n.º 1: the entry into force of DL 324/2003 is not in the DB and is a parameter.
* Art. 170 n.º 2-3: the starting date of the 30 days is not stated and is a parameter. It is a
  period for an act outside a procedure, so an end on a Sunday or holiday passes to the next
  working day (CC art. 279 e)).
* Art. 126: the five-year look-back is the five calendar years before the year in which residence is acquired.
* Art. 131: the limits of n.º 2 include advances made up to 2008 (n.º 4); compensation (n.º 3) is a transfer `shift` of
  limit from one group to the other, needing authorisation.
* Art. 134: "tenha apresentado resultados negativos ou não tenha distribuído dividendos" is about the company, and the
  2 500 € value is the value of the State's holding.
* Art. 139 n.º 2: the earlier limit of art. 139 is in Lei 10/2009 art. 5 (10 107,9 million euros).
  The earlier limit of art. 149 is not in the DB; n.º 2 implies that it was 20 000 million
  (`old149_implied`).
* Art. 142 n.º 3: the 50 years run from the issue to the maturity, by date.

## Findings
None. (Art. 125 n.º 2 refers to "a autorização referida no artigo anterior"; art. 124 is not an authorisation, the
authorisation is n.º 1 of art. 125 itself. This is a plain cross-reference slip with an unambiguous intended meaning, so it
is not claimed as a finding.)

## Left out
* Regime art. 116 n.º 2 (revocation of DL 179/88), art. 118 n.º 1, 3 (the authorisations themselves), art. 122 a) and c),
  art. 124 content beyond the checklist, art. 126 b)-e) option mechanics, art. 129 a)-b), art. 131 n.º 5 beyond the
  trigger, art. 134 n.º 2 (application of CSC art. 240), art. 140 n.º 1 b).
-/

namespace Law.Acts.Lei_64_A_2008.P002

open Law

/-- Whole euros as cents. -/
def euro (x : Int) : Cents := x * 100

/-- Tenths of a million euros as cents (`150117` is 15 011,7 million euros). -/
def millionTenths (t : Int) : Cents := t * 10000000

/-- Sum of a list of amounts. -/
def sumC : List Cents → Cents
  | [] => 0
  | x :: xs => x + sumC xs

/-- Source: Lei 64-A/2008 [decreto] art. 174 (vigor 1900-01-01). The Lei enters into force on
1 January 2009. -/
def entryIntoForce : Date := ⟨2009, 1, 1⟩

/-! ## Art. 110 -/

/-- Source: Lei 64-A/2008 [decreto] art. 110 n.º 1 (vigor 1900-01-01). The amendment to LGT art. 68 n.º 8 applies only to
urgent binding-information requests lodged on or after 2009-09-01. -/
def urgentBindingAmendmentApplies (request : Date) : Bool := decide (Date.mk 2009 9 1 ≤ request)

/-- Source: Lei 64-A/2008 [decreto] art. 110 n.º 2 (vigor 1900-01-01). Last day of validity of a
binding information in force on the entry into force of the Lei: four years after that date. -/
def bindingLapseDate : Date := Law.Prazos.addMonths entryIntoForce 48

/-- Source: Lei 64-A/2008 [decreto] art. 110 n.º 2 (vigor 1900-01-01). On day `on`, a binding
information in force on the entry into force has lapsed: the four years are over and no renewal was
requested (`renewalRequest`) within them. -/
def bindingLapsed (renewalRequest : Option Date) (on : Date) : Bool :=
  decide (bindingLapseDate < on) &&
    match renewalRequest with
    | none => true
    | some r => decide (bindingLapseDate < r)

example : bindingLapseDate = ⟨2013, 1, 1⟩ := by decide

/-- A request on the last day prevents the lapse; one lodged the day after comes too late. -/
theorem renewal_only_within_four_years :
    bindingLapsed (some ⟨2013, 1, 1⟩) ⟨2013, 2, 1⟩ = false ∧
    bindingLapsed (some ⟨2013, 1, 2⟩) ⟨2013, 2, 1⟩ = true := by decide

/-! ## Art. 116 — regime of VAT and IEC exemption on travellers' baggage -/

/-- How the traveller travels (regime art. 2 n.º 1 e)): private recreational aviation and navigation are not "transporte
aéreo ou marítimo". -/
inductive Transport
  | air
  | sea
  | privateAir
  | privateSea
  | other
  deriving DecidableEq, Repr

/-- Regime art. 2 n.º 1 e): who counts as using air or sea transport. -/
def usesAirOrSea : Transport → Bool
  | .air => true
  | .sea => true
  | _ => false

/-- Where the goods come from, for the special origin rules of regime art. 2 n.º 2 to 4. -/
inductive Origin
  | monaco
  | isleOfMan
  | akrotiriDhekelia
  | sanMarino
  | elsewhere
  deriving DecidableEq, Repr

/-- The origin the goods are deemed to have. -/
inductive DeemedOrigin
  | france
  | unitedKingdom
  | cyprus
  | italy
  | asIs
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 2 n.º 2 and 3: for VAT, goods from Monaco count
as from France, from the Isle of Man as from the United Kingdom, from Akrotiri and Dhekelia as from Cyprus. -/
def deemedOriginVat : Origin → DeemedOrigin
  | .monaco => .france
  | .isleOfMan => .unitedKingdom
  | .akrotiriDhekelia => .cyprus
  | _ => .asIs

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 2 n.º 2 and 4: for IEC, goods from Monaco count
as from France, from the Isle of Man as from the United Kingdom, from San Marino as from Italy. -/
def deemedOriginExcise : Origin → DeemedOrigin
  | .monaco => .france
  | .isleOfMan => .unitedKingdom
  | .sanMarino => .italy
  | _ => .asIs

/-- Facts about the journey for regime art. 1 n.º 2 and 3. -/
structure Voyage where
  /-- goods come directly from a third country or territory (n.º 1) -/
  directFromThird : Bool
  startsInMemberState : Bool
  crossesThirdCountry : Bool
  /-- the third country is only flown over, without landing (n.º 3) -/
  overflightOnly : Bool
  startsInThirdTerritory : Bool
  /-- the traveller proves the goods were bought under the general conditions of a Member State and got no VAT/IEC refund -/
  provesTaxedAcquisition : Bool

/-- Regime art. 1 n.º 3: transit through a third country, overflight without landing excluded. -/
def Voyage.transit (v : Voyage) : Bool := v.crossesThirdCountry && !v.overflightOnly

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 1 n.º 1-3 (reading A): the regime applies to
goods from a third country or territory, and to a journey from a Member State through a third country or from a third
territory, unless the traveller proves taxed acquisition without refund. -/
def regimeApplies (v : Voyage) : Bool :=
  v.directFromThird || ((v.startsInMemberState && v.transit || v.startsInThirdTerritory) && !v.provesTaxedAcquisition)

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 1 n.º 2 (reading B): the proof proviso attaches
only to the journey beginning in a third territory. -/
def scopeReadingB (v : Voyage) : Bool :=
  v.directFromThird || v.startsInMemberState && v.transit || (v.startsInThirdTerritory && !v.provesTaxedAcquisition)

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 3 n.º 1-2: only occasional imports of goods for
personal or family use or gifts, with no commercial purpose, are exempt. -/
def nonCommercialImport (occasional personalUseOrGift noCommercialObjective : Bool) : Bool :=
  occasional && personalUseOrGift && noCommercialObjective

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 4 n.º 1-3: the monetary threshold per traveller
is 150 € under 15 years old (any transport), otherwise 430 € by air or sea and 300 € otherwise. -/
def moneyThreshold (age : Nat) (t : Transport) : Cents :=
  if age < 15 then euro 150 else if usesAirOrSea t then euro 430 else euro 300

/-- A good imported in the baggage, other than the products of regime art. 5. -/
structure Good where
  value : Cents
  /-- temporary import, re-import after temporary export, or medicines for the traveller's personal needs (regime art. 4 n.º 5) -/
  notCounted : Bool

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 4 n.º 5: value of the goods that counts against
the threshold. -/
def countedValue : List Good → Cents
  | [] => 0
  | g :: gs => (if g.notCounted then 0 else g.value) + countedValue gs

/-- Value of the goods chosen to be exempt (a counted good is exempt only as a whole). -/
def exemptValue : List (Good × Bool) → Cents
  | [] => 0
  | (g, b) :: r => (if b && !g.notCounted then g.value else 0) + exemptValue r

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 4 n.º 4: when the total exceeds the threshold,
exemption is granted for whole goods up to the threshold; a good cannot be split. -/
def admissibleExemption (threshold : Cents) (sel : List (Good × Bool)) : Prop := exemptValue sel ≤ threshold

/-- Products of Mapa I a): tobacco. -/
structure TobaccoQty where
  cigarettes : Nat
  cigarillos : Nat
  cigars : Nat
  smokingTobaccoGrams : Nat

/-- Products of Mapa I b)-d), in millilitres. `strongMl`: spirits above 22 % vol or undenatured ethyl alcohol of 80 % vol or
more; `weakMl`: alcoholic drinks of 22 % vol or less. -/
structure DrinkQty where
  strongMl : Nat
  weakMl : Nat
  stillWineMl : Nat
  beerMl : Nat

/-- Tobacco in thousandths of the allowance of Mapa I a), as regime art. 5 n.º 3 adds it up. -/
def tobaccoShare (q : TobaccoQty) : Nat :=
  5 * q.cigarettes + 10 * q.cigarillos + 20 * q.cigars + 4 * q.smokingTobaccoGrams

/-- Alcohol of Mapa I b) in ml of drinks up to 22 % vol; a stronger drink counts twice. -/
def alcoholShare (q : DrinkQty) : Nat := 2 * q.strongMl + q.weakMl

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Mapa I a) with regime art. 5 n.º 3: 200 cigarettes or 100
cigarillos or 50 cigars or 250 g, and any combination whose proportions sum to at most 100 % (scaled to 1000). -/
def tobaccoWithinMapaI (q : TobaccoQty) : Bool :=
  decide (tobaccoShare q ≤ 1000)

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Mapa II (crew) with regime art. 6 b): 80 cigarettes or 20
cigarillos or 10 cigars or 50 g, combined proportionally (scaled to 400; reading). -/
def tobaccoWithinMapaII (q : TobaccoQty) : Bool :=
  decide (5 * q.cigarettes + 20 * q.cigarillos + 40 * q.cigars + 8 * q.smokingTobaccoGrams ≤ 400)

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Mapa I b) with regime art. 5 n.º 3: 1 l of strong or 2 l of
weak alcoholic drinks, any combination within 100 % (scaled to 2000 ml of weak). -/
def alcoholWithinMapaI (q : DrinkQty) : Bool := decide (alcoholShare q ≤ 2000)

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Mapa I c) and d): 4 l of still wine and 16 l of beer. -/
def wineBeerWithinMapaI (q : DrinkQty) : Bool := decide (q.stillWineMl ≤ 4000) && decide (q.beerMl ≤ 16000)

/-- What is taxed of a quantity above its limit: only the excess (the reading followed). -/
def onlyExcess (limit quantity : Nat) : Nat := quantity - limit

/-- The other reading: above the limit, the whole quantity is taxed. -/
def wholeGroup (limit quantity : Nat) : Nat := if quantity ≤ limit then 0 else quantity

/-- What is taxed of each group of Mapa I. -/
structure TaxedMapaI where
  /-- on the scale of `tobaccoShare` (5 for each cigarette) -/
  tobacco : Nat
  /-- on the scale of `alcoholShare` -/
  alcohol : Nat
  stillWineMl : Nat
  beerMl : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 5 n.º 1 a), 2 and
3: each group of Mapa I is exempt within its own limit, and only for travellers aged 17 or more.
`taxed` is the reading of what is taxed above a limit. -/
def taxedMapaI (taxed : Nat → Nat → Nat) (age : Nat) (t : TobaccoQty) (d : DrinkQty) :
    TaxedMapaI :=
  let limit (l : Nat) : Nat := if age < 17 then 0 else l
  { tobacco := taxed (limit 1000) (tobaccoShare t)
    alcohol := taxed (limit 2000) (alcoholShare d)
    stillWineMl := taxed (limit 4000) d.stillWineMl
    beerMl := taxed (limit 16000) d.beerMl }

/-- Where the fuel is carried (regime art. 5 n.º 1 b)). -/
inductive FuelTank
  | normal
  | portable
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 5 n.º 1 b): fuel
taxed in each tank, at any age. The normal tank has no limit, a portable tank has one of 10 l. -/
def fuelTaxedMl (taxed : Nat → Nat → Nat) : FuelTank → Nat → Nat
  | .normal, _ => 0
  | .portable, ml => taxed 10000 ml

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 6: crew on a professional trip get the arts. 4
and 5 exemptions only if the counted total is at most 200 € and the tobacco is within Mapa II. -/
def crewConditions (onProfessionalTrip : Bool) (counted : Cents) (tobacco : TobaccoQty) : Bool :=
  onProfessionalTrip && decide (counted ≤ euro 200) && tobaccoWithinMapaII tobacco

/-- Source: Lei 64-A/2008 [decreto] art. 116 n.º 1 (vigor 1900-01-01). Regime art. 7: a tax is collected only if its amount is
more than 10 €. -/
def collectable (amount : Cents) : Bool := decide (euro 10 < amount)

theorem exemptValue_all (gs : List Good) : exemptValue (gs.map fun g => (g, true)) = countedValue gs := by
  induction gs with
  | nil => rfl
  | cons g gs ih => simp [exemptValue, countedValue, ih]; split <;> simp_all

/-- Exempting every good is admissible exactly when the counted total is within the threshold. -/
theorem all_exempt_iff (thr : Cents) (gs : List Good) :
    admissibleExemption thr (gs.map fun g => (g, true)) ↔ countedValue gs ≤ thr := by
  unfold admissibleExemption; rw [exemptValue_all]

/-- Goods cannot be split: with goods of 300 € and 200 € and the 430 € threshold, no admissible choice exempts more than
300 €, although 430 € is the threshold. -/
theorem no_splitting_cliff :
    ∀ b1 b2 : Bool, admissibleExemption (euro 430)
      [(⟨euro 300, false⟩, b1), (⟨euro 200, false⟩, b2)] → exemptValue [(⟨euro 300, false⟩, b1), (⟨euro 200, false⟩, b2)] ≤ euro 300 := by
  intro b1 b2 h
  cases b1 <;> cases b2 <;> simp [admissibleExemption, exemptValue, euro] at h ⊢

/-- 300 cigarettes: tax is due on 100 of them; in the other reading, on all. -/
theorem excess_cigarettes :
    (taxedMapaI onlyExcess 30 ⟨300, 0, 0, 0⟩ ⟨0, 0, 0, 0⟩).tobacco = 5 * 100 ∧
    (taxedMapaI wholeGroup 30 ⟨300, 0, 0, 0⟩ ⟨0, 0, 0, 0⟩).tobacco = 5 * 300 := by decide

/-- 17 l of beer are taxed on one litre and leave 100 cigarettes exempt. -/
theorem excess_beer_leaves_tobacco :
    taxedMapaI onlyExcess 30 ⟨100, 0, 0, 0⟩ ⟨0, 0, 0, 17000⟩ = ⟨0, 0, 0, 1000⟩ := by decide

/-- 11 l in a portable tank are taxed on one litre. -/
example : fuelTaxedMl onlyExcess .portable 11000 = 1000 := by decide

/-- In both readings, for a traveller of 17 or more no product of Mapa I is taxable exactly when
every limit is respected. Above a limit the tax may still not be collected, if it is at most 10 €
(regime art. 7). -/
theorem nothing_taxed_iff (age : Nat) (t : TobaccoQty) (d : DrinkQty) (h : 17 ≤ age) :
    (taxedMapaI onlyExcess age t d = ⟨0, 0, 0, 0⟩ ↔
      tobaccoWithinMapaI t && alcoholWithinMapaI d && wineBeerWithinMapaI d) ∧
    (taxedMapaI wholeGroup age t d = ⟨0, 0, 0, 0⟩ ↔
      tobaccoWithinMapaI t && alcoholWithinMapaI d && wineBeerWithinMapaI d) := by
  have h' : ¬ age < 17 := by omega
  simp only [taxedMapaI, onlyExcess, wholeGroup, tobaccoWithinMapaI, alcoholWithinMapaI,
    wineBeerWithinMapaI, h', if_false, TaxedMapaI.mk.injEq, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · omega
  · repeat' split
    all_goals omega

/-- Mapa II is stricter than Mapa I: a crew member within Mapa II is within Mapa I. -/
theorem mapaII_implies_mapaI (q : TobaccoQty) : tobaccoWithinMapaII q = true → tobaccoWithinMapaI q = true := by
  simp only [tobaccoWithinMapaII, tobaccoWithinMapaI, tobaccoShare, decide_eq_true_eq]
  intro h; omega

/-- Cliff of regime art. 6 a): a crew member with 200 € of goods meets the conditions, with one cent more none of the
exemptions apply (a traveller who is not crew can have up to 300 € exempt). -/
theorem crew_cliff (q : TobaccoQty) (h : tobaccoWithinMapaII q = true) :
    crewConditions true (euro 200) q = true ∧ crewConditions true (euro 200 + 1) q = false := by
  simp [crewConditions, h, euro]

/-- The threshold of a traveller under 15 (150 €) is below the total allowed to a crew member
(200 €). -/
theorem under15_threshold_below_crew_total (t : Transport) : moneyThreshold 14 t < euro 200 := by
  simp [moneyThreshold, euro]

/-- The monetary threshold is never above 430 € and a younger traveller never has more than an older one on the same
transport (monotone at the age-15 boundary). -/
theorem threshold_age_monotone (a b : Nat) (t : Transport) (h : a ≤ b) : moneyThreshold a t ≤ moneyThreshold b t := by
  unfold moneyThreshold; split <;> split <;> simp [euro] <;> split <;> simp_all <;> omega

/-- The two readings of regime art. 1 n.º 2 differ exactly when the goods do not come directly
from a third country, the journey starts in a Member State and goes through a third country
(landing), and the traveller proves taxed acquisition: reading A excludes it, reading B includes
it. -/
theorem scope_readings_differ (v : Voyage) :
    regimeApplies v ≠ scopeReadingB v ↔
      v.directFromThird = false ∧ v.startsInMemberState = true ∧ v.transit = true ∧
        v.provesTaxedAcquisition = true := by
  obtain ⟨a, b, c, d, e, f⟩ := v
  revert a b c d e f
  decide

/-- Overflight without landing never makes a journey from a Member State fall within n.º 2. -/
theorem overflight_not_transit (v : Voyage) (h : v.overflightOnly = true) :
    v.directFromThird = false → v.startsInThirdTerritory = false → regimeApplies v = false := by
  intro h1 h2
  simp [regimeApplies, Voyage.transit, h, h1, h2]

/-- Regime art. 7 is per tax: 8 € of VAT and 8 € of IEC are both left uncollected although together they exceed 10 €. -/
theorem minimum_collection_per_tax : collectable (euro 8) = false ∧ euro 8 + euro 8 > euro 10 := by
  decide

/-! ## Art. 118 — VAT authorisation -/

inductive ServiceKind
  | general
  | immovable
  | passengerTransport
  /-- cultural and similar services, and restaurants and catering not on board (n.º 2 c) iii)) -/
  | culturalEtc
  | onboardCatering
  | shortTermVehicleRental
  | intermediary
  | goodsTransportExtraCommunity
  | goodsTransportIntraCommunity
  | ancillaryOrExpertiseOnMovables
  deriving DecidableEq, Repr

inductive Place
  | recipientSeat
  | supplierSeat
  | immovableSite
  | distanceTravelled
  | wherePerformed
  | departure
  | placeAtDisposal
  | mainOperation
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 2 (vigor 1900-01-01). Alínea c): rules that apply whatever the recipient. -/
def derogationForAll : ServiceKind → Option Place
  | .immovable => some .immovableSite
  | .passengerTransport => some .distanceTravelled
  | .culturalEtc => some .wherePerformed
  | .onboardCatering => some .departure
  | .shortTermVehicleRental => some .placeAtDisposal
  | _ => none

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 2 (vigor 1900-01-01). Alínea d) i)-iv): rules for non-taxable recipients. -/
def derogationNonTaxable : ServiceKind → Option Place
  | .intermediary => some .mainOperation
  | .goodsTransportExtraCommunity => some .distanceTravelled
  | .goodsTransportIntraCommunity => some .departure
  | .ancillaryOrExpertiseOnMovables => some .wherePerformed
  | _ => none

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 2 (vigor 1900-01-01). Alíneas a)-d): c) overrides a) and b); for a taxable
recipient (including registered legal persons) the place is the recipient's seat (a); otherwise d) applies, else the supplier's
seat (b). -/
def authorisedPlace (k : ServiceKind) (recipientTaxable : Bool) : Place :=
  match derogationForAll k with
  | some p => p
  | none => if recipientTaxable then .recipientSeat else (derogationNonTaxable k).getD .supplierSeat

/-- The alínea c) rules do not depend on the recipient. -/
theorem derogation_c_independent_of_recipient (k : ServiceKind) (p : Place) (h : derogationForAll k = some p) (b : Bool) :
    authorisedPlace k b = p := by
  simp [authorisedPlace, h]

/-- For a taxable recipient the place is the recipient's seat unless alínea c) applies; the alínea d) rules are never reached. -/
theorem taxable_recipient_seat (k : ServiceKind) (h : derogationForAll k = none) :
    authorisedPlace k true = .recipientSeat := by
  simp [authorisedPlace, h]

/-- For every service modelled here, the place depends on whether the recipient is taxable exactly
when alínea c) does not apply. The services of n.º 2 d) v) and vi) are left out: there, the place of
a non-taxable recipient is also that of the recipient. -/
theorem place_depends_on_recipient_status (k : ServiceKind) :
    authorisedPlace k true ≠ authorisedPlace k false ↔ derogationForAll k = none := by
  cases k <;> decide

/-- Which kinds of period the refund-request amount thresholds distinguish. -/
inductive RefundPeriod
  | partOfYear (months : Nat)
  | wholeYearOrRemainder
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 4 (vigor 1900-01-01). Alínea b): requests must exceed 400 € for periods under a
calendar year and of at least three months, and 50 € for a calendar year or the remainder of one. A part-year period of
fewer than three months (or of twelve or more) is not covered. -/
def refundMinimum : RefundPeriod → Option Cents
  | .partOfYear m => if 3 ≤ m ∧ m < 12 then some (euro 400) else none
  | .wholeYearOrRemainder => some (euro 50)

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 4 (vigor 1900-01-01). Alínea b): the request is admissible if its amount is
strictly above the minimum of its period. -/
def refundRequestAdmissible (p : RefundPeriod) (amount : Cents) : Bool :=
  match refundMinimum p with
  | some m => decide (m < amount)
  | none => false

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 4 (vigor 1900-01-01). Alínea c): four months to decide, six or eight if the tax
authority asked for one or two further pieces of information (two or more is read as eight). -/
def decisionMonths (infoRequests : Nat) : Nat := 4 + 2 * min infoRequests 2

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 4 (vigor 1900-01-01). Alínea c): last day for the
decision; a Sunday or holiday passes to the next working day (LGT art. 57 n.º 3, CC art. 279 e)). -/
def decisionDeadline (received : Date) (infoRequests : Nat) : Date :=
  Date.ofDays (Law.Prazos.roll (Law.Prazos.ccOpen Law.Prazos.pt)
    (Law.Prazos.addMonths received (decisionMonths infoRequests)).toDays)

/-- 4 October 2009 is a Sunday and the 5th a holiday. -/
example : decisionDeadline ⟨2009, 6, 4⟩ 0 = ⟨2009, 10, 6⟩ := by decide +kernel

/-- Source: Lei 64-A/2008 [decreto] art. 118 n.º 4 (vigor 1900-01-01). Alínea d): payment within 10 working days (`isWorking` is
the calendar of working days, as day numbers) after the end of the decision period. -/
def paymentDeadline (isWorking : Nat → Bool) (decisionEnd : Date) : Nat :=
  Law.Prazos.addC isWorking decisionEnd.toDays 10

/-- Gap: a part-year period of two months that is not the remainder of a calendar year has no minimum, so no request is
admissible whatever the amount. -/
theorem short_period_gap (a : Cents) : refundRequestAdmissible (.partOfYear 2) a = false := by
  simp [refundRequestAdmissible, refundMinimum]

/-- The decision period is 4, 6 or 8 months and never more. -/
theorem decisionMonths_bounds (n : Nat) : 4 ≤ decisionMonths n ∧ decisionMonths n ≤ 8 := by
  unfold decisionMonths; omega

/-- Payment can be later than the end of the decision period by at least 10 days. -/
theorem payment_after_decision (c : Nat → Bool) (d : Date) : d.toDays + 10 ≤ paymentDeadline c d := by
  exact Law.Prazos.addC_ge c d.toDays 10

/-! ## Art. 122 -/

/-- Source: Lei 64-A/2008 [decreto] art. 122 (vigor 1900-01-01). Alínea b): the stamp-duty rate on prizes or bets of the
Santa Casa games may be up to 10 % (milli-percent). -/
def stampDutyRateAuthorised (r : Rate) : Bool := decide (0 ≤ r ∧ r ≤ 10000)

/-! ## Art. 124 -/

/-- What the report must contain (n.º 1 to 3). -/
structure FraudReport where
  results : Bool
  additionalAssessmentsValue : Bool
  collectionsRecoveredByTax : Bool
  inspectionStatistics : Bool
  indirectAssessmentAndBankSecrecyResults : Bool
  adequacyAssessment : Bool
  infractionStatisticsAggregated : Bool

/-- Source: Lei 64-A/2008 [decreto] art. 124 n.º 1 (vigor 1900-01-01). The Government presents the report by the end of
February 2009 (2009-02-28). -/
def fraudReportOnTime (submitted : Date) : Bool := decide (submitted ≤ Date.mk 2009 2 28)

/-- Source: Lei 64-A/2008 [decreto] art. 124 n.º 2 (vigor 1900-01-01). The report contains the listed items (n.º 1, 2 and 3). -/
def fraudReportComplete (r : FraudReport) : Bool :=
  r.results && r.additionalAssessmentsValue && r.collectionsRecoveredByTax && r.inspectionStatistics &&
    r.indirectAssessmentAndBankSecrecyResults && r.adequacyAssessment && r.infractionStatisticsAggregated

/-! ## Art. 125 -/

/-- Source: Lei 64-A/2008 [decreto] art. 125 n.º 2 (vigor 1900-01-01). Alínea a) of n.º 3: tax courts may be split into at
most three levels of specialisation (grande, média and pequena instância). -/
def taxCourtLevelsAllowed (levels : Nat) : Bool := decide (levels ≤ 3)

/-- Source: Lei 64-A/2008 [decreto] art. 125 n.º 4 (vigor 1900-01-01). Last of the 180 days of the
authorisation, counted from the entry into force, that day excluded. -/
def authorisationLastDay : Date := Date.addDays entryIntoForce 180

/-- The other reading of the 180 days: the day of the entry into force is the first. -/
def authorisationLastDayB : Date := Date.addDays entryIntoForce 179

/-- Source: Lei 64-A/2008 [decreto] art. 125 n.º 4 (vigor 1900-01-01). The authorisation can be used
on `day`: from the entry into force to the last day. -/
def authorisationUsable (day : Date) : Bool :=
  decide (entryIntoForce ≤ day) && decide (day ≤ authorisationLastDay)

theorem authorisation_last_day :
    authorisationLastDay = ⟨2009, 6, 30⟩ ∧ authorisationLastDayB = ⟨2009, 6, 29⟩ := by
  decide +kernel

example : authorisationUsable ⟨2008, 12, 31⟩ = false := by decide

/-! ## Art. 126 -/

/-- Source: Lei 64-A/2008 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Alínea a) i): a person becoming resident must not have
been taxed as resident in any of the five years before the year of acquisition. -/
def mayRegisterNonHabitual (taxedAsResident : Nat → Bool) (acquisitionYear : Nat) : Bool :=
  (List.range 5).all fun i => !taxedAsResident (acquisitionYear - 1 - i)

/-- Source: Lei 64-A/2008 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Alínea a) ii) and iii): the right lasts ten consecutive
years from registration, and in each year requires residence for IRS. -/
def nonHabitualInYear (registrationYear year : Nat) (residentThatYear : Bool) : Bool :=
  decide (registrationYear ≤ year ∧ year < registrationYear + 10) && residentThatYear

/-- Source: Lei 64-A/2008 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Alínea f): net category A income from high-value
activities of non-habitual residents is taxed at 20 % (units of 10⁻⁵ cent). -/
def nonHabitualCategoryATax (netIncome : Cents) : Int := scaled netIncome 20000

/-- Source: Lei 64-A/2008 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Alínea b): the category A income is not aggregated unless
the holder opts to. -/
def categoryAAggregated (holderOpts : Bool) : Bool := holderOpts

/-- Having been taxed as resident six years before is not an obstacle, five years before is. -/
theorem lookback_boundary (y : Nat) (hy : 6 ≤ y) :
    mayRegisterNonHabitual (fun z => decide (z = y - 6)) y = true ∧
    mayRegisterNonHabitual (fun z => decide (z = y - 5)) y = false := by
  constructor <;> simp [mayRegisterNonHabitual, List.range_succ] <;> omega

/-! ## Art. 129 to 131 -/

/-- Source: Lei 64-A/2008 [decreto] art. 129 n.º 1 (vigor 1900-01-01). Alínea c): the Government may settle the balance of
debits and credits existing until 2008-12-31 between State and autonomous regions or municipalities up to 7,5 million
euros. -/
def settlementBalanceAllowed (balance : Cents) : Bool := decide (balance ≤ millionTenths 75)

/-- Source: Lei 64-A/2008 [decreto] art. 130 (vigor 1900-01-01). Leasing charges for public investment contracts: at most
49 533 000 euros. -/
def leaseChargesAllowed (charges : Cents) : Bool := decide (charges ≤ euro 49533000)

/-- Source: Lei 64-A/2008 [decreto] art. 131 n.º 2 (vigor 2009-03-11). Alíneas a) and b) with n.º 3 and 4: advances (including those
made until 2008) for the FEDER group may not exceed 1300 million and for the FEOGA group 430 million at any moment; the
limits can be offset against each other (n.º 3: `shift` moves limit from the second group to the first, and needs the
authorisation of the member of Government). -/
def advancesWithinLimits (federGroup feogaGroup shift : Cents) (shiftAuthorised : Bool) : Bool :=
  (decide (shift = 0) || shiftAuthorised) &&
    decide (federGroup ≤ millionTenths 13000 + shift) && decide (feogaGroup ≤ millionTenths 4300 - shift)

/-- Source: Lei 64-A/2008 [decreto] art. 131 n.º 6 (vigor 2009-03-11). Advances on FSE transfers, counting those made since
2007, may not exceed 350 million at any moment. -/
def fseAdvancesAllowed (advances : Cents) : Bool := decide (advances ≤ millionTenths 3500)

/-- Source: Lei 64-A/2008 [decreto] art. 131 n.º 1 (vigor 2009-03-11). The Treasury operations for QCA III and QREN, and (n.º 7)
the FSE advances, must be regularised by the end of the 2010 budget year (2010-12-31). -/
def regularisedInTime (day : Date) : Bool := decide (day ≤ Date.mk 2010 12 31)

/-- Source: Lei 64-A/2008 [decreto] art. 131 n.º 5 (vigor 2009-03-11). FEAGA operations are regularised when the Union
reimburses: if reimbursed, they must have been regularised at that moment. -/
def feagaRegularised (reimbursed regularisedAtReimbursement : Bool) : Bool := !reimbursed || regularisedAtReimbursement

/-- Whatever the authorised shift, the two groups together never get more than 1 730 million. -/
theorem advances_total_bound (a b s : Int) (ok : Bool) (h : advancesWithinLimits a b s ok = true) :
    a + b ≤ millionTenths 17300 := by
  simp only [advancesWithinLimits, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨_, h1⟩, h2⟩ := h
  have h1' : a ≤ 13000 * 10000000 + s := h1
  have h2' : b ≤ 4300 * 10000000 - s := h2
  unfold millionTenths; omega

/-! ## Art. 134 -/

/-- Facts about the State's holding in a company. -/
structure Holding where
  /-- share of the capital in milli-percent -/
  shareMilliPct : Nat
  value : Cents
  reducedLiquidity : Bool
  companyHadNegativeResultsLast5Years : Bool
  companyPaidNoDividendsLast5Years : Bool
  /-- forfeited to the State, or from succession, prescription or extinction of a corporate member (n.º 1 a) -/
  originA : Bool
  /-- from conversion of credits into capital in a recovery or insolvency process (n.º 1 b) -/
  originB : Bool

/-- Source: Lei 64-A/2008 [decreto] art. 134 n.º 1 (vigor 1900-01-01). The State may withdraw as a member, besides the grounds in
CSC art. 240 n.º 1 (`cscGround`), from a holding of at most 10 % worth at most 2 500 €, with reduced liquidity, in a company
with negative results or no dividends in the last five years, if the holding has origin a) or b). -/
def stateMayWithdraw (cscGround : Bool) (h : Holding) : Bool :=
  cscGround ||
    (decide (h.shareMilliPct ≤ 10000) && decide (h.value ≤ euro 2500) && h.reducedLiquidity &&
      (h.companyHadNegativeResultsLast5Years || h.companyPaidNoDividendsLast5Years) && (h.originA || h.originB))

/-- Source: Lei 64-A/2008 [decreto] art. 134 n.º 3 (vigor 1900-01-01). The withdrawal must be published on the website of the
Direcção-Geral do Tesouro e Finanças. -/
def withdrawalPublicised (publishedOnWebsite : Bool) : Bool := publishedOnWebsite

/-- A holding without origin a) or b) can only be left through the CSC grounds. -/
theorem no_origin_no_new_ground (h : Holding) (ho : h.originA = false) (hb : h.originB = false) :
    stateMayWithdraw false h = false := by
  simp [stateMayWithdraw, ho, hb]

/-! ## Art. 136 -/

/-- Budget classifications of art. 136 n.º 1. -/
inductive Rubrica
  | currentTransfers
  | subsidies
  | financialAssets
  | otherCurrentExpenses
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 64-A/2008 [decreto] art. 136 n.º 1 (vigor 1900-01-01). Balances of those four classifications of chapter 60 of the
2009 budget can pay expenses payable up to 2010-02-15 if the obligation was constituted by 2009-12-31 and the amount was
then known or estimable. -/
def balanceUsable (r : Rubrica) (chapter60 : Bool) (payableOn constituted : Date) (amountKnownOrEstimable : Bool) : Bool :=
  (match r with | .other => false | _ => true) && chapter60 && decide (payableOn ≤ Date.mk 2010 2 15) &&
    decide (constituted ≤ Date.mk 2009 12 31) && amountKnownOrEstimable

/-- Source: Lei 64-A/2008 [decreto] art. 136 n.º 2 (vigor 1900-01-01). The special account is closed by 2010-02-15. -/
def specialAccountClosedInTime (closing : Date) : Bool := decide (closing ≤ Date.mk 2010 2 15)

/-! ## Art. 139 to 151 — borrowing ceilings -/

/-- Source: Lei 64-A/2008 [decreto] art. 139 n.º 1 (vigor 2010-01-04). Ceiling of the increase in direct net global debt:
15 011,7 million euros. -/
def ceiling139 : Cents := millionTenths 150117

/-- Source: Lei 64-A/2008 [decreto] art. 141 (vigor 1900-01-01). Extra ceiling for the extraordinary settlement of public
debts: 1 700 million euros, in addition to art. 139. -/
def extra141 : Cents := millionTenths 17000

/-- Source: Lei 64-A/2008 [decreto] art. 149 (vigor 2010-01-04). Extra ceiling for financial stability: 15 096,2 million euros, in
addition to art. 139. -/
def extra149 : Cents := millionTenths 150962

/-- Source: Lei 64-A/2008 [decreto] art. 139 n.º 1 (vigor 2010-01-04). Whether each increase is within its own ceiling
(arts. 139, 141 and 149 are separate ceilings that add up). -/
def increasesWithinCeilings (inc139 inc141 inc149 : Cents) : Bool :=
  decide (inc139 ≤ ceiling139) && decide (inc141 ≤ extra141) && decide (inc149 ≤ extra149)

/-- Source: Lei 64-A/2008 [decreto] art. 139 n.º 2 (vigor 2010-01-04). The increase of the art. 139 ceiling over the Lei 10/2009
ceiling (`old139`) is offset by an equal reduction of the art. 149 ceiling (`old149` to `new149`). -/
def offsetConsistent (old139 new139 old149 new149 : Cents) : Prop := new139 - old139 = old149 - new149

/-- Source: Lei 10/2009 [decreto] art. 5 (vigor 1900-01-01), which gave art. 139 its earlier
wording: 10 107,9 million euros. -/
def ceiling139Lei10 : Cents := millionTenths 101079

/-- With that earlier ceiling, n.º 2 holds only if the ceiling of art. 149 was 20 000 million. -/
theorem old149_implied (old149 : Int) :
    offsetConsistent ceiling139Lei10 ceiling139 old149 extra149 ↔
      old149 = millionTenths 200000 := by
  have h : offsetConsistent ceiling139Lei10 ceiling139 old149 extra149 ↔
      (150117 * 10000000 - 101079 * 10000000 : Int) = old149 - 150962 * 10000000 := Iff.rfl
  rw [h]
  unfold millionTenths
  omega

/-- Source: Lei 64-A/2008 [decreto] art. 140 n.º 1 (vigor 1900-01-01). IHRU loans for the "Realojamento" project are limited to
150 million euros (alínea a); and, n.º 2, they count against the art. 139 global ceiling: `otherIncrease` is what else
counts against it. -/
def ihruLoansAllowed (ihruLoans otherIncrease : Cents) : Bool :=
  decide (ihruLoans ≤ millionTenths 1500) && decide (otherIncrease + ihruLoans ≤ ceiling139)

/-- An amortisation of public debt (art. 142 n.º 1 b)). -/
structure Amortisation where
  atMaturity : Bool
  contractualValue : Cents
  marketCost : Cents
  /-- made by the Fundo de Regularização da Dívida Pública with privatisation proceeds (n.º 2) -/
  frdpFromPrivatisation : Bool

/-- Value of an amortisation for the ceiling: contractual value at maturity, market cost if early; zero for the FRDP ones. -/
def Amortisation.counted (a : Amortisation) : Cents :=
  if a.frdpFromPrivatisation then 0 else if a.atMaturity then a.contractualValue else a.marketCost

def countedAmortisations : List Amortisation → Cents
  | [] => 0
  | a :: as => a.counted + countedAmortisations as

/-- Source: Lei 64-A/2008 [decreto] art. 142 n.º 1 (vigor 2009-03-11). Ceiling on the net proceeds of the debt issued: the sum of
the increase ceilings of arts. 139, 141 and 149, of the amortisations of the year (n.º 1 b and n.º 2) and of the market
cost of other debt-reduction operations (alínea c). -/
def issuanceCeiling (amortisations : List Amortisation) (otherReductionCost : Cents) : Cents :=
  (ceiling139 + extra141 + extra149) + countedAmortisations amortisations + otherReductionCost

/-- Source: Lei 64-A/2008 [decreto] art. 142 n.º 1 (vigor 2009-03-11). The net proceeds within the ceiling. -/
def issuanceAllowed (netProceeds : Cents) (amortisations : List Amortisation) (otherReductionCost : Cents) : Bool :=
  decide (netProceeds ≤ issuanceCeiling amortisations otherReductionCost)

/-- Source: Lei 64-A/2008 [decreto] art. 142 n.º 3 (vigor 2009-03-11). The term of the loans, from
the issue to the maturity, may not exceed 50 years. -/
def termAllowed (issued maturity : Date) : Bool :=
  decide (maturity ≤ Law.Prazos.addMonths issued 600)

/-- 50 years are allowed, 50 years and one month are not. -/
example :
    termAllowed ⟨2009, 5, 15⟩ ⟨2059, 5, 15⟩ = true ∧
    termAllowed ⟨2009, 5, 15⟩ ⟨2059, 6, 15⟩ = false := by decide

/-- Source: Lei 64-A/2008 [decreto] art. 143 n.º 1 (vigor 1900-01-01). Foreign-currency exposure may not exceed 10 % of the
direct public debt at any time (exact test, milli-percent). -/
def exposureWithinLimit (exposure totalDebt : Cents) : Bool := decide (exposure * 100000 ≤ totalDebt * 10000)

/-- Source: Lei 64-A/2008 [decreto] art. 143 n.º 2 (vigor 1900-01-01). Exposure is the amount of the financial liabilities,
including derivatives linked to loans, whose exchange risk is not covered (liabilities as value and covered flag). -/
def exposure : List (Cents × Bool) → Cents
  | [] => 0
  | (v, covered) :: r => (if covered then 0 else v) + exposure r

/-- Source: Lei 64-A/2008 [decreto] art. 144 (vigor 1900-01-01). Outstanding floating debt at any moment: at most 20 000 million
euros. -/
def floatingDebtAllowed (outstanding : Cents) : Bool := decide (outstanding ≤ millionTenths 200000)

/-- Source: Lei 64-A/2008 [decreto] art. 151 n.º 1 (vigor 2010-01-04). Madeira may agree new loans not raising its net debt by
more than 79 million euros, ignoring (n.º 2) the loans and amortisations for EU-co-financed projects that the dispatch of the
finance minister excepts (`excepted`). -/
def madeiraLoansAllowed (netDebtIncrease excepted : Cents) : Bool := decide (netDebtIncrease - excepted ≤ millionTenths 790)

/-- Source: Lei 64-A/2008 [decreto] art. 151 n.º 3 (vigor 2010-01-04). Net regional debt: financial liabilities (loans, financial
leases, supplier debts) minus financial assets (cash, deposits, treasury investments). -/
def regionalNetDebt (liabilities assets : List Cents) : Cents := sumC liabilities - sumC assets

/-- The three ceilings add up to 31 807,9 million euros of increase in net debt. -/
theorem total_increase_ceiling : ceiling139 + extra141 + extra149 = millionTenths 318079 := by decide

/-- A reduction of the art. 149 ceiling equal to the increase of the art. 139 one leaves the sum of both unchanged. -/
theorem offset_keeps_sum (o39 n39 o49 n49 : Int) (h : offsetConsistent o39 n39 o49 n49) : n39 + n49 = o39 + o49 := by
  have h' : n39 - o39 = o49 - n49 := h
  omega

/-- Amortisations by the FRDP with privatisation proceeds add nothing to the issuance ceiling. -/
theorem frdp_adds_nothing (a : Amortisation) (h : a.frdpFromPrivatisation = true) : a.counted = 0 := by
  simp [Amortisation.counted, h]

/-- Issuing more than the three ceilings plus amortisations needs the amortisations: with none, the issuance ceiling is the
sum of the ceilings plus the other reductions. -/
theorem ceiling_without_amortisations (c : Cents) :
    issuanceCeiling [] c = millionTenths 318079 + c := by
  simp [issuanceCeiling, countedAmortisations]; unfold ceiling139 extra141 extra149 millionTenths; omega

/-! ## Art. 157, 163, 168, 170 -/

/-- Source: Lei 64-A/2008 [decreto] art. 157 (vigor 1900-01-01). The pilot districts must be installed by 2009-04-20. -/
def pilotDistrictsInstalledInTime (installed : Date) : Bool := decide (installed ≤ Date.mk 2009 4 20)

/-- Source: Lei 64-A/2008 [decreto] art. 163 (vigor 1900-01-01). Turismo de Portugal may use up to 25 million euros of its
carried-over balance. -/
def turismoUseAllowed (amount : Cents) : Bool := decide (amount ≤ millionTenths 250)

/-- Source: Lei 64-A/2008 [decreto] art. 168 (vigor 1900-01-01). The rate of the tax on cosmetics and personal hygiene products
(DL 312/2002 art. 1 n.º 1 a) is 1 % in 2009 (milli-percent); the article sets nothing for other years. -/
def cosmeticsRate (year : Nat) : Option Rate := if year = 2009 then some 1000 else none

/-- Source: Lei 64-A/2008 [decreto] art. 170 n.º 1 (vigor 1900-01-01). A compulsory deposit with the
CGD goes to IGFIJ at once if it existed when DL 324/2003 entered into force (`entryDL324`) and was
not transferred yet. No formality is needed, in particular no court order. -/
def depositToTransfer (constituted entryDL324 : Date) (alreadyTransferred : Bool) : Bool :=
  decide (constituted ≤ entryDL324) && !alreadyTransferred

/-- Source: Lei 64-A/2008 [decreto] art. 170 n.º 2, 3 (vigor 1900-01-01). Last day for CGD to send
IGFIJ the lists of the accounts transferred and of those of judicial entities not transferred: 30
days after `start`. Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def accountListsDeadline (start : Date) : Date :=
  Date.ofDays (Law.Prazos.ccEnd Law.Prazos.pt start.toDays 30)

/-- 1 February 2009 is a Sunday. -/
example : accountListsDeadline ⟨2009, 1, 2⟩ = ⟨2009, 2, 2⟩ := by decide +kernel

/-- Only 2009 has a rate: a gap for any other year. -/
theorem cosmetics_rate_only_2009 (y : Nat) (h : y ≠ 2009) : cosmeticsRate y = none := by
  simp [cosmeticsRate, h]

end Law.Acts.Lei_64_A_2008.P002
