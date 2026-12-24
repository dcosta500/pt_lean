import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 2/2020 (Orçamento do Estado para 2020), arts. 258 to 309-A: health, transport, environment and agriculture measures

## Articles formalized (Lei 2/2020 [decreto])
* art. 258 n.º 2 (99 % coverage trigger), 260 n.º 1 and 3 (60 days), 261 (first semester 2020), 262 n.º 1 and 3 (90 days,
  priority hiring), 262-A n.º 1 (1 September 2020), 262-B (COVID as occupational disease), 263 n.º 3 and 4 (LNM:
  180 days, LMPQF regime until organs are installed), 266 n.º 2 (100 % insulin-pump subsidy), 268 (30 % generics quota),
  277 and 278 (local authorities pay 31.22 % of the SNS per-capita cost per worker, retention by DGAL),
  284 n.º 2 (at least EUR 250 000), 286 (AML: EUR 31 225 005, sequential deduction, duodécimos by the 15th),
  289 (PROTransP: EUR 15 000 000 cap, 30-day despacho), 294 (asbestos: 30-day notification, 100/80/70 %),
  295 n.º 2 (EUR 32 000 000 cap), 296 n.º 1 (study by end 2020), 300 n.º 3 (bicycle: 10 %, EUR 100),
  302 (EUR 10 000 000 consignation), 303 (EUR 0,06 per litre, up to 2000 litres), 304 (retired workers: pension plus up to
  75 %), 305 (180 days), 306 (30-day regulation, gasoline discount), 309-A n.º 2 (20 % / 10 % of electricity bill).

## Modelling choices and readings
* Money is `Cents`; percentages are plain `Nat` percent, except the 31,22 % of arts. 277/278 which is a `Rate`
  (milli-percent, 31 220). Rounding is always down to the cent.
* "No prazo de N dias" without a stated trigger (arts. 260, 262, 263 n.º 3, 305) and "após a entrada em vigor" (art. 306)
  are read as counted from the entry into force of the law, which is a parameter. Deadlines "até 1 de setembro", "até ao
  final de 2020", "até 30 dias" are inclusive. The ends of arts. 260, 262, 263 n.º 3, 286 n.º 7, 289
  n.º 3, 305 and 306 n.º 2 pass from a Sunday or a holiday to the next working day (Código Civil,
  art. 279 e), `passaFim`).
* Art. 294 n.º 3: the 30 days belong to an administrative procedure: working days (Código
  do Procedimento Administrativo, art. 87, `cpaEnd`). The other reading: consecutive days.
* Art. 262 n.º 3: "acréscimo efetivo e significativo" is two conditions: entries strictly above exits, and a judgment
  `significant` (input). The increase is read as a condition of the priority. The other reading:
  hiring to avoid a rupture is always a priority, and the increase is a duty ("devendo ficar
  salvaguardado").
* Art. 266 n.º 2: "quando elegíveis" is an input for the second group; "elegíveis para tratamento" an input for the first.
* Art. 268: the target of 30 % in value is read as reached when the generics' value is at least 30 % of the total.
* Arts. 277/278: the retention is limited by the amount of art. 39.º Lei 73/2013 (input); the debt not retained is carried
  to the next retention. Per-capita cost (INE) and the worker count (SIIAL, 1 January 2020) are inputs.
* Art. 286 n.º 3: the amount each municipality owes (n.º 5) is not in the DB text ("ver documento original"), so it is an input.
  Deductions are taken source by source in the order a) to e) until the need is exhausted. N.º 7: monthly transfers are
  one twelfth each, made on or before day 15.
* Art. 294 n.º 5: percentages are maxima ("até"); the part not granted as non-repayable is reimbursable (n.º 6).
* Art. 304: the maximum total is the pension plus 75 % of the remuneration of the category at retirement.
* Art. 309-A n.º 2: a farm with at most 50 ha is a), one with more than 50 ha is b); likewise 80 cabeças normais for
  agropecuary farms; cooperatives and producer organisations are always b).

## Findings
None.

## Left out
Programmatic aims (art. 258 n.º 1, 266 n.º 1 and 3, 284 n.º 1, 296 n.º 2), the municipal table of art. 286 n.º 5 (data-gap),
art. 263 n.º 1 and 2 (creation and mission of the LNM), art. 289 n.º 2 and 4, art. 294 n.º 1, 4, 7 to 9, art. 295 n.º 1,
art. 300 n.º 1 and 2, art. 262 n.º 2, 4 and 5, art. 262-A n.º 2 (cross-reference), art. 262-B n.º 2.
-/

namespace Law.Acts.Lei_2_2020.P017
open Law
open Law.Prazos (calendario cpaEnd passaFim)

/-- Percentage of an amount, rounded down to the cent. -/
def pct (x : Cents) (p : Nat) : Cents := x * p / 100

/-! ## Art. 258 -/
namespace Art258

/-- Source: Lei 2/2020 [decreto] art. 258 n.º 2 (vigor 1900-01-01). The review of the list size per family doctor starts when total coverage is at least 99 % (coverage in milli-percent). -/
def reviewStarts (coverage : Rate) : Bool := decide (99000 ≤ coverage)

end Art258

/-! ## Art. 260 -/
namespace Art260

/-- Source: Lei 2/2020 [decreto] art. 260 n.º 1 (vigor 1900-01-01). The identification of needs is due within 60 days (from entry into force). -/
def identificationDeadline (entryIntoForce : Date) : Date := passaFim (entryIntoForce.addDays 60)

/-- The law is in force from 1 April 2020: the 60 days end on Sunday, 31 May. -/
example : identificationDeadline ⟨2020, 4, 1⟩ = ⟨2020, 6, 1⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 260 n.º 1 (vigor 1900-01-01). Whether the identification was made in time. -/
def identifiedInTime (entryIntoForce done : Date) : Bool := decide (done ≤ identificationDeadline entryIntoForce)

/-- Source: Lei 2/2020 [decreto] art. 260 n.º 3 (vigor 1900-01-01). Hiring procedures are opened after the identification of needs. -/
def hiringAfterIdentification (identified opened : Date) : Bool := decide (identified ≤ opened)

end Art260

/-! ## Art. 261 -/
namespace Art261

/-- Source: Lei 2/2020 [decreto] art. 261 (vigor 1900-01-01). The identification of public-health needs falls in the first semester of 2020 (up to 30 June). -/
def identifiedInTime (done : Date) : Bool := decide ((⟨2020, 1, 1⟩ : Date) ≤ done) && decide (done ≤ (⟨2020, 6, 30⟩ : Date))

/-- Source: Lei 2/2020 [decreto] art. 261 (vigor 1900-01-01). The plan must satisfy the needs by 2021. -/
def planHorizonOk (satisfiedByYear : Nat) : Bool := decide (satisfiedByYear ≤ 2021)

end Art261

/-! ## Art. 262 -/
namespace Art262

/-- Source: Lei 2/2020 [decreto] art. 262 n.º 1 (vigor 1900-01-01). The identification of SNS staffing needs is due within 90 days (from entry into force). -/
def identificationDeadline (entryIntoForce : Date) : Date := passaFim (entryIntoForce.addDays 90)

/-- Source: Lei 2/2020 [decreto] art. 262 n.º 1 (vigor 1900-01-01). Whether the identification was made in time. -/
def identifiedInTime (entryIntoForce done : Date) : Bool := decide (done ≤ identificationDeadline entryIntoForce)

/-- Source: Lei 2/2020 [decreto] art. 262 n.º 3 (vigor 1900-01-01). The safeguard: entries exceed exits and the increase is effective and significant (judgment input). -/
def safeguarded (exits entries : Nat) (significant : Bool) : Bool := decide (exits < entries) && significant

/-- Source: Lei 2/2020 [decreto] art. 262 n.º 3 (vigor 1900-01-01). A replacement or hiring is a priority when it avoids a service rupture, with the safeguard of exits against entries. -/
def priority (avoidsServiceRupture : Bool) (exits entries : Nat) (significant : Bool) : Bool :=
  avoidsServiceRupture && safeguarded exits entries significant

end Art262

/-! ## Art. 262-A -/
namespace Art262A

/-- Source: Lei 2/2020 [decreto] art. 262-A n.º 1 (vigor 2020-07-25). Hiring procedures for the SNS must start by 1 September 2020. -/
def startedInTime (started : Date) : Bool := decide (started ≤ (⟨2020, 9, 1⟩ : Date))

end Art262A

/-! ## Art. 262-B -/
namespace Art262B

/-- Source: Lei 2/2020 [decreto] art. 262-B n.º 1 (vigor 2020-07-25). Health-sector workers need not prove that COVID-19 is a direct consequence of the activity and not normal wear (art. 94 n.º 2 Lei 98/2009). -/
def proofDispensed (healthSectorWorker covid19 : Bool) : Bool := healthSectorWorker && covid19

/-- Source: Lei 2/2020 [decreto] art. 262-B n.º 3 (vigor 2020-07-25). Pay for absences due to occupational disease is 100 % of the retribution (employees under the Código do Trabalho are treated like public-function employees). -/
def absencePay (retributionPerDay : Cents) (daysAbsent : Nat) : Cents := pct (retributionPerDay * daysAbsent) 100

/-- Source: Lei 2/2020 [decreto] art. 262-B n.º 3 (vigor 2020-07-25). Absence pay under the full-retribution rule equals the retribution of the days absent. -/
theorem absencePay_full (r : Cents) (n : Nat) : absencePay r n = r * n := by
  unfold absencePay pct
  exact Int.mul_ediv_cancel _ (by decide)

end Art262B

/-! ## Art. 263 -/
namespace Art263

/-- Source: Lei 2/2020 [decreto] art. 263 n.º 3 (vigor 1900-01-01). The decree-law on the LNM is due within 180 days after entry into force. -/
def decreeLawDeadline (entryIntoForce : Date) : Date := passaFim (entryIntoForce.addDays 180)

/-- Source: Lei 2/2020 [decreto] art. 263 n.º 3 (vigor 1900-01-01). Whether the decree-law was made in time. -/
def decreeLawInTime (entryIntoForce made : Date) : Bool := decide (made ≤ decreeLawDeadline entryIntoForce)

/-- Source: Lei 2/2020 [decreto] art. 263 n.º 4 (vigor 1900-01-01). Until the LNM organs are installed, the LMPQF rules and its directing staff remain in force. -/
def lmpqfRegimeApplies (lnmOrgansInstalled : Bool) : Bool := !lnmOrgansInstalled

end Art263

/-! ## Art. 266 -/
namespace Art266

/-- Source: Lei 2/2020 [decreto] art. 266 n.º 2 (vigor 1900-01-01). 100 % coverage of the SPCI for eligible users registered in the DGS platform aged 18 or less, and for eligible pregnant or pre-conception women with type 1 diabetes. -/
def fullCoverage (eligibleForTreatment registeredInPlatform : Bool) (age : Nat)
    (type1Woman pregnantOrPreconception eligibleWoman : Bool) : Bool :=
  (eligibleForTreatment && registeredInPlatform && decide (age ≤ 18)) ||
  (type1Woman && pregnantOrPreconception && eligibleWoman)

/-- Source: Lei 2/2020 [decreto] art. 266 n.º 2 (vigor 1900-01-01). Subsidy rate in percent. -/
def subsidyPct (covered : Bool) : Nat := if covered then 100 else 0

/-- Age 18 is covered and 19 is not, for a registered eligible user (the extension to adults in n.º 3 is only a goal). -/
theorem age_cliff : fullCoverage true true 18 false false false = true ∧ fullCoverage true true 19 false false false = false := by
  decide

end Art266

/-! ## Art. 268 -/
namespace Art268

/-- Source: Lei 2/2020 [decreto] art. 268 (vigor 1900-01-01). The generics' share of 30 % in value is reached when generics value times 100 is at least 30 times the total value. -/
def targetReached (genericsValue totalValue : Cents) : Bool := decide (30 * totalValue ≤ 100 * genericsValue)

end Art268

/-! ## Art. 277 -/
namespace Art277

/-- Source: Lei 2/2020 [decreto] art. 277 n.º 2 (vigor 1900-01-01). Amount payable to ACSS: workers registered in SIIAL on 1 January 2020 times 31,22 % of the INE per-capita SNS cost (rounded down to the cent). -/
def amountDue (workers : Nat) (perCapitaCost : Cents) : Cents := (workers * perCapitaCost * 31220) / 100000

/-- Source: Lei 2/2020 [decreto] art. 277 n.º 3 (vigor 1900-01-01). Amount retained by DGAL from the State Budget transfers: the debt up to the art. 39 Lei 73/2013 limit. -/
def retained (due limit : Cents) : Cents := min due limit

/-- Source: Lei 2/2020 [decreto] art. 277 n.º 3 (vigor 1900-01-01). Debt left over, settled in the following retentions. -/
def carriedOver (due limit : Cents) : Cents := due - retained due limit

theorem retained_le_limit (due limit : Int) : retained due limit ≤ limit := by
  unfold retained; exact Int.min_le_right _ _

theorem retained_add_carried (due limit : Int) : retained due limit + carriedOver due limit = due := by
  unfold carriedOver
  have h : ∀ a b : Int, a + (b - a) = b := by intro a b; omega
  exact h _ _

end Art277

/-! ## Art. 278 -/
namespace Art278

/-- Source: Lei 2/2020 [decreto] art. 278 n.º 2 (vigor 1900-01-01). Amount payable to the regional health service of Madeira or the Azores: workers in SIIAL on 1 January 2020 times 31,22 % of the INE per-capita SNS cost (rounded down to the cent). -/
def amountDue (workers : Nat) (perCapitaCost : Cents) : Cents := (workers * perCapitaCost * 31220) / 100000

/-- Source: Lei 2/2020 [decreto] art. 278 n.º 3 (vigor 1900-01-01). Amount retained by DGAL, up to the art. 39 Lei 73/2013 limit, and credited to the regional service. -/
def retained (due limit : Cents) : Cents := min due limit

/-- Source: Lei 2/2020 [decreto] art. 278 n.º 3 (vigor 1900-01-01). Debt left over, settled in the following retentions. -/
def carriedOver (due limit : Cents) : Cents := due - retained due limit

/-- The regional rule gives the same amount as the national rule of art. 277 (same percentage and base). -/
theorem same_as_277 (w : Nat) (c : Cents) : amountDue w c = Art277.amountDue w c := rfl

end Art278

/-! ## Art. 284 -/
namespace Art284

/-- Source: Lei 2/2020 [decreto] art. 284 n.º 2 (vigor 1900-01-01). The contest funding is at least EUR 250 000 (25 000 000 cents) and goes to public transport entities with exclusively public capital. -/
def fundingOk (amount : Cents) (exclusivelyPublicCapital : Bool) : Bool := decide (25000000 ≤ amount) && exclusivelyPublicCapital

end Art284

/-! ## Art. 286 -/
namespace Art286

/-- Source: Lei 2/2020 [decreto] art. 286 n.º 2 (vigor 1900-01-01). Total transfers to AML in 2020: EUR 31 225 005. -/
def totalTransfer : Cents := 3122500500

/-- Source: Lei 2/2020 [decreto] art. 286 n.º 3 (vigor 1900-01-01). For one municipality: deductions taken in the order FEF, IRS, IVA, IRC derrama, IMI, each until the need is exhausted. -/
def sequentialDeduct : Int → List Int → List Int
  | _, [] => []
  | need, s :: rest =>
    let t := min (max need 0) s
    t :: sequentialDeduct (need - t) rest

theorem deduct_sum_le (need : Int) (ss : List Int) : (sequentialDeduct need ss).sum ≤ max need 0 := by
  induction ss generalizing need with
  | nil => simp [sequentialDeduct]; omega
  | cons s rest ih =>
    have := ih (need - min (max need 0) s)
    simp only [sequentialDeduct, List.sum_cons]
    omega

theorem sum_nonneg : ∀ ss : List Int, (∀ x ∈ ss, 0 ≤ x) → 0 ≤ ss.sum
  | [], _ => by simp
  | y :: ys, h => by
    have h1 := h y (by simp)
    have h2 := sum_nonneg ys (fun x hx => h x (by simp [hx]))
    simp only [List.sum_cons]
    omega

/-- The deductions cover the need exactly whenever the sources suffice (non-negative sources). -/
theorem deduct_sum_eq (ss : List Int) (hs : ∀ x ∈ ss, 0 ≤ x) :
    ∀ need : Int, 0 ≤ need → need ≤ ss.sum → (sequentialDeduct need ss).sum = need := by
  induction ss with
  | nil => intro need h0 h1; simp [sequentialDeduct] at *; omega
  | cons s rest ih =>
    intro need h0 h1
    have hs0 : 0 ≤ s := hs s (by simp)
    have hr : ∀ x ∈ rest, 0 ≤ x := fun x hx => hs x (by simp [hx])
    simp only [List.sum_cons] at h1
    have hrest : 0 ≤ rest.sum := sum_nonneg rest hr
    have key := ih hr (need - min (max need 0) s) (by omega) (by omega)
    simp only [sequentialDeduct, List.sum_cons]
    omega

/-- Source: Lei 2/2020 [decreto] art. 286 n.º 7 (vigor 1900-01-01). The monthly duodécimo: one twelfth of the annual amount. -/
def duodecimo (annual : Cents) : Cents := annual / 12

/-- Source: Lei 2/2020 [decreto] art. 286 n.º 7 (vigor 1900-01-01). The transfer of month `m` of
2020 is made on or before day 15. -/
def transferInTime (m : Nat) (transferDate : Date) : Bool :=
  decide (transferDate ≤ passaFim ⟨2020, m, 15⟩)

/-- 15 August 2020 is a Saturday and a holiday. A transfer on 2 September is late for August. -/
example : [⟨2020, 8, 17⟩, ⟨2020, 8, 18⟩, ⟨2020, 9, 2⟩].map (transferInTime 8) =
    [true, false, false] := by
  decide +kernel

/-- The EUR 31 225 005 divide exactly into twelve duodécimos, so no remainder arises. -/
theorem twelve_duodecimos_exact : 12 * duodecimo totalTransfer = totalTransfer := by decide

end Art286

/-! ## Art. 289 -/
namespace Art289

/-- Source: Lei 2/2020 [decreto] art. 289 n.º 1 (vigor 1900-01-01). The annual value of PROTransP is at most EUR 15 000 000. -/
def withinCap (annualValue : Cents) : Bool := decide (annualValue ≤ 1500000000)

/-- Source: Lei 2/2020 [decreto] art. 289 n.º 3 (vigor 1900-01-01). The despacho with the rules is to be published within 30 days after publication of the law. -/
def despachoDeadline (publication : Date) : Date := passaFim (publication.addDays 30)

/-- Source: Lei 2/2020 [decreto] art. 289 n.º 3 (vigor 1900-01-01). Whether the despacho was published in time. -/
def despachoInTime (publication despachoDate : Date) : Bool := decide (despachoDate ≤ despachoDeadline publication)

end Art289

/-! ## Art. 294 -/
namespace Art294

/-- Priority class of an asbestos-removal intervention. -/
inductive Priority | p1 | p2 | p3
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 294 n.º 2 (vigor 1900-01-01). A public entity managing the building is eligible if the building is currently occupied and the intervention is asbestos removal; amount, own contribution and other funds are irrelevant. -/
def eligible (publicEntityManagingBuilding occupied asbestosRemoval : Bool) : Bool :=
  publicEntityManagingBuilding && occupied && asbestosRemoval

/-- Source: Lei 2/2020 [decreto] art. 294 n.º 3 (vigor 1900-01-01). The decision and amount are notified within 30 days of the application. -/
def notificationDeadline (applied : Date) : Date :=
  Date.ofDays (cpaEnd calendario false applied.toDays 30)

/-- Submitted on 1 June 2020: the 30th working day is 15 July. -/
example : notificationDeadline ⟨2020, 6, 1⟩ = ⟨2020, 7, 15⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 294 n.º 3 (vigor 1900-01-01). Whether the notification was in time. -/
def notifiedInTime (applied notified : Date) : Bool := decide (notified ≤ notificationDeadline applied)

/-- Source: Lei 2/2020 [decreto] art. 294 n.º 5 (vigor 1900-01-01). Maximum non-repayable share in percent: 100 / 80 / 70 for priority 1 / 2 / 3. -/
def maxGrantPct : Priority → Nat
  | .p1 => 100
  | .p2 => 80
  | .p3 => 70

/-- Source: Lei 2/2020 [decreto] art. 294 n.º 5 (vigor 1900-01-01). The non-repayable part is at most the share of the cost. -/
def grantOk (p : Priority) (cost grant : Cents) : Bool := decide (grant ≤ pct cost (maxGrantPct p))

/-- Source: Lei 2/2020 [decreto] art. 294 n.º 6 (vigor 1900-01-01). The financing not granted as non-repayable is reimbursable by the entity. -/
def reimbursable (financed grant : Cents) : Cents := financed - grant

theorem maxGrant_antitone : maxGrantPct .p3 ≤ maxGrantPct .p2 ∧ maxGrantPct .p2 ≤ maxGrantPct .p1 := by decide

end Art294

/-! ## Art. 295 -/
namespace Art295

/-- Source: Lei 2/2020 [decreto] art. 295 n.º 2 (vigor 1900-01-01). In 2020 the heating/road diesel harmonisation receipts are transferred to the Fundo Ambiental up to EUR 32 000 000. -/
def transfer (year : Nat) (collected : Cents) : Cents := if year = 2020 then min collected 3200000000 else 0

theorem transfer_le_cap (y : Nat) (c : Int) : transfer y c ≤ 3200000000 := by
  unfold transfer; split
  · exact Int.min_le_right _ _
  · decide

end Art295

/-! ## Art. 296 -/
namespace Art296

/-- Source: Lei 2/2020 [decreto] art. 296 n.º 1 (vigor 1900-01-01). The light-pollution study is presented to the Assembleia da República by the end of 2020. -/
def presentedInTime (presented : Date) : Bool := decide (presented ≤ (⟨2020, 12, 31⟩ : Date))

end Art296

/-! ## Art. 300 -/
namespace Art300

/-- Source: Lei 2/2020 [decreto] art. 300 n.º 3 (vigor 1900-01-01). Bicycle incentive: 10 % of the bicycle's value, at most EUR 100. -/
def bicycleIncentive (bicycleValue : Cents) : Cents := min (pct bicycleValue 10) 10000

/-- The incentive reaches the EUR 100 cap exactly from a bicycle value of EUR 1 000. -/
theorem cap_from_1000 : bicycleIncentive 100000 = 10000 ∧ bicycleIncentive 99999 < 10000 := by decide

end Art300

/-! ## Art. 302 -/
namespace Art302

/-- Source: Lei 2/2020 [decreto] art. 302 (vigor 1900-01-01). In 2020 the ISP receipts on coloured and marked diesel are consigned to the national counterpart of PDR 2020 and Mar 2020 up to EUR 10 000 000. -/
def consigned (year : Nat) (receipts : Cents) : Cents := if year = 2020 then min receipts 1000000000 else 0

theorem consigned_le_cap (y : Nat) (c : Int) : consigned y c ≤ 1000000000 := by
  unfold consigned; split
  · exact Int.min_le_right _ _
  · decide

end Art302

/-! ## Art. 303 -/
namespace Art303

/-- Source: Lei 2/2020 [decreto] art. 303 (vigor 1900-01-01). In 2020, qualifying small producers using coloured and marked diesel with annual consumption up to 2000 litres are entitled to the majoração. -/
def entitled (year : Nat) (qualifyingProducer usesColouredDiesel : Bool) (annualLitres : Nat) : Bool :=
  decide (year = 2020) && qualifyingProducer && usesColouredDiesel && decide (annualLitres ≤ 2000)

/-- Source: Lei 2/2020 [decreto] art. 303 (vigor 1900-01-01). The majoração is EUR 0,06 per litre (6 cents) on top of the reduced rate. -/
def majoracao (year : Nat) (qualifyingProducer usesColouredDiesel : Bool) (annualLitres : Nat) : Cents :=
  if entitled year qualifyingProducer usesColouredDiesel annualLitres then 6 * annualLitres else 0

/-- At most EUR 120 a year (2000 litres at 6 cents). -/
theorem majoracao_le (y : Nat) (q u : Bool) (l : Nat) : majoracao y q u l ≤ 12000 := by
  unfold majoracao
  split
  · rename_i h
    simp only [entitled, Bool.and_eq_true, decide_eq_true_eq] at h
    show (6 * (l : Int)) ≤ 12000
    omega
  · decide

end Art303

/-! ## Art. 304 -/
namespace Art304

/-- Source: Lei 2/2020 [decreto] art. 304 n.º 1 (vigor 1900-01-01). Retired workers with relevant
rolling-stock maintenance experience may work in public railway companies if the accumulation
request was made from 1 January 2020, or, by n.º 2, if they already work there and hand in a
declaration. The request is authorised under the decree-law on the execution of the budget. -/
def mayWork (retiredWithExperience publicRailwayCompany : Bool) (requestDate : Date)
    (alreadyWorking declaration : Bool) : Bool :=
  retiredWithExperience && publicRailwayCompany &&
    (decide ((⟨2020, 1, 1⟩ : Date) ≤ requestDate) || (alreadyWorking && declaration))

/-- A request of 1 July 2019: only with a declaration, by who already works there. -/
example : [true, false].map (mayWork true true ⟨2019, 7, 1⟩ true) = [true, false] := by decide

/-- Source: Lei 2/2020 [decreto] art. 304 n.º 1 (vigor 1900-01-01). Maximum total income: the pension plus up to 75 % of the remuneration of the category held at retirement. -/
def maxTotal (pension remuneration : Cents) : Cents := pension + pct remuneration 75

/-- Source: Lei 2/2020 [decreto] art. 304 n.º 2 (vigor 1900-01-01). Effects of the regime start on the first day of the month following entry into force. -/
def effectDate (entryIntoForce : Date) : Date :=
  if entryIntoForce.m = 12 then ⟨entryIntoForce.y + 1, 1, 1⟩ else ⟨entryIntoForce.y, entryIntoForce.m + 1, 1⟩

end Art304

/-! ## Art. 305 -/
namespace Art305

/-- Source: Lei 2/2020 [decreto] art. 305 (vigor 1900-01-01). The measures of «Trabalhar no Interior» are developed within 180 days. -/
def deadline (entryIntoForce : Date) : Date := passaFim (entryIntoForce.addDays 180)

/-- Source: Lei 2/2020 [decreto] art. 305 (vigor 1900-01-01). Whether the measures were developed in time. -/
def inTime (entryIntoForce done : Date) : Bool := decide (done ≤ deadline entryIntoForce)

end Art305

/-! ## Art. 306 -/
namespace Art306

/-- Source: Lei 2/2020 [decreto] art. 306 n.º 1 (vigor 1900-01-01). In 2020 the small-fishing subsidy is a discount per litre of petrol equal to the rate reduction applicable to fishing diesel (normal rate minus reduced rate under art. 93 n.º 3 b) CIEC). -/
def discountPerLitre (dieselNormalRate dieselReducedRate : Cents) : Cents := dieselNormalRate - dieselReducedRate

/-- Source: Lei 2/2020 [decreto] art. 306 n.º 2 (vigor 1900-01-01). The portaria is due within 30 days after entry into force. -/
def regulationDeadline (entryIntoForce : Date) : Date := passaFim (entryIntoForce.addDays 30)

/-- From 1 April 2020 the 30 days end on a holiday, Friday, 1 May. -/
example : regulationDeadline ⟨2020, 4, 1⟩ = ⟨2020, 5, 2⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 306 n.º 2 (vigor 1900-01-01). Whether the regulation was made in time. -/
def regulatedInTime (entryIntoForce made : Date) : Bool := decide (made ≤ regulationDeadline entryIntoForce)

end Art306

/-! ## Art. 309-A -/
namespace Art309A

/-- Kind of beneficiary of the electricity support. -/
inductive Holding
  /-- area in hundredths of a hectare -/
  | agriculturalFarm (centihectares : Nat)
  /-- herd in hundredths of a cabeça normal -/
  | livestockFarm (centesimosCabecaNormal : Nat)
  | cooperativeOrOrganisation
  deriving DecidableEq, Repr

/-- Source: Lei 2/2020 [decreto] art. 309-A n.º 2 (vigor 2020-07-25). Support rate: 20 % for farms up to 50 ha or livestock farms up to 80 cabeças normais; 10 % above those limits and for cooperatives and producer organisations. -/
def supportPct : Holding → Nat
  | .agriculturalFarm ha => if ha ≤ 5000 then 20 else 10
  | .livestockFarm cn => if cn ≤ 8000 then 20 else 10
  | .cooperativeOrOrganisation => 10

/-- Source: Lei 2/2020 [decreto] art. 309-A n.º 2 (vigor 2020-07-25). Support in cents on the electricity invoice. -/
def support (h : Holding) (invoice : Cents) : Cents := pct invoice (supportPct h)

/-- The thresholds are inclusive for the 20 % band: 50 ha pays 20 %, 50.5 ha pays 10 %; 80 cabeças
20 %, 80.5 10 %. -/
theorem boundaries :
    supportPct (.agriculturalFarm 5000) = 20 ∧ supportPct (.agriculturalFarm 5050) = 10 ∧
    supportPct (.livestockFarm 8000) = 20 ∧ supportPct (.livestockFarm 8050) = 10 := by decide

end Art309A

end Law.Acts.Lei_2_2020.P017
