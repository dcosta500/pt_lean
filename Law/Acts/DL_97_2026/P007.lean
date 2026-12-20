import Law.Common

/-!
# DL 97/2026 (housing tax measures: verba 2.42.1 IVA, CIA, IVA restitution, RSAA), batch 007

## Articles formalized
* [decreto] 2: scope; moderate rent (≤ 2,5 × RMMG 2026, a parameter) and moderate price (≤ upper limit of the 2.º
  escalão of CIMT art. 17 n.º 1 b) as worded by Lei 73-A/2025: 660 982 €, read from Lei 73-A/2025 art. 83); update
  by portaria (n.º 3) as an optional replacement limit; option for a more favourable regime (n.º 4).
* [decreto] 10: verba 2.42.1 conditions for sale (24 months, CIMT 17 n.º 1 a)/b) rates, express mention) and for
  rental (art. 9 CIVA exemption, IS art. 60 communication, first lease within 24 months, 36 of the first 60 months
  leased, no sublease above the moderate rent); co-ownership (n.º 2); horizontal-property apportionment (n.º 3-4);
  10 % IMT surcharge and its exception (n.º 5-6); sunset 31-12-2032 (n.º 7).
* [decreto] 12, 13 n.º 1, 16: fixed deadlines (reports 31-12-2028 / 31-12-2030; platforms 1-9-2026; portarias 30 days
  from publication on 2026-05-20).
* [decreto] 15: 2026 limit of 900 € versus the 1 000 € of CIRS art. 78.º-E n.º 10 from 2027 (read from the DB), kept
  "sem prejuízo" of n.º 4 (1 100 € for the lowest incomes); PAA contracts keep their effects (n.º 2); municipal
  programmes recognised under DL 68/2019 art. 23 are dispensed of RSAA art. 8 n.º 3 (n.º 3).
* [decreto] 18: effects dates (n.º 1-3), next-quarter start (n.º 4), scope window of verba 2.42.1 / anexo II
  (n.º 5-6), joint option from 1-1-2026 (n.º 7), request window for the first three quarters of 2026 (n.º 8).
* [anexo] (CIA) 1, 2, 3, 4, 7, 8: term ≤ 25 years or the PPP term; eligibility (700/1000 of area, moderate rents,
  investor requisites); benefits (IMI exemption up to 8 years then 50 %, TGIS 29.2 reduction, 50 % restitution and
  its window and 90-day analysis); leasing deadlines (5 years / 1 year, extension only for a)) and 8 months per
  complete year; repayment percentages on resolution and the 30-day payment; transfer conditions and 20-day notice.
* [anexo2] 2, 4, 5, 7: eligibility (individuals, exigibility ≤ 31-12-2032, value = max(VPT, land + costs excl. IVA)
  ≤ moderate price, 6-month afetação kept 12 months); 12-month request window; 150-day refund; 4-year correction.
* [anexo3] 4, 5, 6, 8: rent ≤ typology limit net of art. 1078 CC charges; minimum terms (3 years / 3 months);
  IRS/IRC exemption, mandatory englobamento for the rate, 15 January / end of February deadlines; municipal
  programmes and the 30-day IHRU deadline.

## Modelling choices and readings
* Money in cents; the RMMG 2026, the anexo3 typology limit, the NRAU update factor, the date of entry into force of
  the decree-law and municipal deliberations are parameters. "Motivo atendível"-type facts are `Bool` inputs.
* "No prazo de k meses a contar de d" is modelled as `d ≤ e ≤ addMonths d k` (same day k months later, clamped to
  month end).
* Art. 10 n.º 3: the proportional share is computed with integer division (the text does not round).
* Art. 18 n.º 4/5/7: reading S (n.º 5 only delimits which empreitadas are covered; the start is the next quarter, or
  1-1-2026 under the n.º 7 joint option) versus reading R (n.º 5 itself makes the verba apply from 1-1-2026, which
  would leave the n.º 7 joint option without content for the verba). `art18_verba_readings_differ`. Anexo II is not in
  n.º 7, yet n.º 8 deals with requests for the first three quarters of 2026, which supports reading R for anexo II.
* Art. 18 n.º 8: "relativos aos três primeiros trimestres de 2026" read as IVA exigible up to 30-9-2026.
* [anexo] 3 n.º 1 c)-d) with Lei 73/2013 art. 16 n.º 3 (5 years, renewable once): read per benefit (d) alone capped at
  10 years) or for c)+d) together; `cia_imi_readings_differ`.

## Notes (not findings)
* [anexo] 2 n.º 3 a) says "para os efeitos previstos na alínea a) do número anterior" (n.º 2 a), technical capacity);
  the identification of the properties obviously serves n.º 1 a) (700/1000 area). Nothing changes.
* [anexo] 3 n.º 2 calls the d) reduction an "isenção"; harmless.
* [anexo] 4 n.º 2 allows extension only of the a) deadline (construction); for acquired buildings (b), 1 year) a
  justified impediment gives no extension (`cia_no_extension_for_acquired`).
* [anexo] 3 n.º 1 c): 8 years of IMI exemption exceed a single 5-year municipal grant under Lei 73/2013 art. 16 n.º 3;
  reaching 8 years needs the one renewal (`cia_imi_exemption_needs_renewal`).
* Art. 15 n.º 1: taxpayers whose art. 78.º-E n.º 4 limit is 1 100 € are unaffected by the 2026/2027 transition
  (`art15_low_income_unaffected`).
* [anexo2] 4 / art. 18 n.º 8: the transitional window can end later than the general one (`art18_n8_window_later`).

## Findings
* [anexo] 7 n.º 1 (depends on the reading): a) "durante os primeiros 10 anos de vigência" (100 %)
  and c) "nos últimos cinco anos de vigência" (30 %). If each alínea stands alone, they overlap
  whenever the CIA lasts less than 15 years (art. 1 n.º 1 allows any term "até 25 anos", and n.º 6
  the PPP term), b) is then empty, and the text does not say which percentage prevails:
  `cia_repayment_overlap` (12-year CIA, breach in month 100 matches both 100 % and 30 %),
  `cia_repayment_unique_from_15_years` (no overlap from 180 months). If the alíneas are successive
  bands, c) starts only after the 10 years of a) and there is no overlap.

## Left out
* [decreto] 2 n.º 1 c) cross-reference to the RGA (DL 27/2023) is taken as a `Bool` input. Organisational parts:
  art. 12 n.º 1, art. 13 n.º 2, [anexo] 1 n.º 2-5, 8 n.º 3, anexo3 8 n.º 2, 4. Document lists ([anexo2] 4 n.º 2).
-/

namespace Law.Acts.DL_97_2026.P007
open Law

/-! ## Date helpers -/

/-- Same day `k` months later, clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `e` falls within `k` months counted from `d`. -/
def withinMonths (d e : Date) (k : Nat) : Bool := decide (d ≤ e) && decide (e ≤ addMonths d k)

/-- `e` falls within `k` days counted from `d`. -/
def withinDays (d e : Date) (k : Nat) : Bool := decide (d ≤ e) && decide (e ≤ Date.addDays d k)

/-! ## Art. 2 — scope and moderate values -/

/-- Source: Lei 73-A/2025 [decreto] art. 83 (vigor 2025-12-30). Upper limit of the 2.º escalão of CIMT art. 17 n.º 1
b) as worded by the OE 2026: "De mais de 330 539 e até 660 982" €. -/
def cimt17bSecondBracketTop : Cents := 66098200

/-- Source: DL 97/2026 [decreto] art. 2 n.º 2 a), n.º 3 (vigor 1900-01-01). Moderate monthly rent: at most 2,5 × the
2026 RMMG (parameter), or the limit updated by portaria when there is one. -/
def isModerateRent (rent rmmg2026 : Cents) (updated : Option Cents := none) : Bool :=
  match updated with
  | some l => decide (rent ≤ l)
  | none => decide (rent * 2 ≤ rmmg2026 * 5)

/-- Source: DL 97/2026 [decreto] art. 2 n.º 2 b), n.º 3 (vigor 1900-01-01). Moderate acquisition price: at most the
upper limit of the 2.º escalão of CIMT art. 17 n.º 1 b) (OE 2026 wording), or the updated limit. -/
def isModeratePrice (price : Cents) (updated : Option Cents := none) : Bool :=
  decide (price ≤ updated.getD cimt17bSecondBracketTop)

/-- The three kinds of measure of art. 2 n.º 1. -/
inductive Measure | constructionOrAcquisition | rental | oiaParticipation
  deriving DecidableEq, Repr

/-- The value that must be moderate: acquisition price or monthly rent. -/
inductive Valuation | acquisition (price : Cents) | monthlyRent (rent : Cents)
  deriving DecidableEq, Repr

/-- Source: DL 97/2026 [decreto] art. 2 n.º 1-2 (vigor 1900-01-01). A case is within scope iff its measure concerns
housing (a)-b)) or a qualifying OIA (c)) and the relevant value is moderate. -/
def art2InScope (m : Measure) (residential qualifyingOia : Bool) (v : Valuation) (rmmg2026 : Cents) : Bool :=
  (match m with
   | .constructionOrAcquisition | .rental => residential
   | .oiaParticipation => qualifyingOia) &&
  (match v with
   | .acquisition p => isModeratePrice p
   | .monthlyRent r => isModerateRent r rmmg2026)

/-- Source: DL 97/2026 [decreto] art. 2 n.º 4 (vigor 1900-01-01). The measures apply unless the taxpayer opts for a
more favourable regime. -/
def art2MeasuresApplied (inScope optsMoreFavourable : Bool) : Bool := inScope && !optsMoreFavourable

/-- The price cliff: one cent above 660 982 € leaves the scope, regardless of the RMMG. -/
theorem art2_price_cliff (rmmg : Cents) :
    art2InScope .constructionOrAcquisition true false (.acquisition 66098200) rmmg = true ∧
    art2InScope .constructionOrAcquisition true false (.acquisition 66098201) rmmg = false := by
  simp [art2InScope, isModeratePrice, cimt17bSecondBracketTop]

/-! ## Art. 10 — verba 2.42.1 -/

/-- Source: DL 97/2026 [decreto] art. 10 n.º 1 a) (vigor 1900-01-01). Sale route: sold for the buyer's HPP with CIMT
art. 17 n.º 1 a)/b) rates, within 24 months of the utilisation document, with express mention in the title. -/
def art10SaleOk (forBuyerHpp imtRateAorB : Bool) (utilisationDoc sale : Date) (expressMention : Bool) : Bool :=
  forBuyerHpp && imtRateAorB && withinMonths utilisationDoc sale 24 && expressMention

/-- Inputs of the rental route. -/
structure RentalRoute where
  exemptArt9Civa : Bool
  communicatedIsArt60 : Bool
  utilisationDoc : Date
  firstLeaseStart : Date
  monthsLeasedInFirst5Years : Nat
  /-- highest sublease rent the contracts allow (`none`: no sublease agreed) -/
  maxSubleaseAgreed : Option Cents
  deriving Repr

/-- Source: DL 97/2026 [decreto] art. 10 n.º 1 b) (vigor 1900-01-01). Rental route: CIVA art. 9 exemption, IS art. 60
communication, first lease within 24 months, ≥ 36 months leased in the first five years, no sublease above the
art. 2 n.º 2 a) moderate rent. -/
def art10RentalOk (r : RentalRoute) (rmmg2026 : Cents) : Bool :=
  r.exemptArt9Civa && r.communicatedIsArt60 && withinMonths r.utilisationDoc r.firstLeaseStart 24 &&
  decide (36 ≤ r.monthsLeasedInFirst5Years) &&
  (match r.maxSubleaseAgreed with
   | none => true
   | some a => isModerateRent a rmmg2026)

/-- Source: DL 97/2026 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Co-ownership or communion: every co-owner must
affect the property to permanent housing. -/
def art10CoOwnershipOk (coOwnersHpp : List Bool) : Bool := coOwnersHpp.all id

/-- Source: DL 97/2026 [decreto] art. 10 n.º 3-4 (vigor 1900-01-01). Horizontal property (or independent units): the
reduced rate covers only the share of the contract proportional to the qualifying units' area (integer division). -/
def art10EligibleShare (contractValue : Cents) (qualifyingArea totalArea : Nat) : Int :=
  if totalArea = 0 then 0 else contractValue * qualifyingArea / totalArea

/-- Source: DL 97/2026 [decreto] art. 10 n.º 5-6 (vigor 1900-01-01). IMT surcharge of 10 % of the art. 12 CIMT taxable
value (10⁻⁵ cent) if the property is not affected to the buyer's HPP within six months of acquisition, or not kept
exclusively as HPP for the 12 months after, unless exceptional circumstances (CIRS art. 10 n.º 26). -/
def art10ImtSurcharge (acquisition : Date) (hppFrom : Option Date) (exclusive12Months exceptional : Bool)
    (taxableValue : Cents) : Int :=
  let breach := match hppFrom with
    | none => true
    | some d => !(withinMonths acquisition d 6) || !exclusive12Months
  if breach && !exceptional then scaled taxableValue 10000 else 0

/-- Source: DL 97/2026 [decreto] art. 10 n.º 7 (vigor 1900-01-01). Verba 2.42.1 ceases on 31 December 2032. -/
def verba2421Sunset : Date := ⟨2032, 12, 31⟩

/-- Exceptional circumstances fully neutralise the surcharge. -/
theorem art10_exceptional_no_surcharge (a : Date) (h : Option Date) (x : Bool) (v : Cents) :
    art10ImtSurcharge a h x true v = 0 := by
  simp [art10ImtSurcharge]

/-! ## Arts. 12, 13, 16 — fixed deadlines -/

/-- Source: DL 97/2026 [decreto] art. 12 n.º 2 (vigor 1900-01-01). IHRU reports: interim by 31-12-2028, final by
31-12-2030; `final` selects which. -/
def art12ReportOnTime (final : Bool) (submitted : Date) : Bool :=
  decide (submitted ≤ (if final then (⟨2030, 12, 31⟩ : Date) else ⟨2028, 12, 31⟩))

/-- Source: DL 97/2026 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Platform adaptations available by 1 September 2026. -/
def art13PlatformsOnTime (available : Date) : Bool := decide (available ≤ (⟨2026, 9, 1⟩ : Date))

/-- Publication date of DL 97/2026 (DR Série I de 2026-05-20, act header). -/
def publication : Date := ⟨2026, 5, 20⟩

/-- Source: DL 97/2026 [decreto] art. 16 (vigor 1900-01-01). Portarias due within 30 days of publication. -/
def art16PortariasDeadline : Date := Date.addDays publication 30

/-- The portarias are due on 19 June 2026, before the CIA and RSAA take effect (1 September 2026). -/
theorem art16_before_effects : art16PortariasDeadline = ⟨2026, 6, 19⟩ ∧ art16PortariasDeadline < ⟨2026, 9, 1⟩ := by
  decide +kernel

/-! ## Art. 15 — transitional rules -/

/-- Source: Lei 82-E/2014 [anexo] art. 78-E n.º 10 (vigor 2026-05-25). Rent-deduction limit raised to 1 000 €. -/
def cirs78En10Limit : Cents := 100000

/-- Source: Lei 82-E/2014 [anexo] art. 78-E n.º 4 a) (vigor 2026-05-25). Limit for the lowest incomes: 1 100 €. -/
def cirs78En4aLimit : Cents := 110000

/-- Source: DL 97/2026 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The n.º 10 limit is 900 € in 2026 and 1 000 € from
2027; `n4Limit` is the limit resulting from n.º 4 (or 800 € when it does not apply), which prevails when higher.
`none` before 2026 (art. 18 n.º 2: effects from 1-1-2026). -/
def art15RentDeductionLimit (year : Nat) (n4Limit : Cents) : Option Cents :=
  if year < 2026 then none
  else some (max (if year = 2026 then 90000 else cirs78En10Limit) n4Limit)

theorem art15_transition_gap (n4 : Cents) (h : n4 ≤ 90000) :
    art15RentDeductionLimit 2026 n4 = some 90000 ∧ art15RentDeductionLimit 2027 n4 = some 100000 := by
  unfold Cents at *
  refine ⟨?_, ?_⟩ <;> simp [art15RentDeductionLimit, cirs78En10Limit] <;> exact Int.max_eq_left (by omega)

/-- Lowest-income taxpayers (1 100 €) gain nothing from n.º 10 in either year. -/
theorem art15_low_income_unaffected (y : Nat) (hy : 2026 ≤ y) :
    art15RentDeductionLimit y cirs78En4aLimit = some 110000 := by
  simp only [art15RentDeductionLimit, cirs78En4aLimit, cirs78En10Limit]
  have : ¬ y < 2026 := by omega
  simp only [this, if_false]
  split <;> rfl

/-- Source: DL 97/2026 [decreto] art. 15 n.º 2 (vigor 1900-01-01). PAA contracts in force when the RSAA enters into
force keep the DL 68/2019 tax effects (subject to RSAA art. 6 n.º 1, 2, 4, 5 and art. 7). -/
def art15PaaKeepsEffects (paaContract inForceAtRsaaStart : Bool) : Bool := paaContract && inForceAtRsaaStart

/-- Source: DL 97/2026 [decreto] art. 15 n.º 3 (vigor 1900-01-01). DL 68/2019 art. 23 municipal programmes count as
RSAA art. 8 programmes; the art. 8 n.º 3 verification is dispensed when compatibility was already recognised. -/
def art15NeedsArt8n3Check (dl68Programme compatibilityRecognised : Bool) : Bool :=
  !(dl68Programme && compatibilityRecognised)

/-! ## Art. 18 — production of effects -/

/-- First day of the quarter following the one containing `t`. -/
def nextQuarterStart (t : Date) : Date :=
  let q := (t.m - 1) / 3
  if q ≥ 3 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, 3 * (q + 1) + 1, 1⟩

/-- Source: DL 97/2026 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Revocation of DL 68/2019 and 69/2019, the CIA regime
and the RSAA take effect on 1 September 2026. -/
def art18CiaRsaaEffective (d : Date) : Bool := decide ((⟨2026, 9, 1⟩ : Date) ≤ d)

/-- Source: DL 97/2026 [decreto] art. 18 n.º 2-3 (vigor 1900-01-01). CIRS/EBF changes effective from 1-1-2026; CIRS
art. 10 n.º 7-9 apply to transmissions between 1-1-2026 and 31-12-2029. -/
def art18CirsArt10n7to9Applies (transmission : Date) : Bool :=
  decide ((⟨2026, 1, 1⟩ : Date) ≤ transmission) && decide (transmission ≤ (⟨2029, 12, 31⟩ : Date))

/-- How the urban operation is controlled (art. 18 n.º 6). -/
inductive WorksControl | licensing | priorCommunication | exemptWithPriorOpinion | exemptOther
  deriving DecidableEq, Repr

/-- Source: DL 97/2026 [decreto] art. 18 n.º 6 (vigor 1900-01-01). The act that counts as procedural initiative. -/
def art18InitiativeAct : WorksControl → String
  | .licensing => "pedido de licenciamento"
  | .priorCommunication => "comunicação prévia"
  | .exemptWithPriorOpinion => "parecer prévio (RJUE art. 7.º n.º 2)"
  | .exemptOther => "informação sobre o início dos trabalhos"

/-- Source: DL 97/2026 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Scope window: procedural initiative between
25-9-2025 and 31-12-2029, IVA exigible from 1-1-2026 (and, by art. 10 n.º 7, not after 31-12-2032). -/
def art18Window (initiative exigibility : Date) : Bool :=
  decide ((⟨2025, 9, 25⟩ : Date) ≤ initiative) && decide (initiative ≤ (⟨2029, 12, 31⟩ : Date)) &&
  decide ((⟨2026, 1, 1⟩ : Date) ≤ exigibility) && decide (exigibility ≤ verba2421Sunset)

/-- Source: DL 97/2026 [decreto] art. 18 n.º 4, 5, 7 (vigor 1900-01-01). Reading S: verba 2.42.1 applies from the
quarter after entry into force, or from 1-1-2026 under the joint option of supplier and acquirer. -/
def verba2421AppliesS (entryIntoForce initiative exigibility : Date) (jointOption : Bool) : Bool :=
  art18Window initiative exigibility &&
  (decide (nextQuarterStart entryIntoForce ≤ exigibility) || jointOption)

/-- Source: DL 97/2026 [decreto] art. 18 n.º 5 (vigor 1900-01-01). Reading R: the n.º 5 window alone decides. -/
def verba2421AppliesR (initiative exigibility : Date) : Bool := art18Window initiative exigibility

theorem art18_verba_readings_differ :
    verba2421AppliesS ⟨2026, 5, 25⟩ ⟨2025, 10, 1⟩ ⟨2026, 2, 1⟩ false = false ∧
    verba2421AppliesR ⟨2025, 10, 1⟩ ⟨2026, 2, 1⟩ = true := by decide

/-- Source: DL 97/2026 [decreto] art. 18 n.º 8 (vigor 1900-01-01), [anexo2] art. 4 n.º 1 (vigor 1900-01-01). Request
window for the anexo II restitution: 12 months after the utilisation document; for IVA of the first three quarters
of 2026, from 1-10-2026 and 12 months from that date. -/
def anexo2RequestWindow (utilisationDoc exigibility : Date) : Date × Date :=
  if exigibility ≤ (⟨2026, 9, 30⟩ : Date) then (⟨2026, 10, 1⟩, addMonths ⟨2026, 10, 1⟩ 12)
  else (utilisationDoc, addMonths utilisationDoc 12)

def anexo2RequestOnTime (utilisationDoc exigibility filed : Date) : Bool :=
  let w := anexo2RequestWindow utilisationDoc exigibility
  decide (w.1 ≤ filed) && decide (filed ≤ w.2)

theorem art18_n8_window_later :
    anexo2RequestOnTime ⟨2026, 2, 1⟩ ⟨2026, 1, 15⟩ ⟨2027, 6, 1⟩ = true ∧
    anexo2RequestOnTime ⟨2026, 2, 1⟩ ⟨2026, 10, 15⟩ ⟨2027, 6, 1⟩ = false := by decide

/-! ## Anexo I — CIA -/

/-- Source: DL 97/2026 [anexo] art. 1 n.º 1, 6 (vigor 1900-01-01). CIA term: up to 25 years; within a PPP under DL
111/2012 it equals the partnership term. -/
def ciaTermValid (termYears : Nat) (pppTermYears : Option Nat) : Bool :=
  match pppTermYears with
  | some t => termYears == t
  | none => decide (termYears ≤ 25)

theorem cia_ppp_may_exceed_25 : ciaTermValid 30 (some 30) = true ∧ ciaTermValid 30 none = false := by decide

/-- Investor requisites of [anexo] art. 2 n.º 2. -/
structure InvestorReqs where
  technicalCapacity : Bool
  organisedAccounts : Bool
  profitByIndirectMethods : Bool
  taxAndSsRegular : Bool
  deriving Repr

/-- Source: DL 97/2026 [anexo] art. 2 n.º 1-2 (vigor 1900-01-01). Eligibility: residential rental area ≥ 700/1000 of
the total, every rent within the art. 2 n.º 2-3 moderate limit, and the four investor requisites. -/
def ciaEligible (rentalArea totalArea : Nat) (rents : List Cents) (rmmg2026 : Cents) (i : InvestorReqs) : Bool :=
  decide (700 * totalArea ≤ 1000 * rentalArea) && rents.all (fun r => isModerateRent r rmmg2026) &&
  i.technicalCapacity && i.organisedAccounts && !i.profitByIndirectMethods && i.taxAndSsRegular

/-- Source: Lei 73/2013 [corpo] art. 16 n.º 3 (vigor 2019-01-01). Municipal benefits: at most five years, renewable
once for an equal period. -/
def rfaleiGrantYears : Nat := 5
def rfaleiMaxYears : Nat := 2 * rfaleiGrantYears

/-- Source: DL 97/2026 [anexo] art. 3 n.º 1 c)-d), n.º 2 (vigor 1900-01-01). IMI rate in percent of the normal rate in
`year`: exempt for the `exemptionYears` (≤ 8) from the acquisition year inclusive, then 50 % until the CIA ends;
d) is capped at `dCapYears` years (Lei 73/2013 art. 16 n.º 3); nothing without the municipal deliberation. -/
def ciaImiPercent (municipalApproval : Bool) (acqYear exemptionYears ciaEndYear dCapYears year : Nat) : Nat :=
  let ex := min exemptionYears 8
  if !municipalApproval || year < acqYear then 100
  else if year < acqYear + ex then 0
  else if year ≤ ciaEndYear && year < acqYear + ex + dCapYears then 50
  else 100

/-- Per-benefit reading: d) alone up to 10 years; combined reading: c) + d) up to 10 years. -/
def dCapPerBenefit : Nat := rfaleiMaxYears
def dCapCombined (exemptionYears : Nat) : Nat := rfaleiMaxYears - min exemptionYears 8

/-- With 8 years of exemption, year 13 after acquisition (25-year CIA) is at 50 % on one reading, 100 % on the other. -/
theorem cia_imi_readings_differ :
    ciaImiPercent true 2027 8 2051 dCapPerBenefit 2040 = 50 ∧
    ciaImiPercent true 2027 8 2051 (dCapCombined 8) 2040 = 100 := by decide

theorem cia_imi_exemption_needs_renewal : rfaleiGrantYears < 8 ∧ 8 ≤ rfaleiMaxYears := by decide

/-- Source: DL 97/2026 [anexo] art. 3 n.º 1 h) (vigor 1900-01-01). TGIS verba 29.2 rate reduced by 50 % in proportion
to the share (per mille) of the OIA's assets under CIA leases; result in milli-percent × 1000. -/
def ciaTgis292RateX1000 (rate : Rate) (sharePerMille : Nat) : Int :=
  rate * 1000 - rate * (min sharePerMille 1000) / 2

/-- Source: DL 97/2026 [anexo] art. 3 n.º 1 g), n.º 4-5 (vigor 1900-01-01). Restitution of 50 % of the IVA on
architecture/engineering services (cents, floor); request from the second month after the documents' issue up to
one year from issue; AT decides within 90 days of IHRU's confirmation. -/
def ciaRestitution (ivaBorne : Cents) : Int := ivaBorne / 2

def ciaRestitutionRequestOnTime (issue filed : Date) : Bool :=
  let start := addMonths ⟨issue.y, issue.m, 1⟩ 2
  decide (start ≤ filed) && decide (filed ≤ addMonths issue 12)

def ciaRestitutionDecisionDeadline (ihruConfirmation : Date) : Date := Date.addDays ihruConfirmation 90

/-- Kind of property in [anexo] art. 3 n.º 1 a). -/
inductive CiaProperty | forConstruction | acquiredBuilt
  deriving DecidableEq, Repr

/-- Source: DL 97/2026 [anexo] art. 4 n.º 1-2 (vigor 1900-01-01). Leasing deadline set in the CIA: ≤ 5 years from
signature for i) (land/buildings for construction), ≤ 1 year for ii); IHRU may extend only the a) deadline. -/
def ciaLeaseOnTime (k : CiaProperty) (signature ciaDeadline firstLease : Date) (extendedTo : Option Date) : Bool :=
  let cap := match k with | .forConstruction => 60 | .acquiredBuilt => 12
  let deadline := match k, extendedTo with
    | .forConstruction, some e => e
    | _, _ => ciaDeadline
  decide (ciaDeadline ≤ addMonths signature cap) && decide (firstLease ≤ deadline)

theorem cia_no_extension_for_acquired :
    ciaLeaseOnTime .acquiredBuilt ⟨2026, 10, 1⟩ ⟨2027, 10, 1⟩ ⟨2028, 3, 1⟩ (some ⟨2028, 6, 1⟩) = false ∧
    ciaLeaseOnTime .forConstruction ⟨2026, 10, 1⟩ ⟨2027, 10, 1⟩ ⟨2028, 3, 1⟩ (some ⟨2028, 6, 1⟩) = true := by decide

/-- Source: DL 97/2026 [anexo] art. 4 n.º 3 (vigor 1900-01-01). At least eight months leased in each complete year of
the CIA, unless justified impediment. -/
def ciaOccupancyOk (monthsLeasedPerCompleteYear : List Nat) (justified : Bool) : Bool :=
  justified || monthsLeasedPerCompleteYear.all (8 ≤ ·)

/-- Source: DL 97/2026 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Repayment percentages whose period contains the
breach month `t` (months since signature) for a CIA of `term` months: a) 100 % in the first 120 months; b) 50 % after
120 months and before the last 60; c) 30 % in the last 60 months. -/
def ciaRepaymentMatches (term t : Nat) : List Nat :=
  (if t < 120 then [100] else []) ++
  (if 120 ≤ t ∧ t + 60 < term then [50] else []) ++
  (if t + 60 ≥ term ∧ t < term then [30] else [])

/-- Finding (depends on the reading): with each alínea standing alone, a 12-year CIA breached in
month 100 falls under both a) (100 %) and c) (30 %). -/
theorem cia_repayment_overlap : ciaRepaymentMatches 144 100 = [100, 30] := by decide

/-- From a 15-year term on, exactly one percentage applies at every moment of the CIA. -/
theorem cia_repayment_unique_from_15_years (term t : Nat) (h : 180 ≤ term) (ht : t < term) :
    (ciaRepaymentMatches term t).length = 1 := by
  unfold ciaRepaymentMatches
  by_cases h1 : t < 120
  · have h2 : ¬ (120 ≤ t ∧ t + 60 < term) := by omega
    have h3 : ¬ (t + 60 ≥ term ∧ t < term) := by omega
    simp [h1, h2, h3]
  · by_cases h2 : 120 ≤ t ∧ t + 60 < term
    · have h3 : ¬ (t + 60 ≥ term ∧ t < term) := by omega
      simp [h1, h2, h3]
    · have h3 : t + 60 ≥ term ∧ t < term := by omega
      simp [h1, h2, h3]

/-- Source: DL 97/2026 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Payment due within 30 days of the notification of
resolution (plus compensatory interest under LGT art. 35); enforcement afterwards. -/
def ciaRepaymentDue (notification : Date) : Date := Date.addDays notification 30

/-- Source: DL 97/2026 [anexo] art. 8 n.º 1-2 (vigor 1900-01-01). Transfer of the CIA position: all properties
alienated to the transferee, transferee eligible under art. 2 n.º 2, express assumption in the title (otherwise the
transfer is null), and the proposal communicated to IHRU at least 20 days in advance. -/
def ciaTransferAuthorisable (allPropertiesToTransferee transfereeEligible assumptionInTitle : Bool)
    (communicated alienation : Date) : Bool :=
  allPropertiesToTransferee && transfereeEligible && assumptionInTitle &&
  decide (Date.addDays communicated 20 ≤ alienation)

def ciaTransferNull (assumptionInTitle : Bool) : Bool := !assumptionInTitle

/-! ## Anexo II — IVA restitution for self-built HPP -/

/-- Source: DL 97/2026 [anexo2] art. 2 n.º 2-4 (vigor 1900-01-01). Value tested against the moderate price: VPT, or
land value (stamp-duty value if acquired for free) plus construction costs excluding IVA if higher. -/
def anexo2TestValue (vpt landValue constructionCosts : Cents) : Cents := max vpt (landValue + constructionCosts)

/-- Source: DL 97/2026 [anexo2] art. 2 n.º 1-2, 5 (vigor 1900-01-01). Eligibility: individual outside business, IVA
exigible by 31-12-2032, HPP construction with moderate value, affected to HPP within six months of the utilisation
document and kept 12 months unless exceptional circumstances. -/
def anexo2Eligible (individualNonBusiness : Bool) (exigibility : Date) (vpt land costs : Cents)
    (utilisationDoc : Date) (hppFrom : Option Date) (kept12Months exceptional : Bool) : Bool :=
  individualNonBusiness && decide (exigibility ≤ (⟨2032, 12, 31⟩ : Date)) &&
  isModeratePrice (anexo2TestValue vpt land costs) &&
  (match hppFrom with
   | none => false
   | some d => withinMonths utilisationDoc d 6) &&
  (kept12Months || exceptional)

/-- A VPT above the limit disqualifies even when land plus costs are low. -/
theorem anexo2_vpt_dominates (land costs : Cents) (h : land + costs ≤ 66098200) :
    isModeratePrice (anexo2TestValue 70000000 land costs) = false := by
  unfold Cents at *
  simp [anexo2TestValue, isModeratePrice, cimt17bSecondBracketTop]
  omega

/-- Source: DL 97/2026 [anexo2] art. 5 (vigor 1900-01-01). Refund within 150 days of the fully instructed request. -/
def anexo2RefundDeadline (receipt : Date) : Date := Date.addDays receipt 150

/-- Source: DL 97/2026 [anexo2] art. 7 (vigor 1900-01-01). AT may correct the refund within four years of the end of
the legal deadline for the conditions. -/
def anexo2CorrectionOnTime (conditionsDeadline correction : Date) : Bool :=
  withinMonths conditionsDeadline correction 48

/-! ## Anexo III — RSAA -/

/-- Source: DL 97/2026 [anexo3] art. 4 n.º 1-3 (vigor 1900-01-01). Rent (excluding CC art. 1078 charges) at most the
typology limit set by portaria (parameter, base 80 % of the INE median), updated by the NRAU factor (per mille). -/
def rsaaRentOk (rentExclCharges typologyLimit : Cents) (updateFactorPerMille : Nat) : Bool :=
  decide (rentExclCharges * 1000 ≤ typologyLimit * updateFactorPerMille)

/-- Purpose of an affordable lease ([anexo3] art. 3 n.º 1). -/
inductive RsaaPurpose | permanent | temporary
  deriving DecidableEq, Repr

/-- Source: DL 97/2026 [anexo3] art. 5 n.º 1-2 (vigor 1900-01-01). Minimum term: three years (permanent residence),
three months (temporary residence). -/
def rsaaMinTermMonths : RsaaPurpose → Nat
  | .permanent => 36
  | .temporary => 3

/-- Source: DL 97/2026 [anexo3] art. 6 n.º 3-4 (vigor 1900-01-01). Landlord's submission deadline: 15 January of the
year after the contract; IHRU's communication to AT: end of February of that year. -/
def rsaaLandlordDeadline (contract : Date) : Date := ⟨contract.y + 1, 1, 15⟩
def rsaaIhruDeadline (contract : Date) : Date := ⟨contract.y + 1, 2, Date.daysInMonth (contract.y + 1) 2⟩

/-- Source: DL 97/2026 [anexo3] art. 6 n.º 1-3, 5 (vigor 1900-01-01). Rental income is exempt from IRS/IRC when the
RSAA conditions hold and the landlord submitted in time (effects from the contract date; renewals and transfers
keep it while the contract is in force). -/
def rsaaExempt (conditionsMet : Bool) (contract submitted : Date) : Bool :=
  conditionsMet && decide (submitted ≤ rsaaLandlordDeadline contract)

/-- Source: DL 97/2026 [anexo3] art. 6 n.º 2 (vigor 1900-01-01). Income relevant for the rate: with englobamento the
exempt income is mandatorily added. -/
def rsaaRateBase (otherIncome exemptIncome : Cents) (englobamento : Bool) : Cents :=
  if englobamento then otherIncome + exemptIncome else otherIncome

/-- Source: DL 97/2026 [anexo3] art. 8 n.º 1, 3 (vigor 1900-01-01). Municipal programmes: contracts get the art. 6
regime if within the art. 4 limits and art. 5 terms; IHRU must communicate the programme within 30 days. -/
def rsaaMunicipalContractExempt (withinLimits withinMinTerm : Bool) : Bool := withinLimits && withinMinTerm

def rsaaIhruProgrammeDeadline (municipalCommunication : Date) : Date := Date.addDays municipalCommunication 30

end Law.Acts.DL_97_2026.P007
