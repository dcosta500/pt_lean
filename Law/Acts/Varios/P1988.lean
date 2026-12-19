import Law.Common

/-!
# Varios batch 1988: Portarias 180/2022, 13-A/2022, 135/2022, 54-B/2023, 454-A/2023, 156/2025

## Articles formalized
* Portaria 180/2022 [decreto] 11, 16, 18, 19: 2022 exceptional aid to livestock sectors (pig aid of 9 €/sow and
  4 €/fattening pig, application window 25 Jul–12 Aug 2022, 31 May 2022 cut-off for stock declarations, payment by
  30 Sep 2022, budget management: proportional reduction, reallocation of surplus, +20 % cap on unit values).
* Portaria 13-A/2022 [corpo] 4: quarterly communication of service contracts (10th business day after the
  quarter, only for entities with organised accounting, accepted authentication means).
* Portaria 135/2022 [corpo] 2, 4-A, 6: VAT-equivalent amount under the PRR (data items, 10-business-day refund,
  end-of-February annual communication, certification by contabilista certificado or public accountant, 20 + 10 + 2
  business-day transfer chain, quarterly minimum periodicity, 2021 transitional deadline, entry into force).
* Portaria 54-B/2023 [corpo] 3, 7, 10, 12, 14, 16: agricultural insurance support (adverse climatic event > 20 %
  on a 3-year mean or 5-year olympic mean, collective contract ≥ 5 farmers, young farmer 18–40, eligible premiums,
  aid levels 70/60/57 %, 45 + 5 business-day decision deadlines, 45 business-day payment, reductions and the
  > 20 % over-declaration sanction capped at full recovery).
* Portaria 454-A/2023 [decreto] 3, 6, 8, 10, 17: USF modelo B (ENA mandate of three renewable years, population
  4 000–18 000, 30-day ULS appraisal, 30-day ENA opinion with suspension, IDG ≥ 60 % transition from 2024-01-01,
  IDE ≥ 65 % from the first day of the following month).
* Portaria 156/2025 [corpo] 1, 4, 5, 13: ECCI pilot (6 ULS, 9 months, 0,4 ECCI per 1 000 residents aged 75+,
  30 users per ECCI, ≥ 2 specialist + 3 general nurses or a fallback of 1 specialist, 8–20 h day cover and
  20–8 h night roster, performance compensation capped at 900 €/month).

## Triaged
* Portaria 156/2025 [corpo] 6 (organisational: optional articulation with hospital services, "em número
  adequado").

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`). Day periods on `Date.toDays`; business-day periods
  take the count of business days elapsed as an input (no holiday calendar).
* Portaria 180/2022 art. 19 is modelled per sector (dotação `dot`, eligible claims `claim`), in `Nat` cents, with
  floor division where the text says "proporcionalmente" (it gives no rounding rule). Step 1 caps each sector at
  its dotação (n.º 1); step 2 restores over-budget sectors in proportion to their reduction, never above the claim
  (n.º 2, "até ao limite máximo do valor unitário de referência"); step 3 spreads what is left in proportion to the
  dotações, raising each sector by at most 20 % of its claim (n.º 3). The n.º 4 despacho is left out.
* Portaria 54-B/2023 art. 3 b): "mais de 20 %" of either base; which base is used is an input (`Basis`).
  Art. 7 n.º 1 b): a contract is described by the loss threshold above which it pays; eligible iff the threshold
  is ≥ 20 % (so only losses strictly above 20 % are indemnified). Art. 3 g): "entre 18 e 40" read inclusively.
* Portaria 54-B/2023 art. 10: categories overlap; the alíneas are read in order. `aidLevel_is_max` shows this
  equals the most favourable applicable level, so the ordering question does not matter.
* Portaria 54-B/2023 art. 16 n.º 3 c): "a diferença ... for superior a 20 %" does not say 20 % of what. Both
  bases are defined (`overDeclared`, of the claimed amount, and `overDeclaredOnDetermined`, of the determined
  amount); `sanction_bases_differ` gives a case where they disagree. Net payment = determined − difference,
  floored at 0 (n.º 4).
* Portaria 156/2025 art. 4 n.º 1: "1 ECCI por cada 1000 residentes ... multiplicado por 0,4" has no rounding rule;
  floor and ceiling readings are both defined (`ecci_rounding_differs`).
* Month arithmetic (ENA mandate, pilot duration, IDE start) keeps the day of month (no end-of-month clipping).

## Findings
None.

## Notes (not findings)
* Portaria 180/2022 art. 3 n.º 2 (read from the DB) splits the 24,3 M€ of n.º 1 exactly (`dotacoes_sum`).
* Portaria 180/2022 art. 19: once a surplus survives step 2, every over-budget sector has been restored in full
  (`step2_full_restore`), so the "desses setores" of n.º 3 can only add the 20 % uplift.
* Portaria 135/2022 art. 6 n.º 2 moves the 2021 data deadline from end of February 2022 (art. 2 n.º 3, already
  past at publication on 2022-04-01) to end of June 2022 (`deadline_2021_extended`).
* Portaria 135/2022 art. 4-A: the business-day deadlines (20 + 10 + 2) bound each step, but nothing bounds the gap
  between the ministerial decision and the request for transfer of funds (`transferChainBound` takes it as input).
* Portaria 54-B/2023 art. 16: just above the 20 % threshold the net payment drops by the whole difference
  (`sanction_cliff`); from a difference of half the claim upwards nothing is paid (`sanction_wipes_out`).
* Portaria 13-A/2022 art. 4 n.º 5 points to "o número anterior" (n.º 4, AMA's onward transmission); the fallback
  is modelled for that transmission as written. Portaria 156/2025 art. 4 n.º 4 lets an ECCI work with a single
  nurse, below the five of n.º 3 ("sem prejuízo do disposto no número seguinte" makes this deliberate).
* Left out: data-item lists (Portaria 135/2022 art. 2 n.º 1-2; Portaria 13-A/2022 art. 4 n.º 4), competences and
  the internal rules of ENA (Portaria 454-A/2023 art. 3 n.º 2, 4, 5), annex lists (art. 17 n.º 3-7), the IDE
  table and quadro I of Portaria 156/2025 (arts. 10, 13 take the computed compensation as an input).
-/

namespace Law.Acts.Varios.P1988

open Law

/-! ## Helpers -/

/-- Month index `y*12 + (m-1)` of a date. -/
def monthIdx (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- Add `k` months to a date, keeping the day of month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  ⟨i / 12, i % 12 + 1, t.d⟩

/-- First day of the month after the month of `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  let i := monthIdx t + 1
  ⟨i / 12, i % 12 + 1, 1⟩

/-- Last day of a month. -/
def endOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- `t` falls on or before the calendar day `e + n` (period of `n` calendar days counted from `e`). -/
def withinDays (e t : Date) (n : Nat) : Prop := t.toDays ≤ e.toDays + n

instance (e t : Date) (n : Nat) : Decidable (withinDays e t n) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-! ## Portaria 180/2022 — exceptional aid to livestock sectors (2022) -/

/-- Source: Portaria 180/2022 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Global dotação: 24,3 M€ (cents). -/
def dotacaoGlobal : Nat := 2430000000

/-- Source: Portaria 180/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Sector dotações: poultry 4,4 M€,
pig meat 6,4 M€, cow milk 13,5 M€ (cents). -/
def dotacaoAves : Nat := 440000000
def dotacaoSuino : Nat := 640000000
def dotacaoLeite : Nat := 1350000000

theorem dotacoes_sum : dotacaoAves + dotacaoSuino + dotacaoLeite = dotacaoGlobal := by decide

/-- Source: Portaria 180/2022 [decreto] art. 11 (vigor 1900-01-01). Pig-sector flat aid from the December 2021
stock declaration: 9 € per breeding sow, 4 € per fattening pig (cents, before art. 19 adjustments). -/
def pigAid (sows fatteners : Nat) : Nat := 900 * sows + 400 * fatteners

/-- Source: Portaria 180/2022 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Applications are submitted between
25 July and 12 August 2022 (inclusive). -/
def inApplicationWindow (t : Date) : Prop := (⟨2022, 7, 25⟩ : Date) ≤ t ∧ t ≤ (⟨2022, 8, 12⟩ : Date)

instance (t : Date) : Decidable (inApplicationWindow t) := by unfold inApplicationWindow; infer_instance

/-- Source: Portaria 180/2022 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Source: Portaria 180/2022 [decreto]
art. 16 n.º 4 (vigor 1900-01-01). Stock declarations (AVIDEC for art. 5 b), SNIRA for art. 9) count only if
submitted by 31 May 2022. -/
def declarationCounts (submitted : Date) : Prop := submitted ≤ (⟨2022, 5, 31⟩ : Date)

instance (t : Date) : Decidable (declarationCounts t) := by unfold declarationCounts; infer_instance

/-- Source: Portaria 180/2022 [decreto] art. 16 (vigor 1900-01-01). An application is admissible when made
electronically on iDigital (n.º 1), within the window (n.º 2), on a timely declaration (n.º 3-4), by a candidate
meeting the Portaria 58/2017 registration and identification rules (n.º 5, an input). -/
def applicationAdmissible (viaIDigital registered : Bool) (submittedOn declaredOn : Date) : Prop :=
  viaIDigital = true ∧ inApplicationWindow submittedOn ∧ declarationCounts declaredOn ∧ registered = true

/-- Source: Portaria 180/2022 [decreto] art. 18 n.º 1 (vigor 1900-01-01). IFAP pays by bank transfer by
30 September 2022. -/
def paymentOnTime (paidOn : Date) : Prop := paidOn ≤ (⟨2022, 9, 30⟩ : Date)

instance (t : Date) : Decidable (paymentOnTime t) := by unfold paymentOnTime; infer_instance

/-- The order of the art. 16 / art. 18 dates is coherent: declaration cut-off < window < payment deadline,
leaving 49 calendar days between the window close and the payment deadline. -/
theorem calendar_180_coherent :
    (⟨2022, 5, 31⟩ : Date) < ⟨2022, 7, 25⟩ ∧ (⟨2022, 8, 12⟩ : Date) < ⟨2022, 9, 30⟩ ∧
    Date.toDays ⟨2022, 9, 30⟩ - Date.toDays ⟨2022, 8, 12⟩ = 49 := by decide

/-- Source: Portaria 180/2022 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Individual amount when a sector's
eligible applications exceed its dotação: proportional reduction `claim * dot / total` (floor). -/
def individualAmount (claim total dot : Nat) : Nat :=
  if total > dot then claim * dot / total else claim

theorem individualAmount_le (claim total dot : Nat) : individualAmount claim total dot ≤ claim := by
  unfold individualAmount
  split
  · exact Nat.div_le_of_le_mul (by
      have : claim * dot ≤ claim * total := Nat.mul_le_mul_left _ (by omega)
      rw [Nat.mul_comm total]; exact this)
  · exact Nat.le_refl _

/-- A sector: its dotação (art. 3 n.º 2) and the global value of its eligible applications. -/
structure Sector where
  dot : Nat
  claim : Nat

/-- Source: Portaria 180/2022 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Step 1: each sector receives at most
its dotação. -/
def step1 (s : Sector) : Nat := min s.claim s.dot

def reduction (s : Sector) : Nat := s.claim - s.dot
def leftover (s : Sector) : Nat := s.dot - s.claim

def totalReduction (ss : List Sector) : Nat := (ss.map reduction).foldr (· + ·) 0
def totalLeftover (ss : List Sector) : Nat := (ss.map leftover).foldr (· + ·) 0

/-- Source: Portaria 180/2022 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Step 2: the leftover of under-budget
sectors is reallocated to over-budget sectors in proportion to their reduction, up to the full claim. -/
def step2Extra (ss : List Sector) (s : Sector) : Nat :=
  if totalReduction ss = 0 then 0
  else reduction s * min (totalLeftover ss) (totalReduction ss) / totalReduction ss

/-- Source: Portaria 180/2022 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Step 3: what still remains is spread in
proportion to the dotações, raising unit values by at most 20 % (so at most 20 % of the sector's claim). -/
def step3Extra (ss : List Sector) (s : Sector) : Nat :=
  if (ss.map Sector.dot).foldr (· + ·) 0 = 0 then 0
  else min ((totalLeftover ss - min (totalLeftover ss) (totalReduction ss)) * s.dot /
      (ss.map Sector.dot).foldr (· + ·) 0) (s.claim * 20 / 100)

/-- Source: Portaria 180/2022 [decreto] art. 19 (vigor 1900-01-01). Final sector amount after n.º 1-3. -/
def sectorAmount (ss : List Sector) (s : Sector) : Nat := step1 s + step2Extra ss s + step3Extra ss s

/-- Steps 1-2 never pay a sector more than its eligible claim (n.º 2 "até ao limite máximo"). -/
theorem step12_le_claim (ss : List Sector) (s : Sector) : step1 s + step2Extra ss s ≤ s.claim := by
  unfold step1 step2Extra reduction
  split
  · omega
  · rename_i h
    have hp : min (totalLeftover ss) (totalReduction ss) ≤ totalReduction ss := Nat.min_le_right _ _
    have : (s.claim - s.dot) * min (totalLeftover ss) (totalReduction ss) / totalReduction ss
        ≤ s.claim - s.dot :=
      Nat.div_le_of_le_mul (by
        rw [Nat.mul_comm (totalReduction ss)]; exact Nat.mul_le_mul_left _ hp)
    omega

/-- The final amount never exceeds 120 % of the eligible claim. -/
theorem sectorAmount_le_120 (ss : List Sector) (s : Sector) :
    sectorAmount ss s ≤ s.claim + s.claim * 20 / 100 := by
  have h12 := step12_le_claim ss s
  have h3 : step3Extra ss s ≤ s.claim * 20 / 100 := by
    unfold step3Extra; split
    · omega
    · exact Nat.min_le_right _ _
  unfold sectorAmount; omega

/-- If a surplus remains after step 2, the step-2 pool equalled the total reduction, so each over-budget
sector is restored exactly in full. -/
theorem step2_full_restore (ss : List Sector) (s : Sector)
    (h : totalReduction ss < totalLeftover ss) (hr : totalReduction ss ≠ 0) :
    step2Extra ss s = reduction s := by
  unfold step2Extra
  simp only [hr, if_false]
  rw [Nat.min_eq_right (Nat.le_of_lt h)]
  exact Nat.mul_div_cancel _ (Nat.pos_of_ne_zero hr)

/-! ## Portaria 13-A/2022 art. 4 — communication of service contracts -/

/-- Source: Portaria 13-A/2022 [corpo] art. 4 n.º 3 (vigor 2023-05-31). Authentication means (alínea c revoked). -/
inductive AuthMeans
  | cartaoCidadao | chaveMovelDigital | revokedC | stork | otherEUeIDAS
  deriving DecidableEq, Repr

def authAccepted : AuthMeans → Bool
  | .revokedC => false
  | _ => true

/-- Quarter index of a date (`y*4 + (m-1)/3`). -/
def quarterIdx (t : Date) : Nat := t.y * 4 + (t.m - 1) / 3

/-- Source: Portaria 13-A/2022 [corpo] art. 4 n.º 1 (vigor 2023-05-31). The beneficiary that has or must have
organised accounting communicates, via ePortugal, by the 10th business day after the end of the quarter, the
contracts concluded in that quarter. `bizDaysAfterQuarter` = business day (counted after quarter end) of the
communication. Returns whether a duty exists and is met. -/
def communicationCompliant (organisedAccounting viaEPortugal : Bool) (auth : AuthMeans)
    (contractQuarter reportedQuarter bizDaysAfterQuarter : Nat) : Prop :=
  organisedAccounting = false ∨
    (viaEPortugal = true ∧ authAccepted auth = true ∧ reportedQuarter = contractQuarter ∧
      bizDaysAfterQuarter ≤ 10)

/-- Source: Portaria 13-A/2022 [corpo] art. 4 n.º 5 (vigor 2023-05-31). When the information systems are
unavailable, the n.º 4 transmission may use other secure electronic means. -/
def alternativeMeansAllowed (systemsUnavailable secureElectronic : Bool) : Bool :=
  systemsUnavailable && secureElectronic

/-! ## Portaria 135/2022 — VAT-equivalent amount under the PRR -/

/-- Source: Portaria 135/2022 [corpo] art. 2 n.º 2 f) (vigor 2025-02-15). After a credit note, cancellation or
other return of VAT, the amount is returned within at most 10 business days. -/
def refundOnTime (bizDaysSinceEvent : Nat) : Prop := bizDaysSinceEvent ≤ 10

/-- Source: Portaria 135/2022 [corpo] art. 2 n.º 3 (vigor 2025-02-15). Data for year `y` not yet communicated are
sent by the end of February of `y + 1`. Source: Portaria 135/2022 [corpo] art. 6 n.º 2 (vigor 1900-01-01). For
2021 the deadline is the end of June 2022. -/
def annualDeadline (y : Nat) : Date :=
  if y = 2021 then endOfMonth 2022 6 else endOfMonth (y + 1) 2

theorem deadline_2021_extended :
    annualDeadline 2021 = ⟨2022, 6, 30⟩ ∧ endOfMonth 2022 2 < (⟨2022, 4, 1⟩ : Date) := by decide

/-- Who certifies the communication (art. 2 n.º 4-5). -/
inductive Certifier
  | none | contabilistaCertificado | contabilistaPublico | responsavelContas
  deriving DecidableEq, Repr

/-- Source: Portaria 135/2022 [corpo] art. 2 n.º 4 (vigor 2025-02-15). Source: Portaria 135/2022 [corpo] art. 2
n.º 5 (vigor 2025-02-15). VAT-taxable beneficiaries need certification by a contabilista certificado; public
administration entities that are not companies (and reclassified public entities) use their public accountant,
or the entity responsible for the accounts when they have none. -/
def requiredCertifier (vatTaxable publicNonCompany hasPublicAccountant : Bool) : Certifier :=
  if !vatTaxable then .none
  else if publicNonCompany then (if hasPublicAccountant then .contabilistaPublico else .responsavelContas)
  else .contabilistaCertificado

/-- Source: Portaria 135/2022 [corpo] art. 4-A n.º 2 (vigor 2023-11-11). Budget-change requests are submitted at
least quarterly: consecutive submissions at most one quarter apart (quarter indices). -/
def periodicityOk (prevQuarter nextQuarter : Nat) : Prop := nextQuarter ≤ prevQuarter + 1

/-- Source: Portaria 135/2022 [corpo] art. 4-A n.º 4 (vigor 2023-11-11). Source: Portaria 135/2022 [corpo]
art. 4-A n.º 6 (vigor 2023-11-11). Business-day chain: decision ≤ 20 after submission, transfer to the Agência
≤ 10 after the request for funds, transfer to beneficiaries ≤ 2 after receipt. `requestGap` (decision → request)
is not bounded by the text. Latest beneficiary payment, in business days after submission. -/
def transferChainBound (requestGap : Nat) : Nat := 20 + requestGap + 10 + 2

def chainCompliant (decision request receipt payment : Nat) : Prop :=
  decision ≤ 20 ∧ decision ≤ request ∧ receipt ≤ request + 10 ∧ request ≤ receipt ∧
    payment ≤ receipt + 2

theorem chain_bound (d r c p : Nat) (h : chainCompliant d r c p) :
    p ≤ transferChainBound (r - d) := by
  unfold chainCompliant at h; unfold transferChainBound; omega

/-- Source: Portaria 135/2022 [corpo] art. 6 n.º 1 (vigor 1900-01-01). In force the day after publication
(DR of 2022-04-01). -/
def entryIntoForce135 : Date := Date.addDays ⟨2022, 4, 1⟩ 1

example : entryIntoForce135 = ⟨2022, 4, 2⟩ := by decide

/-! ## Portaria 54-B/2023 — support for agricultural insurance -/

/-- Base for the average annual production (art. 3 b)). -/
inductive Basis | threeYearMean | fiveYearOlympic
  deriving DecidableEq, Repr

/-- Sum of the 5 values minus the highest and lowest (three middle values). -/
def olympicSum (a b c d e : Nat) : Nat :=
  let l := [a, b, c, d, e]
  a + b + c + d + e - l.foldr max 0 - l.foldr min a

/-- Source: Portaria 54-B/2023 [corpo] art. 3 b) (vigor 1900-01-01). Adverse climatic event: destroys more than
20 % of the farmer's average annual production, on the 3 previous years' mean or on the 5-year mean without the
highest and lowest values. `p3` the last three years, `p5` the last five. Exact: `loss > 20 % × sum / 3`. -/
def adverseEvent (basis : Basis) (loss : Nat) (p3 : Nat × Nat × Nat) (p5 : Nat × Nat × Nat × Nat × Nat) :
    Bool :=
  match basis with
  | .threeYearMean => decide (loss * 3 * 100 > 20 * (p3.1 + p3.2.1 + p3.2.2))
  | .fiveYearOlympic =>
    let (a, b, c, d, e) := p5
    decide (loss * 3 * 100 > 20 * olympicSum a b c d e)

/-- The two bases of art. 3 b) can disagree on the same loss. -/
theorem adverseEvent_bases_differ :
    adverseEvent .threeYearMean 21 (100, 100, 100) (100, 100, 100, 200, 200) = true ∧
    adverseEvent .fiveYearOlympic 21 (100, 100, 100) (100, 100, 100, 200, 200) = false := by decide

/-- Source: Portaria 54-B/2023 [corpo] art. 3 d) (vigor 1900-01-01). Collective contract: a legal person acting
for a group of at least five farmers. -/
def isCollectiveContract (legalPerson : Bool) (farmers : Nat) : Bool := legalPerson && decide (5 ≤ farmers)

/-- Source: Portaria 54-B/2023 [corpo] art. 3 g) (vigor 1900-01-01). Young farmer in first installation: aged
18–40 (inclusive), formally holding and directly managing the holding, activity started at most five years
(60 months) before the earliest official record date. -/
def youngFarmerFirstInstall (age : Nat) (holderAndManager : Bool) (monthsStartBeforeRecord : Nat) : Bool :=
  decide (18 ≤ age ∧ age ≤ 40) && holderAndManager && decide (monthsStartBeforeRecord ≤ 60)

/-- Source: Portaria 54-B/2023 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Source: Portaria 54-B/2023 [corpo]
art. 7 n.º 2 (vigor 1900-01-01). A premium is eligible when the contract (under Portaria 65/2014) covers a listed
risk (a), pays only losses above a threshold ≥ 20 % of average production (b, `threshold` in milli-percent),
includes all insurable parcels of the crop in the production unit (c), and is not excluded: double cover by the
sectoral «Seguros de Colheita» or other public instruments (2 a), wine grapes (2 b), same risks/period/crop on the
same parcel (2 c). -/
def premiumEligible (coveredRisk : Bool) (threshold : Rate) (allParcels doubleCover wineGrapes overlap : Bool) :
    Bool :=
  coveredRisk && decide (20000 ≤ threshold) && allParcels && !doubleCover && !wineGrapes && !overlap

/-- A contract described by its threshold pays a loss (milli-percent of average production) above it. -/
def contractPays (threshold loss : Rate) : Bool := decide (loss > threshold)

/-- An eligible contract only pays losses of more than 20 %, i.e. losses that (on the same basis) are adverse
events within art. 3 b). -/
theorem eligible_pays_only_above_20 (cr ap dc wg ov : Bool) (th loss : Rate)
    (he : premiumEligible cr th ap dc wg ov = true) (hp : contractPays th loss = true) : loss > 20000 := by
  unfold premiumEligible at he; unfold contractPays at hp
  simp only [Bool.and_eq_true, decide_eq_true_eq] at he hp
  unfold Rate at *; omega

/-- Source: Portaria 54-B/2023 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Taxes, parafiscal charges and policy
costs are not eligible. -/
def eligiblePremium (premium taxes policyCosts : Cents) : Cents := max 0 (premium - taxes - policyCosts)

/-- Source: Portaria 54-B/2023 [corpo] art. 10 (vigor 1900-01-01). Aid level (milli-percent of the premium):
70 % for holdings under the Estatuto da Agricultura Familiar; 60 % for collective contracts, insured last year, or
young farmers in first installation; 57 % otherwise. -/
def aidLevel (familyFarming collective insuredLastYear youngFarmer : Bool) : Rate :=
  if familyFarming then 70000
  else if collective || insuredLastYear || youngFarmer then 60000
  else 57000

/-- The ordered reading equals the most favourable applicable level. -/
theorem aidLevel_is_max (f c i y : Bool) :
    (f = true → aidLevel f c i y ≥ 70000) ∧ ((c || i || y) = true → aidLevel f c i y ≥ 60000) ∧
    aidLevel f c i y ≥ 57000 ∧ aidLevel f c i y ≤ 70000 := by
  cases f <;> cases c <;> cases i <;> cases y <;> decide

/-- Aid amount on the eligible premium, exact in units of 10⁻⁵ cent. -/
def aidAmount (premium taxes policyCosts : Cents) (f c i y : Bool) : Int :=
  scaled (eligiblePremium premium taxes policyCosts) (aidLevel f c i y)

/-- Source: Portaria 54-B/2023 [corpo] art. 12 n.º 1 (vigor 2024-02-13). Source: Portaria 54-B/2023 [corpo]
art. 12 n.º 2 (vigor 2024-02-13). Decision within 45 business days after IFAP's validation; communication within 5
business days of the decision (business-day indices). -/
def decisionTimely (validation decision communication : Nat) : Prop :=
  validation ≤ decision ∧ decision ≤ validation + 45 ∧ decision ≤ communication ∧
    communication ≤ decision + 5

/-- Source: Portaria 54-B/2023 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Payment, to the IBAN given by the insurer,
within 45 business days after the payment request. -/
def paymentTimely (bizDaysSinceRequest : Nat) : Prop := bizDaysSinceRequest ≤ 45

/-- Source: Portaria 54-B/2023 [corpo] art. 16 n.º 3 c) (vigor 2024-02-13). Over-declaration: difference between
claimed and determined amount above 20 % of the claimed amount. -/
def overDeclared (claimed determined : Nat) : Bool := decide ((claimed - determined) * 100 > 20 * claimed)

/-- Alternative reading: above 20 % of the determined amount. -/
def overDeclaredOnDetermined (claimed determined : Nat) : Bool :=
  decide ((claimed - determined) * 100 > 20 * determined)

/-- Source: Portaria 54-B/2023 [corpo] art. 16 (vigor 2024-02-13). Net support: computed on the eligible amount
determined by the controls (n.º 1); nothing if the eligibility criteria fail (n.º 3 a); proportional reduction for
the months of breach of art. 8 n.º 1 duties (n.º 3 b); above the 20 % threshold an extra sanction equal to the
difference (n.º 3 c), with reduction + sanction capped at full recovery (n.º 4). -/
def netSupport (eligible : Bool) (claimed determined breachMonths periodMonths : Nat) : Nat :=
  if !eligible then 0
  else
    let base := if periodMonths = 0 then determined
      else determined - determined * breachMonths / periodMonths
    if overDeclared claimed determined then base - (claimed - determined) else base

theorem sanction_bases_differ :
    overDeclared 100 82 = false ∧ overDeclaredOnDetermined 100 82 = true := by decide

/-- Cliff: at a difference of 20 % of the claim the full determined amount is paid; one cent more and the
difference is deducted again. -/
theorem sanction_cliff :
    netSupport true 10000 8000 0 0 = 8000 ∧ netSupport true 10000 7999 0 0 = 5998 := by decide

/-- From a difference of half the claim upwards, nothing is paid (n.º 4 floor). -/
theorem sanction_wipes_out (claimed determined : Nat) (hd : determined ≤ claimed)
    (h : determined * 2 ≤ claimed) (hc : 0 < claimed) :
    netSupport true claimed determined 0 0 = 0 := by
  have : (claimed - determined) * 100 > 20 * claimed := by omega
  simp [netSupport, overDeclared, this]
  omega

/-! ## Portaria 454-A/2023 — USF modelo B -/

/-- Source: Portaria 454-A/2023 [decreto] art. 3 n.º 3 (vigor 1900-01-01). ENA coordinator and team are designated
for three years, renewable for equal periods: end of the `k`-th period (k = 0 the first). -/
def enaMandateEnd (designation : Date) (renewals : Nat) : Date := addMonths designation (36 * (renewals + 1))

/-- Source: Portaria 454-A/2023 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Source: Portaria 454-A/2023 [decreto]
art. 6 n.º 2 (vigor 1900-01-01). Requirements: population 4 000–18 000 users (the Regime's art. 8 n.º 3 exception is
an input), adequate multiprofessional team (judgment), favourable ENA opinion; then the ULS board may approve. -/
def usfBMayBeApproved (population : Nat) (regimeException adequateTeam favourableOpinion : Bool) : Bool :=
  (decide (4000 ≤ population ∧ population ≤ 18000) || regimeException) && adequateTeam && favourableOpinion

/-- Source: Portaria 454-A/2023 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The ULS board appraises the
application within 30 days of its submission. -/
def ulsAppraisalTimely (submission deliberation : Date) : Prop := withinDays submission deliberation 30

/-- Source: Portaria 454-A/2023 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Source: Portaria 454-A/2023 [decreto]
art. 10 n.º 1 (vigor 1900-01-01). Source: Portaria 454-A/2023 [decreto] art. 10 n.º 2 (vigor 1900-01-01). After a
favourable ULS deliberation, the ENA opinion is issued and communicated within 30 days, suspended during
additional diligences (`suspendedDays`). -/
def enaOpinionTimely (favourableDeliberation : Bool) (deliberation opinion : Date) (suspendedDays : Nat) : Prop :=
  favourableDeliberation = true ∧ withinDays deliberation opinion (30 + suspendedDays)

/-- Without suspension, a timely procedure ends within 60 days of submission. -/
theorem usf_procedure_60_days (s d o : Date)
    (h1 : ulsAppraisalTimely s d) (h2 : enaOpinionTimely true d o 0) : withinDays s o 60 := by
  unfold ulsAppraisalTimely enaOpinionTimely withinDays at *; omega

/-- Source: Portaria 454-A/2023 [decreto] art. 17 n.º 1 (vigor 2024-10-18). USF modelo A and UCSP that had applied
for USF when the Regime entered into force move fully to the regime, with effect from 2024-01-01, when their IDG
for 2022 (a) or 2023 (b) is ≥ 60 % (milli-percent). -/
def transitionEligible (appliedAtEntry : Bool) (idg2022 idg2023 : Rate) : Bool :=
  appliedAtEntry && (decide (60000 ≤ idg2022) || decide (60000 ≤ idg2023))

def transitionEffect : Date := ⟨2024, 1, 1⟩

/-- Source: Portaria 454-A/2023 [decreto] art. 17 n.º 2 (vigor 2024-10-18). USF modelo A under the Regime's
art. 36 n.º 3: the career, supplement and incentive regime applies from the first day of the month after the
month in which IDE ≥ 65 % is reached. -/
def careerRegimeStart (ide : Rate) (reachedOn : Date) : Option Date :=
  if 65000 ≤ ide then some (firstOfNextMonth reachedOn) else none

example : careerRegimeStart 65000 ⟨2024, 12, 15⟩ = some ⟨2025, 1, 1⟩ := by decide

/-! ## Portaria 156/2025 — ECCI pilot -/

/-- Source: Portaria 156/2025 [corpo] art. 1 (vigor 1900-01-01). Pilot in 6 ULS for 9 months from its start. -/
def pilotUls : Nat := 6
def pilotEnd (start : Date) : Date := addMonths start 9

/-- Source: Portaria 156/2025 [corpo] art. 4 n.º 1 (vigor 2026-02-26). Number of ECCI per ULS: one per 1 000
residents aged 75+, times 0,4 (subject to the national coordinators' approval). No rounding rule: floor and
ceiling readings. -/
def ecciFloor (residents75 : Nat) : Nat := residents75 * 4 / 10000
def ecciCeil (residents75 : Nat) : Nat := (residents75 * 4 + 9999) / 10000

theorem ecci_rounding_differs : ecciFloor 12000 = 4 ∧ ecciCeil 12000 = 5 := by decide

/-- Source: Portaria 156/2025 [corpo] art. 4 n.º 2 (vigor 2026-02-26). Each ECCI attends up to 30 users/informal
carers; the 1:30 proportion holds over aggregated ECCI. -/
def ecciCapacityOk (ecci users : Nat) : Prop := users ≤ 30 * ecci

/-- Source: Portaria 156/2025 [corpo] art. 4 n.º 3 (vigor 2026-02-26). Source: Portaria 156/2025 [corpo] art. 4
n.º 4 (vigor 2026-02-26). Staffing: at least 2 specialist and 3 general nurses; if the ULS lacks nurses to complete
all ECCI, at least 1 specialist nurse. -/
def ecciStaffingOk (insufficientNurses : Bool) (specialists generalists : Nat) : Bool :=
  if insufficientNurses then decide (1 ≤ specialists)
  else decide (2 ≤ specialists ∧ 3 ≤ generalists)

theorem ecci_full_team_five (sp g : Nat) (h : ecciStaffingOk false sp g = true) : 5 ≤ sp + g := by
  simp [ecciStaffingOk] at h; omega

/-- Source: Portaria 156/2025 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Source: Portaria 156/2025 [corpo] art. 5
n.º 4 (vigor 1900-01-01). Daily cover by each ECCI from 8 to 20 h; ULS-wide night roster from 20 to 8 h. -/
def dayCover (h : Nat) : Bool := decide (8 ≤ h ∧ h < 20)
def nightCover (h : Nat) : Bool := decide (20 ≤ h ∨ h < 8)

/-- Day cover and night roster together cover every hour of the day exactly once. -/
theorem cover_partition : ∀ h, h < 24 → (dayCover h != nightCover h) = true := by decide

/-- Source: Portaria 156/2025 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Monthly performance compensation tied to
the IDE (art. 10, quadro I: input `computed`), capped at 900 € (cents). -/
def performanceCompensation (computed : Cents) : Cents := max 0 (min computed 90000)

theorem compensation_le_cap (c : Cents) : performanceCompensation c ≤ 90000 := by
  unfold performanceCompensation; unfold Cents at *; omega

end Law.Acts.Varios.P1988
