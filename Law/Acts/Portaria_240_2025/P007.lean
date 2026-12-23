import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 240/2025 — PEPAC support for restoring agricultural productive potential after
# natural catastrophes / adverse climatic events, batch 007

## Articles formalized (all [decreto])
3 (definitions: > 30 % destruction, potencial produtivo = fixed tangible + biological assets,
continental exploração), 6 (eligibility of operations), 8 (non-repayable grant, forms, support
levels 100 / 80 / 50 %, proportional reduction against the budget, deduction of insurance
indemnities), 10 (parecer in 45 working days, decision in 60, communication in 5, non-approval for
missing documents), 11 (acceptance within 30 working days under penalty of caducidade), 12
(beneficiary obligations with periods: 3-year retention, 5-year sale/lease lock and title, 90-day
interruption, unit-cost evidence, revocation grounds), 13 (start / completion within 6 / 24 months),
15 (payment requests: advance ≤ 50 % with 100 % guarantee, ≥ 10 % per request, 90-day intercalar
and final deadlines, unit-cost exemptions, six months before PEPAC closure), 16 (payment parecer in
45 working days), 19 n.ºs 3–4 (declared vs validated > 10 %: proportional + additional reduction,
capped at full recovery).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); support amounts are exact in units of
  10⁻⁵ cent (`Law.scaled`), no rounding (the text gives none). Art. 8 n.º 5 and 19 n.º 3
  proportional amounts use integer (floor) division: a modelling choice.
* "Dias úteis" are counted with `Law.Prazos.cpaEnd C false` (business days of a calendar `C`,
  start day excluded, end on a closed day moved to the next open day); "dias seguidos" are
  continuous day numbers (`Date.toDays`); months / years with `Law.Prazos.addMonths` (years = 12
  months). This counting regime is a reading: the portaria itself states none.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* Art. 8 n.º 4: a) applies to the *whole* expense when it is ≤ 10 000 €, and is read as taking
  precedence over b) for an insured beneficiary with expense ≤ 10 000 € (c) excludes "as alíneas
  anteriores", b) is silent). The three alíneas apply the rate to the «despesa total elegível»,
  which excludes a calculation by tranches (first 10 000 € at 100 %); `trancheSupport` encodes that
  calculation only for comparison.
* Art. 8 n.º 6: reading R1 (literal "Do apoio a conceder são deduzidos") deducts the indemnity from
  the support (`netSupportR1`); reading R3 deducts it from the eligible expense before applying the
  level (`netSupportR3`).
* Art. 19 n.º 3: "diferença … superior a 10 %" does not say 10 % of what: validated-base and
  declared-base readings are both encoded. The support base is the support on the validated amount
  (= reduction "na mesma proporção"); the additional reduction is the difference amount itself;
  n.º 4 caps the total reduction at the full support (payment ≥ 0).
* Judgment calls (recognition despacho, CCDR confirmation, objectives of art. 2, "motivo
  justificado", "casos excecionais", authorisations, revocation being "suscetível") are Bool /
  Option inputs. "Suscetível de determinar a revogação" is a *ground*, not automatic revocation.

## FINDINGS
* `franchise_unsupported_R1`, `franchise_supported_R3`: art. 8 n.º 6 deducts insurance indemnities
  "do apoio" yet says "sendo apoiado o valor corresponde à franquia". Under the literal reading R1 an
  insured farmer whose insurer pays more than the 80 % grant gets nothing, so the franchise is not
  supported (20 000 € loss, 2 000 € franchise, 18 000 € indemnity → 0). Under R3 (deduct from the
  expense) the franchise ≤ 10 000 € is supported in full. Depends on R1 being the reading.

## Notes (not findings)
* `level_cliff`, `level_cliff_size`: by art. 8 n.º 4 a) the support is «100 % da despesa total
  elegível quando igual ou inferior a 10 000 €», and above that b) and c) give 80 % or 50 % of the
  «despesa total elegível». Every uninsured expense in (10 000 €, 20 000 €) and every insured one in
  (10 000 €, 12 500 €) gets less than an expense of exactly 10 000 €. This is not a finding: the
  break comes from an express condition of the support in Portaria 240/2025. A calculation by
  tranches has no break (`tranche_mono`), but the text excludes it.
* Art. 3 a) and art. 6 n.º 1 b) use the same "> 30 %" threshold; for a "catástrofe natural" (3 b),
  no threshold) the 30 % still binds through 6 n.º 1 b).
* `at_most_ten_requests`: with art. 15 n.º 6 (≥ 10 % each), at most 10 payment requests fit in the
  approved public expenditure; a remainder < 10 % cannot be claimed in a separate request.
* Art. 12 n.º 6 and art. 15 n.º 8 attach two consequences to a late final request (revocation
  ground for the approval, indeferimento of the request): cumulative, not contradictory.
* Art. 15 n.ºs 11–13 are revoked.
* `readings19_differ`: the declared-base reading of art. 19 n.º 3 triggers strictly less often.

## Left out
Art. 6 n.º 2, art. 8 n.ºs 1–3, art. 10 n.ºs 1, 4, 5, art. 16 n.ºs 3–5, art. 19 n.ºs 1–2:
organisational or references (despacho contents, DL 12/2023, Reg. (UE) 2021/2116, anexo ii).
-/

namespace Law.Acts.Portaria_240_2025.P007
open Law Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Damage to an exploração, by asset class. -/
structure Damage where
  fixedAssets : Cents   -- ativos fixos tangíveis
  biological  : Cents   -- ativos biológicos
  other       : Cents   -- anything outside the potencial produtivo
  deriving Repr

/-- Source: Portaria 240/2025 [decreto] art. 3 d) (vigor 1900-01-01). Potencial produtivo = ativos
fixos tangíveis + ativos biológicos; only that damage counts (also art. 6 n.º 1 c)). -/
def potentialDamage (d : Damage) : Cents := d.fixedAssets + d.biological

/-- Source: Portaria 240/2025 [decreto] art. 3 a) (vigor 1900-01-01). "destruam mais de 30 % do
potencial produtivo": destroyed / potential > 30 %. -/
def destroysOver30 (destroyed potential : Cents) : Bool :=
  decide (30000 * potential < 100000 * destroyed)

/-- Source: Portaria 240/2025 [decreto] art. 3 a) (vigor 1900-01-01). Adverse climatic event
equated to a natural catastrophe: unfavourable weather (geada, tempestades, granizo, … — the list is
illustrative, so a Bool input) destroying > 30 % of the productive potential. -/
def adverseClimatic (unfavourableWeather : Bool) (destroyed potential : Cents) : Bool :=
  unfavourableWeather && destroysOver30 destroyed potential

/-- Source: Portaria 240/2025 [decreto] art. 3 b) (vigor 1900-01-01). Natural catastrophe: natural
(biotic or abiotic) event, seriously disrupting production, causing important losses (judgments). -/
def naturalCatastrophe (naturalEvent seriouslyDisrupts importantLosses : Bool) : Bool :=
  naturalEvent && seriouslyDisrupts && importantLosses

/-! ## Art. 6 — eligibility of operations -/

structure Operation where
  meetsObjectivesArt2 : Bool
  continental         : Bool   -- art. 3 c): exploração in the continental territory
  zoneRecognised      : Bool   -- n.º 1 a): despacho recognising the event and the zone
  damage              : Damage
  potentialValue      : Cents  -- value of the exploração's potencial produtivo
  ccdrConfirmed       : Bool   -- n.º 1 b): CCDR confirmation (visit or teledeteção)

/-- Source: Portaria 240/2025 [decreto] art. 6 n.º 1 a)–c) (vigor 1900-01-01). Recognised zone,
damage to fixed tangible + biological assets > 30 % of the potential, confirmed by the CCDR.
Also art. 3 c) (continental exploração). -/
def eligibleOperation (o : Operation) : Bool :=
  o.meetsObjectivesArt2 && o.continental && o.zoneRecognised &&
  destroysOver30 (potentialDamage o.damage) o.potentialValue && o.ccdrConfirmed

/-- Damage outside the potencial produtivo never makes an operation eligible. -/
theorem other_damage_irrelevant (o : Operation) (x : Cents) :
    eligibleOperation { o with damage := { o.damage with other := x } } = eligibleOperation o := rfl

/-! ## Art. 8 — form, level and limits -/

/-- Source: Portaria 240/2025 [decreto] art. 8 n.º 2 a)–b) (vigor 1900-01-01). Forms of support
(chosen by the despacho, n.º 3); always a non-repayable grant (n.º 1). -/
inductive Form | reimbursement | unitCosts
  deriving DecidableEq, Repr

/-- Source: Portaria 240/2025 [decreto] art. 8 n.º 4 a) (vigor 1900-01-01). 10 000 € threshold. -/
def smallExpense : Cents := 1000000

/-- Source: Portaria 240/2025 [decreto] art. 8 n.º 4 a)–c) (vigor 1900-01-01). 100 % if the total
eligible expense is ≤ 10 000 €; else 80 % with insurance under the Sistema de Seguros Agrícolas;
else 50 %. -/
def supportLevel (insured : Bool) (E : Cents) : Rate :=
  if E ≤ smallExpense then 100000 else if insured then 80000 else 50000

/-- Source: Portaria 240/2025 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Grant in 10⁻⁵ cent. -/
def grossSupport (insured : Bool) (E : Cents) : Int := scaled E (supportLevel insured E)

/-- Calculation by tranches: first 10 000 € at 100 %, rest at 80 / 50 %. Kept for comparison only:
art. 8 n.º 4 applies each rate to the «despesa total elegível», which excludes it. -/
def trancheSupport (insured : Bool) (E : Cents) : Int :=
  if E ≤ smallExpense then E * 100000
  else smallExpense * 100000 + (E - smallExpense) * (if insured then 80000 else 50000)

/-- Just above 10 000 € the grant falls below the grant for exactly 10 000 €, up to 20 000 €
(uninsured) / 12 500 € (insured). Not a finding, because the level by total expense is an express
condition of art. 8 n.º 4. -/
theorem level_cliff (insured : Bool) (E : Cents) (h1 : smallExpense < E)
    (h2 : E < (if insured then 1250000 else 2000000)) :
    grossSupport insured E < grossSupport insured smallExpense := by
  unfold grossSupport supportLevel scaled smallExpense at *
  unfold Cents Rate at *
  have hn : ¬ E ≤ 1000000 := by omega
  rw [if_neg hn]
  cases insured <;> simp only [↓reduceIte, Bool.false_eq_true, Int.le_refl] at h2 ⊢ <;> omega

/-- Size of the drop one cent above the threshold: ≈ 5 000 € uninsured, ≈ 2 000 € insured
(in 10⁻⁵ cent). -/
theorem level_cliff_size :
    grossSupport false smallExpense - grossSupport false (smallExpense + 1) = 49999950000 ∧
    grossSupport true smallExpense - grossSupport true (smallExpense + 1) = 19999920000 := by
  decide

/-- The calculation by tranches, which art. 8 n.º 4 excludes, is monotone. -/
theorem tranche_mono (insured : Bool) (E E' : Cents) (h : E ≤ E') :
    trancheSupport insured E ≤ trancheSupport insured E' := by
  unfold Cents at *
  cases insured <;> simp only [trancheSupport, smallExpense, ↓reduceIte, Bool.false_eq_true] <;>
    split <;> split <;> (unfold Cents at *; omega)

/-- Source: Portaria 240/2025 [decreto] art. 8 n.º 5 (vigor 1900-01-01). If eligible applications
exceed the budget of the despacho, each amount is reduced proportionally (floor division). -/
def proportionalAmount (amount total budget : Cents) : Cents :=
  if total ≤ budget then amount else amount * budget / total

/-- Source: Portaria 240/2025 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Reading R1: insurance /
risk-management indemnities (cents) are deducted from the grant (10⁻⁵ cent), never below 0. -/
def netSupportR1 (insured : Bool) (E indemnity : Cents) : Int :=
  max 0 (grossSupport insured E - indemnity * 100000)

/-- Source: Portaria 240/2025 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Reading R3: the indemnity
is deducted from the eligible expense before the level of n.º 4 is applied. -/
def netSupportR3 (insured : Bool) (E indemnity : Cents) : Int :=
  grossSupport insured (max 0 (E - indemnity))

/-- FINDING (R1): 20 000 € loss, 2 000 € franchise, insurer pays 18 000 €: nothing is supported,
although n.º 6 says the franchise is. -/
theorem franchise_unsupported_R1 :
    netSupportR1 true 2000000 1800000 = 0 ∧ (2000000 - 1800000 : Cents) = 200000 := by decide

/-- Under R3 an uncovered remainder (the franchise) of at most 10 000 € is supported in full. -/
theorem franchise_supported_R3 (insured : Bool) (E I : Cents) (hI : I ≤ E)
    (hf : E - I ≤ smallExpense) : netSupportR3 insured E I = (E - I) * 100000 := by
  unfold Cents at *
  have h0 : max 0 (E - I) = E - I := Int.max_eq_right (by omega)
  simp only [smallExpense] at hf
  simp [netSupportR3, grossSupport, supportLevel, scaled, smallExpense, h0, hf]

/-! ## Art. 10 — analysis and decision of applications -/

/-- Source: Portaria 240/2025 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Parecer within 45
working days of the application deadline. -/
def opinionDeadline (C : Cal) (applicationDeadline : Nat) : Nat := cpaEnd C false applicationDeadline 45

/-- Source: Portaria 240/2025 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Decision within 60
working days of the application deadline (after hearing the comissão de gestão and, n.º 5, the
candidates); communication within 5 working days of the decision. -/
def decisionDeadline (C : Cal) (applicationDeadline : Nat) : Nat := cpaEnd C false applicationDeadline 60
def communicationDeadline (C : Cal) (decisionDay : Nat) : Nat := cpaEnd C false decisionDay 5

/-- Source: Portaria 240/2025 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Failure to deliver
requested documents / no answer is a ground for non-approval. -/
def nonApprovalGround (requested answered : Bool) : Bool := requested && !answered

/-- The parecer deadline never falls after the decision deadline, for every calendar. -/
theorem opinion_le_decision (C : Cal) (s : Nat) : opinionDeadline C s ≤ decisionDeadline C s := by
  simp only [opinionDeadline, decisionDeadline, cpaEnd, Bool.false_eq_true, if_false]
  exact roll_mono _ (addC_mono_k _ _ (by decide))

/-! ## Art. 11 — termo de aceitação -/

/-- Source: Portaria 240/2025 [decreto] art. 11 n.º 2 (vigor 1900-01-01). 30 working days from the
notification that the termo is available. -/
def acceptanceDeadline (C : Cal) (notification : Nat) : Nat := cpaEnd C false notification 30

/-- Source: Portaria 240/2025 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The approval lapses if
the termo is not submitted in time, unless a justified reason not attributable to the beneficiary
is accepted by the autoridade de gestão. -/
def approvalLapses (C : Cal) (notification : Nat) (submitted : Option Nat)
    (justifiedAccepted : Bool) : Bool :=
  let inTime := match submitted with
    | some d => decide (d ≤ acceptanceDeadline C notification)
    | none => false
  !inTime && !justifiedAccepted

/-! ## Art. 13 — execution periods -/

/-- Source: Portaria 240/2025 [decreto] art. 13 n.ºs 1–2 (vigor 1900-01-01). Start within 6 months
of the authenticated submission of the termo (unless the aviso says otherwise); an authorised
extension (n.º 2) replaces it. -/
def startDeadline (acceptance : Date) (avisoMonths : Option Nat) (extension : Option Date) : Date :=
  extension.getD (addMonths acceptance (avisoMonths.getD 6))

/-- Source: Portaria 240/2025 [decreto] art. 13 n.ºs 1–2 (vigor 1900-01-01). Completion (physical
and financial) within 24 months of the termo submission, same overrides. -/
def completionDeadline (acceptance : Date) (avisoMonths : Option Nat) (extension : Option Date) : Date :=
  extension.getD (addMonths acceptance (avisoMonths.getD 24))

/-! ## Art. 12 — obligations with periods -/

/-- Source: Portaria 240/2025 [decreto] art. 12 n.º 1 d) (vigor 2026-09-09). Keep documents three
years from closure (of the operation, or Commission acceptance of the PEPAC closure), or longer if
national law sets a longer period. -/
def retentionEnd (closure : Date) (nationalEnd : Option Date) : Date :=
  let base := addMonths closure 36
  match nationalEnd with
  | some n => if base < n then n else base
  | none => base

/-- Source: Portaria 240/2025 [decreto] art. 12 n.º 2 e), g) (vigor 2026-09-09). Five years from the
liquidation of the last payment: no lease / sale of co-financed assets without prior authorisation
(e); keep title to the parcels and the SIP registration (g). -/
def lockEnd (lastPayment : Date) : Date := addMonths lastPayment 60

def saleBreach (lastPayment saleDate : Date) (authorised : Bool) : Bool :=
  decide (saleDate < lockEnd lastPayment) && !authorised

def titleBreach (lastPayment lossDate : Date) : Bool := decide (lossDate < lockEnd lastPayment)

/-- Evidence for the start / non-interruption obligations (art. 12 n.º 2 a), f), n.º 5). -/
inductive Evidence | paymentRequest | advanceRequest | geoPhotoInTime | specificDocument
  deriving DecidableEq, Repr

/-- Source: Portaria 240/2025 [decreto] art. 12 n.º 2 a), f), n.º 5 (vigor 2026-09-09). A payment
request (never an advance request) proves start / non-interruption; for an operation entirely
under unit costs also a dated geo-referenced photo taken in time, or the document of a specific
normativo. -/
def evidenceCounts (unitCostsOnly : Bool) : Evidence → Bool
  | .paymentRequest => true
  | .advanceRequest => false
  | .geoPhotoInTime => unitCostsOnly
  | .specificDocument => unitCostsOnly

/-- Source: Portaria 240/2025 [decreto] art. 12 n.º 2 f), n.º 3 (vigor 2026-09-09). Execution must
not be interrupted for more than 90 consecutive days (days between two pieces of valid evidence),
unless the president authorised a longer period. -/
def interruptionBreach (prevEvidence nextEvidence : Nat) (extendedTo : Option Nat) : Bool :=
  decide (extendedTo.getD (prevEvidence + 90) < nextEvidence)

/-- Source: Portaria 240/2025 [decreto] art. 12 n.ºs 4, 6, 7 (vigor 2026-09-09). Grounds that may
(not must) lead to revocation of the approval: start not proven in time / interruption (n.º 4),
final payment request late under art. 15 n.º 8 without the n.º 9 extension (n.º 6), execution
periods of art. 13 missed (n.º 7). -/
def revocationGround (startNotProven interrupted finalRequestLate executionLate : Bool) : Bool :=
  startNotProven || interrupted || finalRequestLate || executionLate

/-! ## Art. 15 — payment requests -/

/-- Source: Portaria 240/2025 [decreto] art. 15 n.º 4 (vigor 2026-09-09). Advance ≤ 50 % of the
approved public expenditure, against a guarantee for 100 % of the advance. -/
def advanceOk (approvedPublic advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (100000 * advance ≤ 50000 * approvedPublic) && decide (advance ≤ guarantee)

/-- Source: Portaria 240/2025 [decreto] art. 15 n.º 5 (vigor 2026-09-09). Proportional
regularisation: each request offsets the advance in proportion to its share of the approved public
expenditure (reading; floor division). -/
def regularisation (advance request approvedPublic : Cents) : Cents :=
  if approvedPublic = 0 then 0 else advance * request / approvedPublic

/-- Source: Portaria 240/2025 [decreto] art. 15 n.º 6 (vigor 2026-09-09). Each payment request is
at least 10 % of the approved public expenditure. -/
def minShare (approvedPublic request : Cents) : Bool := decide (10000 * approvedPublic ≤ 100000 * request)

/-- Source: Portaria 240/2025 [decreto] art. 15 n.ºs 2, 3, 6, 7, 10 (vigor 2026-09-09). Admissible
request: expenses paid by transfer / debit / cheque shown on the specific account (n.ºs 2–3), ≥ 10 %
(n.º 6), intercalar requests within 90 consecutive days of the liquidation of the previous one
(n.º 7); none of these apply to projects approved exclusively with unit costs (n.º 10). -/
def requestAdmissible (unitCostsOnly paidByBankMeans : Bool) (approvedPublic request : Cents)
    (prevLiquidation : Option Nat) (submission : Nat) : Bool :=
  unitCostsOnly ||
  (paidByBankMeans && minShare approvedPublic request &&
    match prevLiquidation with
    | some l => decide (submission ≤ l + 90)
    | none => true)

/-- Source: Portaria 240/2025 [decreto] art. 15 n.ºs 8, 9 (vigor 2026-09-09). Final request within
90 consecutive days of completion, under penalty of indeferimento, unless IFAP extended it. -/
def finalRequestRejected (completion submission : Nat) (extendedTo : Option Nat) : Bool :=
  decide (extendedTo.getD (completion + 90) < submission)

/-- Source: Portaria 240/2025 [decreto] art. 15 n.º 14 (vigor 2026-09-09); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. In the PEPAC closure year the final request must be
submitted at least six months before the closure date. -/
def closureYearOk (submission closure : Date) : Bool := decide (submission ≤ mesesAntes closure 6)

/-- Last request on 31 March for a closure on 30 September: the last day was 30 March. -/
example : closureYearOk ⟨2030, 3, 31⟩ ⟨2030, 9, 30⟩ = false := by decide

theorem length_mul_le_sum (P : Int) : ∀ l : List Int, (∀ x ∈ l, P ≤ 10 * x) →
    (l.length : Int) * P ≤ 10 * l.sum
  | [], _ => by simp
  | x :: xs, h => by
    have hx := h x (by simp)
    have ih := length_mul_le_sum P xs (fun y hy => h y (by simp [hy]))
    have hc : ((xs.length + 1 : Nat) : Int) = (xs.length : Int) + 1 := by omega
    simp only [List.length_cons, List.sum_cons]
    rw [hc, Int.add_mul, Int.one_mul]
    omega

/-- With art. 15 n.º 6, at most 10 (non-unit-cost) payment requests fit in the approved public
expenditure. -/
theorem at_most_ten_requests (P : Cents) (l : List Cents) (hP : 0 < P)
    (hmin : ∀ x ∈ l, minShare P x = true) (hsum : l.sum ≤ P) : l.length ≤ 10 := by
  unfold Cents at *
  have h := length_mul_le_sum P l (fun x hx => by
    have := hmin x hx; simp only [minShare, decide_eq_true_eq] at this
    unfold Cents at *; omega)
  have h2 : (l.length : Int) * P ≤ 10 * P := by omega
  have h3 : (l.length : Int) ≤ 10 := by
    if hc : 10 < (l.length : Int) then
      have : (11 : Int) * P ≤ (l.length : Int) * P :=
        Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
      omega
    else omega
  omega

/-! ## Art. 16 — analysis of payment requests -/

/-- Source: Portaria 240/2025 [decreto] art. 16 n.ºs 1–2 (vigor 1900-01-01). Parecer within 45
working days of submission; missing complementary elements are a ground for non-approval
(`nonApprovalGround`). -/
def paymentOpinionDeadline (C : Cal) (submission : Nat) : Nat := cpaEnd C false submission 45

/-! ## Art. 19 — reductions -/

/-- Source: Portaria 240/2025 [decreto] art. 19 n.º 3 (vigor 1900-01-01). "diferença entre o
montante declarado e o montante validado superior a 10 %": reading V (10 % of the validated
amount) and reading D (10 % of the declared amount). -/
def triggeredV (declared validated : Cents) : Bool :=
  decide (10000 * validated < 100000 * (declared - validated))
def triggeredD (declared validated : Cents) : Bool :=
  decide (10000 * declared < 100000 * (declared - validated))

/-- Source: Portaria 240/2025 [decreto] art. 19 n.ºs 3–4 (vigor 1900-01-01). `s` = support on the
declared amount. The support is reduced in the same proportion (support on the validated amount)
and, when triggered, additionally by the difference; the reductions never exceed full recovery. -/
def paidAfterReduction (s declared validated : Cents) (triggered : Bool) : Cents :=
  let prop := if declared = 0 then s else s * validated / declared
  if triggered then max 0 (prop - (declared - validated)) else prop

/-- The two readings of "superior a 10 %": D implies V, and V is strictly wider. -/
theorem readings19_differ :
    (∀ D V : Cents, 0 ≤ V → V ≤ D → triggeredD D V = true → triggeredV D V = true) ∧
    (triggeredV 11100 10000 = true ∧ triggeredD 11100 10000 = false) := by
  refine ⟨fun D V h0 h1 h => ?_, by decide⟩
  unfold Cents at *
  simp only [triggeredD, triggeredV, decide_eq_true_eq] at *
  unfold Cents at *; omega

end Law.Acts.Portaria_240_2025.P007
