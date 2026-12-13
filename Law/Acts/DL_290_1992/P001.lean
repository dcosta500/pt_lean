import Law.Common

/-!
# Regime do IVA nas transacções intracomunitárias (DL 290/92, anexo) — batch 001

## Formalized
Articles 5, 6, 7, 7-A, 16, 25, 26, 27 and 30 of the `anexo` context.

## Modelling choices
* Money is `Cents`. The 10 000 € of artigo 5 / 25 is `derogationThreshold = 1 000 000` cents; the 50 000 € of artigo 30 is
  `recapThreshold`. The threshold of artigo 6.º-A do Código do IVA (distance sales) is a parameter.
* Facts that depend on other acts or on judgment (that the taxpayer is one of those of artigo 2 n.º 1 b) or c), that a
  supply is exempt under a given letter of artigo 14 do CIVA, that a transfer is "para as necessidades da empresa") are
  `Bool` or `String` inputs. Letters of the CIVA are `String`s ("d", ..., "aa", "bb").
* Dates use `Law.Date`; "mês seguinte" and "N meses" are computed by the helpers `endOfNextMonth`, `dayOfNextMonth`,
  `addMonths` (a day beyond the end of the target month is cut back to its last day).
* Artigo 6: lengths are in millimetres (7,5 m = 7500), engine power in tenths of kW (7,2 kW = 72).

## Readings
* 5 n.º 1 c): "não tenha excedido, no ano civil anterior ou no ano civil em curso" is read as: neither year exceeded.
  "ou, tratando-se de uma única aquisição, não exceda" is an alternative test for a single acquisition. The global value
  is the one of n.º 2 (excluding new means of transport and excise goods), net of VAT paid in the departure State.
  The regime is decided per acquisition: a new means of transport is taxed (b), without taking the others out.
* 5 n.º 3: "dois anos" is 24 months from the option date; leaving is allowed when 24 months have elapsed (>=).
* 6 n.º 2: a means of transport is "not new" only if both a) (more than 3 or 6 months after first use, strictly) and
  b) (more than the distance/hours, strictly) hold; so it is new if either fails.
* 7 n.º 4: the year starts on the arrival date; the first event (by date; on a tie the earlier in the list) decides:
  a sale to the nominated buyer ends the regime with no deemed transfer, any other listed event is a deemed transfer at
  its date, and with no event inside the year the deemed transfer is the last day of the year (the anniversary).
* 16 n.º 5/6: the guarantee is "mantida pelo prazo máximo de 30 dias"; day 30 still counts as inside the period.
* 25 n.º 1 b)/c) and 26 n.º 4: "antes de efectuarem" is read as strictly before the date of the acquisition / supply.
* 25 n.º 6 / 26 n.º 7: the declaration is filed in January of a year after the year in which the two years were
  completed, and takes effect on 1 January of the year of filing.
* 30 n.º 2: "durante o trimestre civil em curso ou em qualquer dos quatro trimestres civis anteriores" is the current
  quarter total plus a list of the four previous totals; "superior a" is strict.

## Findings
None. `return_to_derogation_after_lock` records a consequence (not an error): with artigo 25 n.º 6 the exit from the
two-year regime of artigo 5 n.º 3 can never take effect before 1 January of the year after the two years are completed.

## Left out
Nothing of the nine articles; the revoked n.º 6 of artigo 27 has no content. The content of the declarations (arts. 31,
32, 33, 35 CIVA), the art. 23 recapitulative declaration and art. 9, 10, 11 operations are inputs only.
-/

namespace Law.Acts.DL_290_1992.P001

open Law

/-! ## Date helpers (no statutory content) -/

/-- The (year, month) following the month of `t`. -/
def nextMonthOf (t : Date) : Nat × Nat := if t.m = 12 then (t.y + 1, 1) else (t.y, t.m + 1)

/-- Last day of the month following the month of `t`. -/
def endOfNextMonth (t : Date) : Date :=
  ⟨(nextMonthOf t).1, (nextMonthOf t).2, Date.daysInMonth (nextMonthOf t).1 (nextMonthOf t).2⟩

/-- Day `d` of the month following the month of `t`. -/
def dayOfNextMonth (t : Date) (d : Nat) : Date := ⟨(nextMonthOf t).1, (nextMonthOf t).2, d⟩

/-- `t` plus `k` calendar months; a day past the end of the target month is cut to its last day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  ⟨n / 12, n % 12 + 1, min t.d (Date.daysInMonth (n / 12) (n % 12 + 1))⟩

/-! ## Artigo 5 — regime de derrogação -/

/-- Threshold of artigo 5 n.º 1 c) and artigo 25 n.º 4: 10 000 euro. -/
def derogationThreshold : Cents := 1000000

/-- One intra-Community acquisition, with its value net of the VAT due or paid in the Member State of departure. -/
structure Acquisition where
  netValue : Cents
  isNewTransport : Bool
  isExcise : Bool

/-- Source: DL 290/1992 [anexo] art. 5 n.º 2 (vigor 2022-06-28). Global value of acquisitions, excluding new means of
transport and excise goods. -/
def globalValue : List Acquisition → Cents
  | [] => 0
  | a :: t => (if a.isNewTransport || a.isExcise then 0 else a.netValue) + globalValue t

/-- Inputs of the derogation test of artigo 5 n.º 1. -/
structure Art5Input where
  /-- a) taxable person of artigo 2 n.º 1 b) or c) -/
  taxpayerOfArt2_1_bc : Bool
  previousYear : List Acquisition
  currentYear : List Acquisition
  /-- the acquisition is the only one -/
  single : Option Acquisition

/-- Source: DL 290/1992 [anexo] art. 5 n.º 1 c) (vigor 2022-06-28). Value test: neither the previous nor the current
year exceeded the threshold, or, for a single acquisition, it does not exceed it. -/
def valueCondition (i : Art5Input) : Bool :=
  (match i.single with
   | some a => decide (a.netValue ≤ derogationThreshold)
   | none => false) ||
  (decide (globalValue i.previousYear ≤ derogationThreshold) &&
   decide (globalValue i.currentYear ≤ derogationThreshold))

/-- Source: DL 290/1992 [anexo] art. 5 n.º 1 (vigor 2022-06-28). The acquisition `a` is not subject to tax by derogation
when a), b) and c) all hold. -/
def derogationApplies (i : Art5Input) (a : Acquisition) : Bool :=
  i.taxpayerOfArt2_1_bc && !a.isNewTransport && !a.isExcise && valueCondition i

/-- Source: DL 290/1992 [anexo] art. 5 n.º 3 (vigor 2022-06-28). A taxpayer in the derogation may opt for taxation under
artigo 1; the acquisition is taxed if the derogation does not apply or the option was exercised. -/
def acquisitionTaxed (i : Art5Input) (a : Acquisition) (optedForTaxation : Bool) : Bool :=
  !derogationApplies i a || optedForTaxation

/-- Source: DL 290/1992 [anexo] art. 5 n.º 3 (vigor 2022-06-28). The option binds for two years (24 months) from its
date; leaving the regime of taxation is possible once they have elapsed. -/
def mayLeaveOption (optionDate now : Date) : Bool := decide (addMonths optionDate 24 ≤ now)

/-- Letters of artigo 14 n.º 1 do CIVA named in artigo 5 n.º 4: d) to m), v), z) to bb). -/
def art5n4Letters : List String :=
  ["d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "v", "z", "aa", "bb"]

/-- Source: DL 290/1992 [anexo] art. 5 n.º 4 (vigor 2022-06-28). An intra-Community acquisition is not subject to tax if
its transmission in national territory would be exempt under one of the listed letters of artigo 14 n.º 1 do CIVA. -/
def acquisitionNotTaxedByExemption (exemptLetter : Option String) : Bool :=
  match exemptLetter with
  | some l => art5n4Letters.contains l
  | none => false

/-- Appending a new means of transport or an excise good does not change the global value. -/
theorem globalValue_ignores_excluded (l : List Acquisition) (a : Acquisition)
    (h : a.isNewTransport = true ∨ a.isExcise = true) :
    globalValue (a :: l) = globalValue l := by
  rcases h with h | h <;> simp [globalValue, h]

/-- The global value is additive over concatenation of lists of acquisitions. -/
theorem globalValue_append (l₁ l₂ : List Acquisition) :
    globalValue (l₁ ++ l₂) = globalValue l₁ + globalValue l₂ := by
  induction l₁ with
  | nil => simp [globalValue]
  | cons a t ih =>
    simp only [List.cons_append, globalValue, ih]
    exact Int.add_assoc _ _ _ |>.symm

/-- A new means of transport is always taxed, whatever the value (b). -/
theorem new_transport_never_derogated (i : Art5Input) (a : Acquisition) (h : a.isNewTransport = true) :
    derogationApplies i a = false := by
  simp [derogationApplies, h]

/-! ## Artigo 6 — impostos especiais de consumo e meios de transporte -/

/-- Products that may be excise goods. -/
inductive Product
  | alcohol | alcoholicBeverage | tobacco | petroleumOrEnergy
  /-- gas supplied through the natural-gas network or a network connected to it -/
  | networkGas
  | electricity
  | other
  deriving DecidableEq

/-- Source: DL 290/1992 [anexo] art. 6 n.º 1 a) (vigor 2013-01-01). Goods subject to excise duty: alcohol and alcoholic
beverages, tobacco, petroleum and energy products, except network gas and electricity. -/
def isExciseGood : Product → Bool
  | .alcohol | .alcoholicBeverage | .tobacco | .petroleumOrEnergy => true
  | .networkGas | .electricity | .other => false

/-- Kind of vehicle with the measure that defines it. -/
inductive Vehicle
  /-- length in millimetres -/
  | boat (lengthMm : Nat)
  /-- take-off weight in kg -/
  | aircraft (takeoffKg : Nat)
  /-- engine capacity in cc and power in tenths of kW -/
  | land (cc : Nat) (powerTenthKW : Nat)

/-- A candidate means of transport. -/
structure Transport where
  vehicle : Vehicle
  forPeopleOrGoods : Bool
  /-- subject to registration, licence or plate in national territory -/
  registrable : Bool
  /-- boats and aircraft of artigo 14 n.º 1 d), e) or g) do CIVA -/
  art14_d_e_g : Bool

/-- Source: DL 290/1992 [anexo] art. 6 n.º 1 b) (vigor 2013-01-01). Size, purpose and registration conditions of a means
of transport; boats and aircraft of artigo 14 n.º 1 d), e), g) do CIVA are excluded. -/
def isTransportMeans (t : Transport) : Bool :=
  t.forPeopleOrGoods && t.registrable &&
  (match t.vehicle with
   | .boat l => decide (l > 7500) && !t.art14_d_e_g
   | .aircraft w => decide (w > 1550) && !t.art14_d_e_g
   | .land cc p => decide (cc > 48) || decide (p > 72))

/-- Source: DL 290/1992 [anexo] art. 6 n.º 3 (vigor 2013-01-01). Date of first use: the registration title (or
equivalent) for goods subject to registration, licence or plate, otherwise (or if missing) the first owner's invoice. -/
def firstUseDate (t : Transport) (title : Option Date) (firstOwnerInvoice : Date) : Date :=
  if t.registrable then title.getD firstOwnerInvoice else firstOwnerInvoice

/-- Source: DL 290/1992 [anexo] art. 6 n.º 2 (vigor 2013-01-01). Not new: transmission more than 3 months (boat,
aircraft) or 6 months (land vehicle) after first use AND more than 6000 km (land), 100 hours (boat) or 40 hours
(aircraft) of use. `usage` is in km for land vehicles and in hours otherwise. -/
def notNew (t : Transport) (firstUse transmission : Date) (usage : Nat) : Bool :=
  match t.vehicle with
  | .land _ _ => decide (addMonths firstUse 6 < transmission) && decide (usage > 6000)
  | .boat _ => decide (addMonths firstUse 3 < transmission) && decide (usage > 100)
  | .aircraft _ => decide (addMonths firstUse 3 < transmission) && decide (usage > 40)

/-- Source: DL 290/1992 [anexo] art. 6 n.º 2 (vigor 2013-01-01). A means of transport that is not "not new" is new. -/
def isNewTransport (t : Transport) (firstUse transmission : Date) (usage : Nat) : Bool :=
  isTransportMeans t && !notNew t firstUse transmission usage

/-- The conditions of n.º 2 are cumulative: a car with 100 000 km sold five months after first use is still new. -/
theorem high_mileage_but_young_is_new :
    isNewTransport ⟨.land 1600 700, true, true, false⟩ ⟨2024, 1, 15⟩ ⟨2024, 6, 15⟩ 100000 = true := by
  decide

/-- And a car sold years later with 10 km is also still new. -/
theorem old_but_unused_is_new :
    isNewTransport ⟨.land 1600 700, true, true, false⟩ ⟨2020, 1, 15⟩ ⟨2024, 6, 15⟩ 10 = true := by
  decide

/-- Exactly three months and one day makes a boat eligible on the time limb; exactly three months does not. -/
theorem boat_three_month_boundary :
    notNew ⟨.boat 9000, true, true, false⟩ ⟨2024, 1, 15⟩ ⟨2024, 4, 15⟩ 200 = false ∧
    notNew ⟨.boat 9000, true, true, false⟩ ⟨2024, 1, 15⟩ ⟨2024, 4, 16⟩ 200 = true := by
  decide

/-! ## Artigo 7 — operações assimiladas a transmissão de bens -/

/-- A transfer of own goods to another Member State and the exceptions of n.º 2. -/
structure Transfer where
  /-- movable tangible goods shipped by or for the taxpayer to another Member State, for the needs of the business -/
  baseCondition : Bool
  /-- a) installation or assembly (art. 9 n.º 1), or goods whose supply is not taxable here (art. 10) -/
  installOrNotTaxable : Bool
  /-- b) supply on board a ship, aircraft or train in a transport between places in the EU -/
  onboardWithinEU : Bool
  /-- c) export or equivalent operations, or exempt supplies of artigo 14 -/
  exportOrExempt14 : Bool
  /-- d) gas through a network, electricity, heat or cold through heating/cooling networks -/
  networkSupply : Bool
  /-- e) expertise or work done in the arrival State, with the goods returned to the taxpayer in national territory -/
  expertiseAndReturned : Bool
  /-- f) temporary use in services to be done by the taxpayer in the arrival State -/
  tempUseInServices : Bool
  /-- g) temporary use in another Member State: duration in months, if that is the purpose -/
  tempUseMonths : Option Nat
  /-- g) the other State would grant temporary importation with total exemption of duties -/
  tempImportFullExemption : Bool

/-- Source: DL 290/1992 [anexo] art. 7 n.º 2 (vigor 2021-01-01). Whether one of the exceptions a) to g) applies; g)
requires a temporary use of at most 24 months in a State that would grant full temporary-importation exemption. -/
def hasException (t : Transfer) : Bool :=
  t.installOrNotTaxable || t.onboardWithinEU || t.exportOrExempt14 || t.networkSupply ||
  t.expertiseAndReturned || t.tempUseInServices ||
  (match t.tempUseMonths with
   | some m => decide (m ≤ 24) && t.tempImportFullExemption
   | none => false)

/-- Source: DL 290/1992 [anexo] art. 7 n.º 1 (vigor 2021-01-01). The transfer is a supply for consideration unless an
exception of n.º 2 applies. -/
def isDeemedSupply (t : Transfer) : Bool := t.baseCondition && !hasException t

/-- Source: DL 290/1992 [anexo] art. 7 n.º 3 (vigor 2021-01-01). Moment of the deemed supply: the shipment date if no
exception applies; if an exception applied, the date on which it ceased to be met (none if it never ceased). -/
def deemedSupplyMoment (t : Transfer) (shipped : Date) (exceptionCeasedOn : Option Date) : Option Date :=
  if !t.baseCondition then none
  else if hasException t then exceptionCeasedOn
  else some shipped

/-- Events of a consignment stock during the year after arrival (n.º 4). -/
inductive ConsEvent
  /-- sold to the buyer of artigo 7-A n.º 2 c) or n.º 3 a) -/
  | soldToNominatedBuyer
  /-- b) i) sold to anyone else -/
  | soldToOther
  /-- b) ii) sent outside the EU or to a different Member State, at the start of that shipment -/
  | shippedAway
  /-- b) iii) destruction, loss or theft, duly proved -/
  | lost
  /-- b) iv) another condition of artigo 7-A n.os 1 to 3 ceases -/
  | conditionCeased

/-- Whether an event is one of b) i) to iv). -/
def ConsEvent.deems : ConsEvent → Bool
  | .soldToNominatedBuyer => false
  | _ => true

/-- Earliest event; on a tie the one first in the list. -/
def earliest : List (Date × ConsEvent) → Option (Date × ConsEvent)
  | [] => none
  | e :: t =>
    match earliest t with
    | none => some e
    | some f => if f.1 < e.1 then some f else some e

/-- Source: DL 290/1992 [anexo] art. 7 n.º 4 (vigor 2021-01-01). Date on which consignment-stock goods are deemed
transferred: the end of the year after arrival if no sale to the nominated buyer occurred, or the date of the first
event of b) inside the year; none if the first event is the sale to the nominated buyer. -/
def consignmentDeemedTransfer (arrival : Date) (events : List (Date × ConsEvent)) : Option Date :=
  let deadline := addMonths arrival 12
  match earliest (events.filter fun e => decide (e.1 ≤ deadline)) with
  | none => some deadline
  | some (d, ev) => if ev.deems then some d else none

/-- With no event inside the year, the goods are deemed transferred at the end of the year. -/
theorem no_event_deemed_at_deadline (arrival : Date) :
    consignmentDeemedTransfer arrival [] = some (addMonths arrival 12) := by
  simp [consignmentDeemedTransfer, earliest]

/-- A sale to the nominated buyer inside the year prevents the deemed transfer. -/
theorem buyer_sale_ends_regime :
    consignmentDeemedTransfer ⟨2024, 3, 1⟩ [(⟨2024, 9, 1⟩, .soldToNominatedBuyer)] = none := by
  decide

/-- A sale to the nominated buyer after the year no longer helps: the transfer is deemed at the anniversary. -/
theorem late_buyer_sale_too_late :
    consignmentDeemedTransfer ⟨2024, 3, 1⟩ [(⟨2025, 3, 2⟩, .soldToNominatedBuyer)] = some ⟨2025, 3, 1⟩ := by
  decide

/-! ## Artigo 7-A — vendas à consignação -/

/-- Conditions of artigo 7-A n.º 2 to 3. -/
structure Consignment where
  /-- a) shipped for supply within one year to another taxable person committed to buy under an agreement -/
  agreementWithinYear : Bool
  /-- b) the shipper has no seat or establishment in the arrival State -/
  shipperNotEstablishedThere : Bool
  /-- c) the buyer is VAT-registered there and the shipper knows his identity and number at the start -/
  buyerRegisteredAndKnown : Bool
  /-- d) the shipper records the transfer (art. 31) and includes it in the art. 23 n.º 1 c) recapitulative declaration -/
  recordedAndDeclared : Bool
  /-- n.º 3 a) the buyer was replaced by another -/
  buyerReplaced : Bool
  /-- n.º 3 a) the replacement is entered in the art. 31 register -/
  replacementRegistered : Bool
  /-- n.º 3 b) ownership never passed -/
  noTransferOfOwnership : Bool
  /-- n.º 3 b) goods sent back to national territory within one year of arrival -/
  returnedWithinYear : Bool
  /-- n.º 3 b) the return is recorded under artigo 31 -/
  returnRecorded : Bool

/-- Source: DL 290/1992 [anexo] art. 7-A n.º 2 (vigor 1900-01-01). The four cumulative conditions a) to d); with a
replaced buyer (n.º 3 a)) the replacement must also be registered. -/
def consignmentConditions (c : Consignment) : Bool :=
  c.agreementWithinYear && c.shipperNotEstablishedThere && c.buyerRegisteredAndKnown && c.recordedAndDeclared &&
  (!c.buyerReplaced || c.replacementRegistered)

/-- Source: DL 290/1992 [anexo] art. 7-A n.º 3 (vigor 1900-01-01). The regime also applies when ownership never passes
but the goods return within the year and the return is recorded. -/
def returnedUnsold (c : Consignment) : Bool :=
  c.noTransferOfOwnership && c.returnedWithinYear && c.returnRecorded

/-- Source: DL 290/1992 [anexo] art. 7-A n.º 1 (vigor 1900-01-01). The goods are under the consignment regime, so that
artigo 7 n.º 1 does not apply to the shipment. -/
def underConsignmentRegime (c : Consignment) : Bool := consignmentConditions c || returnedUnsold c

/-- Source: DL 290/1992 [anexo] art. 7-A n.º 4 (vigor 1900-01-01). If the conditions hold and ownership passes to the
buyer within the year, at that moment there is a supply by the shipper and an intra-Community acquisition by the
buyer: `(supply, acquisition)`. -/
def transferOfOwnershipEffects (c : Consignment) (ownershipPassedWithinYear : Bool) : Bool × Bool :=
  let on := consignmentConditions c && ownershipPassedWithinYear
  (on, on)

/-- The shipment under the regime is not a deemed supply of artigo 7 n.º 1 (as long as the regime applies). -/
def shipmentIsDeemedSupplyUnder7A (t : Transfer) (c : Consignment) : Bool :=
  isDeemedSupply t && !underConsignmentRegime c

/-- Supply and acquisition always arise together (n.º 4 a) and b)). -/
theorem supply_and_acquisition_together (c : Consignment) (b : Bool) :
    (transferOfOwnershipEffects c b).1 = (transferOfOwnershipEffects c b).2 := rfl

/-- Missing any one of the four cumulative conditions (without replacement) takes the goods out of the regime unless
they return unsold. -/
theorem missing_condition_no_regime (c : Consignment) (h : c.buyerRegisteredAndKnown = false)
    (hr : returnedUnsold c = false) : underConsignmentRegime c = false := by
  simp [underConsignmentRegime, consignmentConditions, h, hr]

/-! ## Artigo 16 — isenções nas importações -/

/-- Conditions for a non-resident (n.º 3). -/
structure NonResidentImporter where
  noEstablishmentInPT : Bool
  notRegisteredInPT : Bool
  registeredInOtherMS : Bool
  usesThatNumber : Bool
  /-- imports through an authorised indirect representative who is a taxable person of artigo 2 n.º 1 a) do CIVA with seat,
  main establishment or domicile in national territory -/
  qualifiedIndirectRepresentative : Bool

/-- Inputs of artigo 16. -/
structure ImportCase where
  importerTaxableActing : Bool
  nonResident : Option NonResidentImporter
  destinationOtherMS : Bool
  /-- the onward supply by the importer is exempt under artigo 14 -/
  onwardSupplyExempt14 : Bool
  /-- n.º 2: the shipment to the buyer follows the import -/
  consecutiveShipment : Bool
  /-- a) indicates own (or fiscal representative's) Portuguese VAT number -/
  indicatesOwnNumber : Bool
  /-- b) indicates the buyer's number, or, for art. 14 n.º 1 c), his own number in the arrival State -/
  indicatesBuyerNumber : Bool
  /-- c) proves that the goods are to be shipped to another Member State -/
  provesDestination : Bool

/-- Source: DL 290/1992 [anexo] art. 16 n.º 3 (vigor 1900-01-01). A non-resident without establishment may also benefit
when registered in another State, using that number, through a qualified indirect representative. -/
def nonResidentMayBenefit (n : NonResidentImporter) : Bool :=
  n.noEstablishmentInPT && n.notRegisteredInPT && n.registeredInOtherMS && n.usesThatNumber &&
  n.qualifiedIndirectRepresentative

/-- Source: DL 290/1992 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Scope of the exemption: importer a taxable person
acting as such (or admitted by n.º 3), destination another Member State, onward supply exempt under artigo 14. -/
def inScope (i : ImportCase) : Bool :=
  (i.importerTaxableActing || (i.nonResident.map nonResidentMayBenefit).getD false) &&
  i.destinationOtherMS && i.onwardSupplyExempt14

/-- Source: DL 290/1992 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Consecutive shipment, and a), b), c) all done. -/
def conditionsMet (i : ImportCase) : Bool :=
  i.consecutiveShipment && i.indicatesOwnNumber && i.indicatesBuyerNumber && i.provesDestination

/-- Source: DL 290/1992 [anexo] art. 16 n.º 4 (vigor 1900-01-01). In the n.º 3 case the indirect representative is the
debtor of the tax that proves to be due. -/
def representativeIsDebtor (i : ImportCase) : Bool := i.nonResident.isSome && !i.importerTaxableActing

/-- Result of artigo 16. -/
inductive ImportOutcome
  | notCovered
  | exempt
  | exemptUnderGuarantee
  | taxDue
  deriving DecidableEq

/-- Source: DL 290/1992 [anexo] art. 16 n.º 5 and 6 (vigor 1900-01-01). Without the information or proof the
customs authority demands a guarantee held for at most 30 days; if the information or proof is still missing by the end of
that period, import tax is charged. `days` is the time since the guarantee was demanded. -/
def importOutcome (i : ImportCase) (days : Nat) : ImportOutcome :=
  if !inScope i then .notCovered
  else if !i.consecutiveShipment then .notCovered
  else if conditionsMet i then .exempt
  else if days ≤ 30 then .exemptUnderGuarantee
  else .taxDue

/-- Once the 30 days have passed, the exemption holds exactly when the conditions are met. -/
theorem after_30_days (i : ImportCase) (hs : inScope i = true) (hc : i.consecutiveShipment = true) (d : Nat)
    (hd : 30 < d) : importOutcome i d = (if conditionsMet i then .exempt else .taxDue) := by
  have : ¬ d ≤ 30 := by omega
  simp [importOutcome, hs, hc, this]

/-! ## Artigo 25 — declarações no regime de derrogação -/

/-- The three occasions of n.º 1. -/
inductive Art25Trigger
  /-- a) the month in which the global value was exceeded -/
  | exceededGlobalValue (inMonth : Date)
  /-- b) an acquisition exceeding the amount, on its date -/
  | exceedingAcquisition (on : Date)
  /-- c) the first acquisitions after exercising the option of artigo 5 n.º 3 -/
  | optionExercised (firstAcquisition : Date)

/-- Source: DL 290/1992 [anexo] art. 25 n.º 1 (vigor 2008-06-25). Filing on time: a) by the end of the month after the
excess; b) and c) strictly before the acquisition. -/
def art25FiledInTime (tr : Art25Trigger) (filed : Date) : Bool :=
  match tr with
  | .exceededGlobalValue d => decide (filed ≤ endOfNextMonth d)
  | .exceedingAcquisition d => decide (filed < d)
  | .optionExercised d => decide (filed < d)

/-- Source: DL 290/1992 [anexo] art. 25 n.º 2 (vigor 2008-06-25). The declarations take effect on the filing date. -/
def art25Effect (filed : Date) : Date := filed

/-- Source: DL 290/1992 [anexo] art. 25 n.º 3 (vigor 2008-06-25). Taxpayers in artigo 5 n.º 1 who only acquire goods of
artigo 1 c) are dispensed from the declarations of n.º 1. -/
def art25Dispensed (inArt5n1Regime onlyArt1cGoods : Bool) : Bool := inArt5n1Regime && onlyArt1cGoods

/-- Source: DL 290/1992 [anexo] art. 25 n.º 4 (vigor 2008-06-25). A taxpayer whose acquisitions in a calendar year do not
exceed 10 000 euro may return to the derogation by filing the artigo 32 declaration. -/
def art25MayReturnByLowYear (acquisitionsInYear : Cents) : Bool := decide (acquisitionsInYear ≤ derogationThreshold)

/-- Source: DL 290/1992 [anexo] art. 25 n.º 5 (vigor 2008-06-25). After the two years of the option, a taxpayer who
meets the conditions of artigo 5 n.º 1 may return by filing the artigo 32 declaration. -/
def art25MayReturnAfterOption (optionDate now : Date) (conditionsOfArt5Hold : Bool) : Bool :=
  mayLeaveOption optionDate now && conditionsOfArt5Hold

/-- Source: DL 290/1992 [anexo] art. 25 n.º 6 (vigor 2008-06-25). The declaration of n.os 4 and 5 is filed in January of
a year after the one in which the period was completed. -/
def art25JanuaryWindow (completionYear : Nat) (filed : Date) : Bool := filed.m == 1 && decide (completionYear < filed.y)

/-- Source: DL 290/1992 [anexo] art. 25 n.º 6 (vigor 2008-06-25). That declaration takes effect on 1 January of the year of
filing. -/
def art25JanuaryEffect (filed : Date) : Date := ⟨filed.y, 1, 1⟩

/-- The return to the derogation after the two-year option can never take effect before the two years are over, and in
fact only from 1 January of a later year. -/
theorem return_to_derogation_after_lock (completion filed : Date)
    (hm : completion.m ≤ 12) (hd : completion.d ≤ 99)
    (h : art25JanuaryWindow completion.y filed = true) : completion < art25JanuaryEffect filed := by
  simp only [art25JanuaryWindow, Bool.and_eq_true, decide_eq_true_eq] at h
  show completion.key < (art25JanuaryEffect filed).key
  simp only [Date.key, art25JanuaryEffect]
  omega

/-! ## Artigo 26 — declarações das vendas à distância -/

/-- Source: DL 290/1992 [anexo] art. 26 n.º 2 (vigor 2021-01-01). Deadline: the end of the month after the one in which the
amount of artigo 6.º-A n.º 2 c) CIVA was exceeded. -/
def art26ExcessDeadline (exceededOn : Date) : Date := endOfNextMonth exceededOn

/-- Source: DL 290/1992 [anexo] art. 26 n.º 2 (vigor 2021-01-01). The declaration takes effect from the date, inclusive,
of the operation that exceeded the amount (so it is retroactive). -/
def art26ExcessEffect (exceededOn : Date) : Date := exceededOn

/-- Source: DL 290/1992 [anexo] art. 26 n.º 1 (vigor 2021-01-01). Whoever makes the supplies of artigo 11 must file the
artigo 31 CIVA declaration; the supply is read as present when the amount is exceeded. -/
def art26MustFile (suppliesOfArt11 : Bool) : Bool := suppliesOfArt11

/-- Source: DL 290/1992 [anexo] art. 26 n.º 3 and 4 (vigor 2021-01-01). Whoever opted under artigo 6.º-A n.º 5 CIVA files the
artigo 31 declaration strictly before the supplies; it takes effect on the filing date. -/
def art26OptionFiledInTime (filed firstSupply : Date) : Bool := decide (filed < firstSupply)

/-- Source: DL 290/1992 [anexo] art. 26 n.º 5 (vigor 2021-01-01). Taxpayers whose operations in a calendar year do not
exceed the amount of artigo 6.º-A n.º 2 c) CIVA (`threshold`, a parameter) may file the artigo 33 declaration. -/
def art26MayFileArt33 (operationsInYear threshold : Cents) : Bool := decide (operationsInYear ≤ threshold)

/-- Source: DL 290/1992 [anexo] art. 26 n.º 6 (vigor 2021-01-01). Those who opted may file the artigo 33 declaration if,
after two years, they are not covered by artigo 11 a). -/
def art26MayFileArt33AfterOption (optionDate now : Date) (coveredByArt11a : Bool) : Bool :=
  mayLeaveOption optionDate now && !coveredByArt11a

/-- Source: DL 290/1992 [anexo] art. 26 n.º 7 (vigor 2021-01-01). Filing in January of a year after completion of the
period, effective on 1 January of the year of filing. Returns the effective date if the filing is in time. -/
def art26JanuaryFiling (completionYear : Nat) (filed : Date) : Option Date :=
  if filed.m == 1 && decide (completionYear < filed.y) then some ⟨filed.y, 1, 1⟩ else none

/-- Source: DL 290/1992 [anexo] art. 26 n.º 8 (vigor 2021-01-01). Both the option under artigo 6.º-A n.º 4 CIVA and its
renunciation require the artigo 32 declaration. -/
def art26NeedsArt32Declaration (optingOrRenouncing : Bool) : Bool := optingOrRenouncing

/-- The retroactive effect of n.º 2 precedes the filing deadline, whereas the option of n.º 4 is never retroactive. -/
theorem excess_effect_not_after_deadline (d : Date) (hm : d.m ≤ 12) (hd : d.d ≤ 99) :
    art26ExcessEffect d < art26ExcessDeadline d := by
  show d.key < (art26ExcessDeadline d).key
  have h28 : ∀ y m, 28 ≤ Date.daysInMonth y m := by
    intro y m
    unfold Date.daysInMonth
    split <;> (try split) <;> omega
  show d.key < (art26ExcessDeadline d).key
  by_cases h : d.m = 12
  · have := h28 (d.y + 1) 1
    simp [Date.key, art26ExcessDeadline, endOfNextMonth, nextMonthOf, h] at this ⊢
    omega
  · have := h28 d.y (d.m + 1)
    simp [Date.key, art26ExcessDeadline, endOfNextMonth, nextMonthOf, h] at this ⊢
    omega

/-! ## Artigo 27 — obrigação de facturação -/

/-- Source: DL 290/1992 [anexo] art. 27 n.º 1 (vigor 2013-01-01). The tax on an intra-Community acquisition is assessed
by the acquirer on the seller's invoice or on an internal document: true when it is one of the two. -/
def acquisitionTaxAssessedOn (onSellerInvoice onInternalDocument : Bool) : Bool := onSellerInvoice || onInternalDocument

/-- Source: DL 290/1992 [anexo] art. 27 n.º 2 (vigor 2013-01-01). Invoice for an exempt supply of artigo 14: at the latest on
the 15th of the month after the one in which the goods were put at the buyer's disposal. -/
def invoiceDeadline (placedAtDisposal : Date) : Date := dayOfNextMonth placedAtDisposal 15

/-- Source: DL 290/1992 [anexo] art. 27 n.º 3 (vigor 2013-01-01). The invoice is for the whole value of the supply, even if
payments were made earlier (`payments` is deliberately not used). -/
def invoicedAmount (totalValue : Cents) (_payments : List Cents) : Cents := totalValue

/-- Source: DL 290/1992 [anexo] art. 27 n.º 4 (vigor 2013-01-01). The obligation of artigo 29 n.º 1 b) CIVA to invoice
advance payments does not apply to advances for supplies exempt under artigo 14; otherwise `ordinaryRule` decides. -/
def advancePaymentInvoiceRequired (exemptUnderArt14 ordinaryRule : Bool) : Bool :=
  if exemptUnderArt14 then false else ordinaryRule

/-- Content of the invoice items required by n.º 5. -/
structure InvoiceIds where
  supplierNif : String
  buyerVat : String
  destination : String

/-- Whether a string starts with two upper-case letters (ISO 3166 alpha 2 prefix). -/
def hasIsoPrefix (s : String) : Bool :=
  match s.toList with
  | a :: b :: _ => a.isUpper && b.isUpper
  | _ => false

/-- Source: DL 290/1992 [anexo] art. 27 n.º 5 (vigor 2013-01-01). The invoice carries the supplier's NIF preceded by "PT",
the buyer's VAT number with the ISO 3166 alpha-2 prefix of the issuing State, and the place of destination. -/
def invoiceHasRequiredIds (v : InvoiceIds) : Bool :=
  v.supplierNif.startsWith "PT" && hasIsoPrefix v.buyerVat && !v.destination.isEmpty

/-- Source: DL 290/1992 [anexo] art. 27 n.º 2 (vigor 2013-01-01). Invoicing is on time iff issued by the deadline. -/
def invoiceOnTime (placedAtDisposal issued : Date) : Bool := decide (issued ≤ invoiceDeadline placedAtDisposal)

/-- Advance payments never make an exempt supply's invoice due earlier (n.º 3 and 4 together). -/
theorem exempt_advance_never_required (r : Bool) : advancePaymentInvoiceRequired true r = false := rfl

/-- Goods placed at disposal in December are invoiced by 15 January. -/
theorem december_invoice_deadline : invoiceDeadline ⟨2024, 12, 31⟩ = ⟨2025, 1, 15⟩ := by decide

/-! ## Artigo 30 — declaração recapitulativa -/

/-- The 50 000 euro threshold of n.º 2. -/
def recapThreshold : Cents := 5000000

/-- Periodicity of the VAT return of artigo 41 n.º 1 CIVA. -/
inductive Periodicity
  | monthly   -- alínea a)
  | quarterly -- alínea b)
  deriving DecidableEq

/-- Source: DL 290/1992 [anexo] art. 30 n.º 2 (vigor 1900-01-01). A quarterly filer must file monthly when the total of the
operations in the current quarter or in any of the four preceding quarters exceeds 50 000 euro. -/
def mustFileMonthly (currentQuarter : Cents) (previousFour : List Cents) : Bool :=
  decide (currentQuarter > recapThreshold) || previousFour.any (fun x => decide (x > recapThreshold))

/-- Source: DL 290/1992 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Deadline for operations of month `m` of year `y`: the 20th
of the following month (monthly filers, or forced by n.º 2); the 20th of the month after the end of the civil quarter
(quarterly filers). Sent electronically. -/
def recapDeadline (p : Periodicity) (forcedMonthly : Bool) (y m : Nat) : Date :=
  if p == Periodicity.monthly || forcedMonthly then dayOfNextMonth ⟨y, m, 1⟩ 20
  else dayOfNextMonth ⟨y, 3 * ((m - 1) / 3 + 1), 1⟩ 20

/-- Source: DL 290/1992 [anexo] art. 30 n.º 3 (vigor 1900-01-01). Supplies exempt under artigo 14 n.º 1 d) to m) or v) CIVA
are left out of the declaration when the buyer is registered in another Member State and used that number. -/
def omittedFromRecap (letter : String) (buyerRegisteredElsewhereAndUsedNumber : Bool) : Bool :=
  ["d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "v"].contains letter && buyerRegisteredElsewhereAndUsedNumber

/-- Source: DL 290/1992 [anexo] art. 30 n.º 4 (vigor 1900-01-01). The declaration is due only for periods with operations of
artigo 23 n.º 1 c) or changes in the information on transfers under artigo 7-A n.os 1 to 3. -/
def recapRequired (hasOperations hasChangesInTransfers : Bool) : Bool := hasOperations || hasChangesInTransfers

/-- For the last month of a quarter the quarterly and monthly deadlines coincide; otherwise the quarterly one is later. -/
theorem quarterly_not_earlier (y m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    recapDeadline .monthly false y m ≤ recapDeadline .quarterly false y m := by
  show (recapDeadline .monthly false y m).key ≤ (recapDeadline .quarterly false y m).key
  simp only [recapDeadline, Date.key, dayOfNextMonth, nextMonthOf]
  simp
  split <;> split <;> omega

/-- A quarter's last month gives the same deadline in both modes. -/
theorem last_month_of_quarter_same (y : Nat) (q : Nat) (hq : 1 ≤ q ∧ q ≤ 4) :
    recapDeadline .monthly false y (3 * q) = recapDeadline .quarterly false y (3 * q) := by
  obtain ⟨h1, h2⟩ := hq
  have : (3 * q - 1) / 3 + 1 = q := by omega
  simp [recapDeadline, this]

end Law.Acts.DL_290_1992.P001
