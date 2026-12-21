import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 134/2015 (PDR 2020, operations 8.1.3 and 8.1.4), batch 007

## Articles formalized
* art. 3 (definitions with a decidable test: área agrupada, intervenções com escala territorial relevante,
  povoamento florestal, sistema lenho-fruto, entidade gestora de área agrupada);
* art. 5 (cumulation ceilings, proportional reduction, progressive reduction of support levels, one-beneficiary rule);
* art. 11, 12 (eligibility of 8.1.3 operations, farm level and relevant territorial scale);
* art. 15, 26 (beneficiary obligations: holding periods, document retention, start of execution);
* art. 20-A (complementary support of 600 €/ha for reforestation of former eucalyptus areas);
* art. 22, 23 (eligibility of 8.1.4 operations, farm level and relevant territorial scale);
* art. 31 (analysis and decision: ICNF opinion with tacit approval, site visits, deadlines);
* art. 33 (termo de aceitação within 30 working days, caducidade);
* art. 34 (execution deadlines in months);
* art. 35 (payment requests: advance, guarantee, last instalment, invoice advances, number of requests, 90 days);
* art. 39 (reductions and exclusions: n.ºs 3, 4, 5, 7; n.ºs 1, 2, 6 only point to EU law, anexo V and DL 159/2014);
* art. 41 (entry into force).

## Modelling choices and readings
* Money is `Cents`, rates and percentage points are milli-percent (`Rate`, 1 p.p. = 1000). Areas are in m²
  (1 ha = 10 000 m²), lengths in cm. Amounts multiplied by a rate are kept exact in units of 10⁻⁵ cent.
* Judgment facts ("coerência técnica", "consonância", "motivo justificado", "casos excecionais") are `Bool` inputs.
* Working-day periods (art. 31, 33, 35) are counted with the CPA rule of `Law.Prazos.cpaEnd` (start day excluded,
  weekends and holidays suspended, end rolled to the next open day), on day numbers, over any calendar `C`.
  The 90-day period of art. 35 n.º 10 is not said to be "úteis" and is passed as a count of days by the caller.
* Art. 5 n.º 4: the reductions of n.º 3 are applied per bracket (≤ 250 k€ full level, 250-500 k€ level − 10 p.p.,
  above 500 k€ level − 20 p.p.) and the weighted average applies to the whole investment. The flat reading of n.º 3
  alone (one reduction on the whole amount) has a cliff at 500 k€ (`flat_reading_cliff`); n.º 4 removes it
  (`progressive_monotone`), so this is a note, not a finding. Levels below 20 p.p. are not clamped (the text gives none).
* Art. 5 n.º 2 "reduzido proporcionalmente": each investment is scaled by limit / cumulated total
  (`proportional_pair_le_limit`).
* Art. 11 n.º 4: contiguity is computed by adding up blocks separated only by the fuel-management strip network.
* Art. 15 and 26 have identical text; one definition encodes both.
* Art. 20-A: the 75 % share of autochthonous broadleaves is a share of the area planted; area in ares
  (600 €/ha = 6 €/are, exact); majoração 20 % when mean slope ≥ 25 %.
* Art. 39 n.º 5: "redução ... em 25 %, incluindo a perda de majoração" is read as losing the majoração and paying
  75 % of the rest.

## Notes (not findings)
* Art. 12 b) i) is garbled in the DB ("IncidamConstituam em espaintervenços florestaisões ..."), a merge of the old and
  new wording; the new wording "Constituam intervenções com escala territorial relevante" is used. Art. 12 also repeats
  n.ºs 2 and 3 (DB artefact). Art. 12 n.º 5 cites "subalínea v) das alíneas a) e b) do número anterior" although
  n.º 4 has no alíneas (it means n.º 1); art. 11 n.º 5 and 12 n.º 4 call a) v) (POSF requirements) a "consonância".
  None changes a rule.
* Art. 35 n.º 1 is truncated in the DB ("são obrigados a:" with no list). Art. 35 n.º 6 says "em alternativa ao
  adiantamento previsto no número anterior" but the advance is in n.º 4; the meaning is clear.
* Art. 41: the exception for art. 10 a) is spent (art. 10 a) is now "Revogada", read in this session).
* Art. 34 n.º 1 counts from the authenticated submission of the termo de aceitação, n.ºs 2-3 from the "data de
  aceitação da concessão do apoio"; both are taken as the same input date.

## Findings
* `art23_exactly500_not_relevant_scale`: depends on the reading. For operation 8.1.4, art. 3 n.º 1
  m)
  defines the relevant territorial scale by affected areas «superiores a 500 ha», while art. 23 n.º
  1 a) requires areas «iguais ou superiores a 500 ha».
  - If the typologies of art. 21, to which art. 23 refers, require the scale defined in art. 3 m),
    an affected area of exactly 500 ha (with an intervention below 750 ha) meets art. 23 a) but is
    not of relevant scale: it falls between the definition and the support.
  - If art. 23 is the special rule for these operations, it governs the exact value and 500 ha are
    enough. No defect. No theorem encodes this reading. The later Portaria 125/2025, art. 3-A n.º 2,
    says «iguais ou superiores a 500 hectares» in the definition itself.

## Left out
Descriptive definitions of art. 3; art. 39 n.ºs 1, 2, 6 (reductions by EU regulations, anexo V, recovery rules).
-/

namespace Law.Acts.Portaria_134_2015.P007

open Law

/-- One hectare in m². -/
def ha : Nat := 10000

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 134/2015 [decreto] art. 3 n.º 1 d) (vigor 2023-04-06). Área agrupada: forest holdings under a
single management, at least 100 ha, held by a forest collective investment undertaking or by ≥ 2 distinct holders. -/
def areaAgrupada (areaM2 : Nat) (singleManagement : Bool) (forestOIC : Bool) (distinctHolders : Nat) : Bool :=
  singleManagement && decide (areaM2 ≥ 100 * ha) && (forestOIC || decide (distinctHolders ≥ 2))

/-- Source: Portaria 134/2015 [decreto] art. 3 n.º 1 gg) (vigor 2023-04-06). Entidade gestora de área agrupada:
legal person or forest OIC managing the área agrupada for at least ten years. -/
def entidadeGestoraAreaAgrupada (eligibleForm : Bool) (managementYears : Nat) : Bool :=
  eligibleForm && decide (managementYears ≥ 10)

/-- Operation of the portaria (art. 1). -/
inductive Op | op813 | op814
  deriving DecidableEq, Repr

/-- Source: Portaria 134/2015 [decreto] art. 3 n.º 1 m) (vigor 2023-04-06). Intervenção com escala territorial
relevante: intervention area ≥ 750 ha, or, for operation 8.1.4, affected area identified by ICNF for emergency
stabilisation strictly above 500 ha. -/
def relevantScale (op : Op) (interventionM2 : Nat) (affectedM2 : Nat) (identifiedByICNF : Bool) : Bool :=
  decide (interventionM2 ≥ 750 * ha) || (op == .op814 && identifiedByICNF && decide (affectedM2 > 500 * ha))

/-- Source: Portaria 134/2015 [decreto] art. 3 n.º 1 u) (vigor 2023-04-06). Povoamento florestal: cover ≥ 10 %,
height at maturity > 5 m, area ≥ 0,5 ha and mean width ≥ 20 m (cover in milli-percent, lengths in cm). -/
def povoamentoFlorestal (coverRate : Rate) (heightCm areaM2 widthCm : Nat) : Bool :=
  decide (coverRate ≥ 10000) && decide (heightCm > 500) && decide (areaM2 ≥ ha / 2) && decide (widthCm ≥ 2000)

/-- Source: Portaria 134/2015 [decreto] art. 3 n.º 1 ee) (vigor 2023-04-06). Sistema misto lenho-fruto: at least
2,50 m of straight, knot-free bole (in cm). -/
def lenhoFruto (boleCm : Nat) : Bool := decide (boleCm ≥ 250)

/-! ## Art. 5 — cumulation -/

/-- Beneficiary category for the cumulation ceiling. -/
inductive CumCategory
  | zifOrBaldio           -- a) per ZIF or baldio
  | collectiveOnStateLand -- b) ECGF / public collective entities, per mata nacional / perímetro florestal (ICNF)
  | other                 -- c) other beneficiaries
  deriving DecidableEq, Repr

/-- Source: Portaria 134/2015 [decreto] art. 5 n.º 1 a)-c) (vigor 2023-06-08). Ceiling on cumulated eligible
investment of action 8.1 (investment of operation 8.1.4 not counted): 4 M€, 4 M€, 2 M€. -/
def cumCeiling : CumCategory → Cents
  | .zifOrBaldio => 400000000
  | .collectiveOnStateLand => 400000000
  | .other => 200000000

/-- Source: Portaria 134/2015 [decreto] art. 5 n.º 1 (vigor 2023-06-08). Investment counted for cumulation:
everything except operation 8.1.4. -/
def cumulatedInvestment (inv : List (Op × Cents)) : Cents :=
  (inv.filter (fun p => p.1 != .op814)).foldl (fun s p => s + p.2) 0

/-- Source: Portaria 134/2015 [decreto] art. 5 n.º 2 (vigor 2023-06-08). Proportional reduction of one
investment `own` when the cumulated total exceeds the ceiling (result rounded down to the cent). -/
def proportionalReduction (own total limit : Cents) : Cents :=
  if total ≤ limit then own else own * limit / total

/-- Source: Portaria 134/2015 [decreto] art. 5 n.º 5 (vigor 2023-06-08). Two applicants count as one beneficiary
when one holds ≥ 50 % of the other (directly or indirectly) or both are held ≥ 50 % by the same persons
(holdings in milli-percent). -/
def sameBeneficiary (aHoldsB bHoldsA sameSubstrateHoldsA sameSubstrateHoldsB : Rate) : Bool :=
  decide (aHoldsB ≥ 50000) || decide (bHoldsA ≥ 50000)
    || (decide (sameSubstrateHoldsA ≥ 50000) && decide (sameSubstrateHoldsB ≥ 50000))

/-- Positive part. -/
def pos (x : Int) : Int := if x < 0 then 0 else x

/-- Source: Portaria 134/2015 [decreto] art. 5 n.ºs 3-4 (vigor 2023-06-08). Reduction (10⁻⁵ cent) of the support
of a forest producer or owner: 10 p.p. on the part of eligible investment between 250 k€ and 500 k€, 20 p.p. on the
part above 500 k€ (progressive, per bracket). -/
def progressiveCut (inv : Cents) : Int :=
  10000 * (pos (min inv 50000000 - 25000000)) + 20000 * pos (inv - 50000000)

/-- Source: Portaria 134/2015 [decreto] art. 5 n.ºs 3-4 (vigor 2023-06-08). Support amount (10⁻⁵ cent) at level
`level` for eligible investment `inv`; for producers/owners the progressive cut applies, the weighted average rate
being `supportAmount / inv` for the whole project. -/
def supportAmount (producerOrOwner : Bool) (level : Rate) (inv : Cents) : Int :=
  level * inv - (if producerOrOwner then progressiveCut inv else 0)

/-- The literal flat reading of art. 5 n.º 3 a)-b) alone: one reduction on the whole investment. -/
def flatAmount (level : Rate) (inv : Cents) : Int :=
  if inv ≤ 25000000 then level * inv
  else if inv ≤ 50000000 then (level - 10000) * inv
  else (level - 20000) * inv

theorem progressiveCut_bounds (inv : Cents) (h : 0 ≤ inv) :
    0 ≤ progressiveCut inv ∧ progressiveCut inv ≤ 20000 * inv := by
  unfold progressiveCut pos; unfold Cents at *; split <;> split <;> omega

/-- The weighted average level lies between `level − 20 p.p.` and `level`. -/
theorem average_level_bounds (level : Rate) (inv : Cents) (h : 0 ≤ inv) :
    (level - 20000) * inv ≤ supportAmount true level inv ∧ supportAmount true level inv ≤ level * inv := by
  have := progressiveCut_bounds inv h
  show (level - 20000) * inv ≤ level * inv - progressiveCut inv ∧ level * inv - progressiveCut inv ≤ level * inv
  rw [Int.sub_mul]; unfold Cents Rate at *
  generalize level * inv = p; constructor <;> omega

/-- With the progressive reading (n.º 4), one more cent of investment never lowers the support, as long as the
base level is at least 20 p.p. -/
theorem progressive_monotone (level : Rate) (hl : 20000 ≤ level) (inv : Cents) :
    supportAmount true level inv ≤ supportAmount true level (inv + 1) := by
  unfold supportAmount progressiveCut pos; simp only [if_true]; unfold Cents Rate at *
  rw [Int.mul_add, Int.mul_one]
  split <;> split <;> split <;> split <;> omega

/-- The flat reading has a cliff: at a 50 % base level, 500 000,01 € of investment yields less support than
500 000 €. Article 5 n.º 4 (progressive application) removes it. -/
theorem flat_reading_cliff :
    flatAmount 50000 50000001 < flatAmount 50000 50000000 ∧
    supportAmount true 50000 50000000 ≤ supportAmount true 50000 50000001 := by
  decide

/-- Proportional reduction of two investments sharing a ceiling stays within the ceiling. -/
theorem proportional_pair_le_limit (a b limit : Cents) (hl : 0 ≤ limit)
    (hx : limit < a + b) :
    proportionalReduction a (a + b) limit + proportionalReduction b (a + b) limit ≤ limit := by
  unfold proportionalReduction Cents at *
  rw [if_neg (by omega), if_neg (by omega)]
  have hp : 0 < a + b := by omega
  have h1 := Int.ediv_mul_le (a * limit) (Int.ne_of_gt hp)
  have h2 := Int.ediv_mul_le (b * limit) (Int.ne_of_gt hp)
  have key : (a * limit / (a + b) + b * limit / (a + b)) * (a + b) ≤ limit * (a + b) := by
    rw [Int.add_mul]
    have : a * limit + b * limit = limit * (a + b) := by
      rw [← Int.add_mul, Int.mul_comm]
    omega
  exact Int.le_of_mul_le_mul_right key hp

/-! ## Art. 11, 12, 22, 23 — eligibility -/

/-- Source: Portaria 134/2015 [decreto] art. 11 n.º 4 (vigor 2023-09-07). Contiguous area: blocks separated only by
the fuel-management strip network count together; otherwise only the largest block counts. -/
def contiguousArea (blocksM2 : List Nat) (separatedOnlyByFGC : Bool) : Nat :=
  if separatedOnlyByFGC then blocksM2.foldl (· + ·) 0 else blocksM2.foldl max 0

/-- Facts of an application relevant to the eligibility tests. -/
structure App where
  contiguousM2 : Nat          -- contiguous investment area (art. 11 n.º 4 applied)
  eligibleCost : Cents         -- total eligible cost established in the analysis
  technicalCoherence : Bool
  pgfMandatory : Bool          -- PGF compulsory under DL 16/2009
  pgfApproved : Bool
  pgfDelivered : Bool          -- proof of delivery of the PGF to ICNF
  consonanceRequested : Bool   -- n.º 2: request for analysis of consonance, ICNF form
  incompatibleCommitments : Bool -- MAA, MZD, RPB, RPA or OTE commitments
  deriving Repr

/-- Source: Portaria 134/2015 [decreto] art. 11 n.º 1 a) i)-iii), vi), b) i)-iii), vi), n.ºs 2-3 a) (vigor 2023-09-07).
Common conditions: ≥ 0,5 ha contiguous, eligible cost ≥ 3 000 €, technical coherence, and, where a PGF is compulsory,
an approved PGF, proof of its delivery or the consonance request. -/
def pgfOk (a : App) : Bool :=
  !a.pgfMandatory || a.pgfApproved || a.pgfDelivered || a.consonanceRequested

/-- Source: Portaria 134/2015 [decreto] art. 11 n.º 1 a) i)-iii) (vigor 2023-09-07). Area ≥ 0,5 ha, cost ≥ 3 000 €,
technical coherence. -/
def baseOk (a : App) : Bool :=
  decide (a.contiguousM2 ≥ ha / 2) && decide (a.eligibleCost ≥ 300000) && a.technicalCoherence

/-- Source: Portaria 134/2015 [decreto] art. 11 n.º 3 b) (vigor 2023-09-07). Where n.º 2 was used, the approved PGF
must be delivered by the date of the last payment request (day numbers). -/
def pgfFollowUpOk (usedNo2 : Bool) (approvedPgfDeliveredDay lastPaymentRequestDay : Nat) : Bool :=
  !usedNo2 || decide (approvedPgfDeliveredDay ≤ lastPaymentRequestDay)

/-- Agent type of the operation. -/
inductive Agent | biotic | abiotic
  deriving DecidableEq, Repr

/-- Source: Portaria 134/2015 [decreto] art. 11 n.ºs 1, 5, 6 (vigor 2023-09-07). Eligibility of 8.1.3 farm-level
operations: a) biotic — risk area published, POSF requirements; b) abiotic — medium to very high fire hazard
parish, consonance with PMDFCI; plus the common tests and no incompatible commitments. -/
def art11Eligible (ag : Agent) (a : App) (riskArea posfReqs hazardArea pmdfciConsonance : Bool) : Bool :=
  baseOk a && pgfOk a && !a.incompatibleCommitments &&
  match ag with
  | .biotic => riskArea && posfReqs
  | .abiotic => hazardArea && pmdfciConsonance

/-- Source: Portaria 134/2015 [decreto] art. 12 n.º 1 (vigor 2023-09-07). Eligibility of 8.1.3 operations of
relevant territorial scale: a) biotic — area ≥ 0,5 ha, risk recognised by a public entity, POSF requirements;
b) abiotic — the operation is of relevant territorial scale (art. 3 m)), hazard area, PMDFCI consonance; both with
cost ≥ 3 000 €, coherence and the PGF test. -/
def art12Eligible (ag : Agent) (a : App) (interventionM2 : Nat)
    (riskArea posfReqs hazardArea pmdfciConsonance : Bool) : Bool :=
  decide (a.eligibleCost ≥ 300000) && a.technicalCoherence && pgfOk a &&
  match ag with
  | .biotic => decide (a.contiguousM2 ≥ ha / 2) && riskArea && posfReqs
  | .abiotic => relevantScale .op813 interventionM2 0 false && hazardArea && pmdfciConsonance

/-- Source: Portaria 134/2015 [decreto] art. 22 n.ºs 1, 4 (vigor 2023-09-07). Eligibility of 8.1.4 farm-level
operations: ≥ 20 % of the productive capacity destroyed (formal ICNF recognition or proof of the request), species of
the PROF (or justified others), the common tests, and for abiotic agents an RJAAR authorisation, request or valid
prior communication. -/
def art22Eligible (ag : Agent) (a : App) (destroyedShare : Rate) (recognisedOrRequested speciesOk rjaarOk : Bool) :
    Bool :=
  baseOk a && pgfOk a && !a.incompatibleCommitments &&
  decide (destroyedShare ≥ 20000) && recognisedOrRequested && speciesOk &&
  (ag == .biotic || rjaarOk)

/-- Source: Portaria 134/2015 [decreto] art. 23 n.ºs 1-2 (vigor 2023-04-06). Eligibility of 8.1.4 operations of
relevant territorial scale (abiotic agents only): affected area ≥ 500 ha identified by ICNF, actions consistent
with the stabilisation report / plan, ≥ 0,5 ha, cost ≥ 3 000 €, coherence, no incompatible commitments; and the
operation includes typologies of art. 21 (`art21Typology`). -/
def art23Eligible (a : App) (affectedM2 : Nat) (identifiedByICNF reportConsonance art21Typology : Bool) : Bool :=
  identifiedByICNF && decide (affectedM2 ≥ 500 * ha) && reportConsonance &&
  decide (a.contiguousM2 ≥ ha / 2) && decide (a.eligibleCost ≥ 300000) && a.technicalCoherence &&
  !a.incompatibleCommitments && art21Typology

/-- Source: Portaria 134/2015 [decreto] art. 3 n.º 1 m) (vigor 2023-04-06). The typologies of art. 21 exist only
"em intervenções com escala territorial relevante". -/
def art21Available (interventionM2 affectedM2 : Nat) (identifiedByICNF : Bool) : Bool :=
  relevantScale .op814 interventionM2 affectedM2 identifiedByICNF

/-- Finding that depends on the reading: if art. 23 requires the scale of art. 3 m) («superiores a
500 ha»), an affected area of exactly 500 ha meets art. 23 n.º 1 a) («iguais ou superiores») but is
not of relevant scale when the intervention is below 750 ha. If art. 23 is the special rule, there
is no defect. -/
theorem art23_exactly500_not_relevant_scale (interventionM2 : Nat) (h : interventionM2 < 750 * ha) :
    decide (500 * ha ≥ 500 * ha) = true ∧ art21Available interventionM2 (500 * ha) true = false := by
  unfold art21Available relevantScale ha at *
  simp only [decide_eq_true_eq, Bool.or_eq_false_iff, decide_eq_false_iff_not]
  refine ⟨Nat.le_refl _, by omega, ?_⟩
  decide

/-- Under the art. 3 m) definition, an application with exactly 500 ha affected and a smaller intervention can
never be eligible under art. 23 if `art21Typology` follows the definition. -/
theorem art23_exactly500_never_eligible (a : App) (interventionM2 : Nat) (h : interventionM2 < 750 * ha)
    (rc : Bool) :
    art23Eligible a (500 * ha) true rc (art21Available interventionM2 (500 * ha) true) = false := by
  rw [(art23_exactly500_not_relevant_scale interventionM2 h).2]
  unfold art23Eligible; simp

/-! ## Art. 15, 26 — obligations -/

/-- Source: Portaria 134/2015 [decreto] art. 15 n.º 1 g), h) (vigor 2019-07-20); also art. 26 n.º 1 g), h)
(vigor 2019-07-20). Holding period (keep the activity; not lease or sell co-financed items without authorisation):
five years, three for SME investments, from the final payment. -/
def holdingEnd (sme : Bool) (finalPayment : Date) : Date :=
  Law.Prazos.addMonths finalPayment (12 * (if sme then 3 else 5))

/-- Source: Portaria 134/2015 [decreto] art. 15 n.º 1 h) (vigor 2019-07-20); also art. 26 n.º 1 h) (vigor 2019-07-20).
A lease or sale of co-financed equipment, stands or facilities breaches h) if it occurs before the end of the
holding period without prior authorisation of the managing authority. -/
def disposalBreach (sme : Bool) (finalPayment saleDate : Date) (authorised : Bool) : Bool :=
  !authorised && decide (saleDate.key < (holdingEnd sme finalPayment).key)

/-- Source: Portaria 134/2015 [decreto] art. 15 n.º 1 k) (vigor 2019-07-20); also art. 26 n.º 1 k)
(vigor 2019-07-20). Document retention: three years from closure (or Commission acceptance of the closure
declaration), or the longer period of national or State-aid law. -/
def retentionEnd (closure : Date) (otherLawEnd : Option Date) : Date :=
  let base := Law.Prazos.addMonths closure 36
  match otherLawEnd with
  | some d => if d.key > base.key then d else base
  | none => base

/-- Source: Portaria 134/2015 [decreto] art. 15 n.º 1 o), n.º 2 (vigor 2019-07-20); also art. 26 n.º 1 o), n.º 2
(vigor 2019-07-20) and art. 39 n.º 7 (vigor 2018-11-27). Start of physical execution is proved by a payment
request (not the advance) within the period, unless the application only has unit-cost expenses; the manager may
extend the period; failure is a ground for revocation. -/
def startProofOk (unitCostsOnly : Bool) (firstNonAdvanceRequestDay deadlineDay : Nat) (extendedDeadline : Option Nat) :
    Bool :=
  unitCostsOnly || decide (firstNonAdvanceRequestDay ≤ (extendedDeadline.getD deadlineDay))

/-! ## Art. 20-A — complementary support -/

/-- Source: Portaria 134/2015 [decreto] art. 20-A n.º 1 (vigor 2019-07-20). Eligible: reforestation of areas
occupied by eucalyptus before the fire, with ≥ 75 % autochthonous broadleaves (share in milli-percent). -/
def complementaryEligible (eucalyptusBeforeFire : Bool) (broadleafShare : Rate) : Bool :=
  eucalyptusBeforeFire && decide (broadleafShare ≥ 75000)

/-- Source: Portaria 134/2015 [decreto] art. 20-A n.º 2 (vigor 2019-07-20). Amount in cents: 600 €/ha
(600 cents per are), plus 20 % when mean slope ≥ 25 % (slope in milli-percent) under the OTE conditions. -/
def complementaryAmount (eucalyptusBeforeFire : Bool) (broadleafShare : Rate) (ares : Nat) (slope : Rate)
    (oteConditions : Bool) : Cents :=
  if complementaryEligible eucalyptusBeforeFire broadleafShare then
    (if decide (slope ≥ 25000) && oteConditions then 720 else 600) * (ares : Int)
  else 0

/-- Source: Portaria 134/2015 [decreto] art. 20-A n.º 3 (vigor 2019-07-20). Paid once, in the year after the
completion of planting is verified. -/
def complementaryPaymentYear (completionVerifiedYear : Nat) : Nat := completionVerifiedYear + 1

/-! ## Art. 31 — analysis and decision -/

open Law.Prazos in
/-- Source: Portaria 134/2015 [decreto] art. 31 n.º 2 (vigor 2019-07-20). The ICNF opinion on Bursaphelenchus /
monitoring applications is due within 15 working days; without an answer by then it is deemed favourable.
`answer = some (day, favourable)`. -/
def icnfOpinion (C : Cal) (requestDay : Nat) (answer : Option (Nat × Bool)) (today : Nat) : Option Bool :=
  let due := cpaEnd C false requestDay 15
  match answer with
  | some (d, fav) => if d ≤ due then some fav else if today > due then some true else none
  | none => if today > due then some true else none

/-- Source: Portaria 134/2015 [decreto] art. 31 n.º 3 (vigor 2019-07-20). A site visit is required for proposed
amounts ≥ 500 000 € and for every application with standard unit costs, unless dispensed under the OTE. -/
def siteVisitRequired (proposed : Cents) (unitCosts dispensedByOTE : Bool) : Bool :=
  (decide (proposed ≥ 50000000) || unitCosts) && !dispensedByOTE

open Law.Prazos in
/-- Source: Portaria 134/2015 [decreto] art. 31 n.ºs 5, 8 (vigor 2019-07-20). Deadlines from the closing date of
the call: opinion within 45 working days, decision within 60 working days, notification within 5 working days of
the decision. Returns (opinion due, decision due, notification due). -/
def analysisDeadlines (C : Cal) (callClose decisionDay : Nat) : Nat × Nat × Nat :=
  (cpaEnd C false callClose 45, cpaEnd C false callClose 60, cpaEnd C false decisionDay 5)

/-- Source: Portaria 134/2015 [decreto] art. 31 n.º 4 (vigor 2019-07-20). Failing to deliver requested documents
or to answer is a ground for not approving the application. -/
def nonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

/-! ## Art. 33 — termo de aceitação -/

open Law.Prazos in
/-- Source: Portaria 134/2015 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The approval lapses when the termo de
aceitação is not submitted within 30 working days of notification, unless a justified reason not attributable to
the beneficiary is accepted by the managing authority. -/
def approvalLapses (C : Cal) (notified : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
  match submitted with
  | some d => decide (d > cpaEnd C false notified 30)
  | none => true

/-! ## Art. 34 — execution deadlines -/

/-- Kind of intervention for art. 34. -/
inductive ExecKind
  | general
  | emergencyShort   -- n.º 2: 4 months (nature per anexo III)
  | emergencyLong    -- n.º 2: 18 months
  | bioticLong       -- n.º 3: biotic control with physical execution period > 24 months
  deriving DecidableEq, Repr

/-- Source: Portaria 134/2015 [decreto] art. 34 n.ºs 1-4 (vigor 2019-07-20). Latest start (only n.º 1: 6 months)
and latest completion: 24 months (n.º 1), 4 or 18 months (n.º 2), 48 months (n.º 3), counted from acceptance;
an exceptional extension by the manager replaces them. Returns (start limit, completion limit). -/
def execDeadlines (k : ExecKind) (acceptance : Date) (extension : Option (Date × Date)) : Option Date × Date :=
  match extension with
  | some (s, e) => (some s, e)
  | none =>
    match k with
    | .general => (some (Law.Prazos.addMonths acceptance 6), Law.Prazos.addMonths acceptance 24)
    | .emergencyShort => (none, Law.Prazos.addMonths acceptance 4)
    | .emergencyLong => (none, Law.Prazos.addMonths acceptance 18)
    | .bioticLong => (none, Law.Prazos.addMonths acceptance 48)

/-! ## Art. 35 — payment requests -/

/-- Source: Portaria 134/2015 [decreto] art. 35 n.º 4 (vigor 2025-05-27). Advance up to 50 % of the approved public
expenditure, against a guarantee of 100 % of the advance in favour of IFAP. -/
def advanceOk (advance approvedPublic guarantee : Cents) : Bool :=
  decide (2 * advance ≤ approvedPublic) && decide (guarantee ≥ advance)

/-- Source: Portaria 134/2015 [decreto] art. 35 n.º 5 (vigor 2025-05-27). The last instalment must be at least
10 % of the total eligible expenditure. -/
def lastInstalmentOk (last totalEligible : Cents) : Bool := decide (10 * last ≥ totalEligible)

/-- Source: Portaria 134/2015 [decreto] art. 35 n.ºs 6, 14 (vigor 2025-05-27). Advances against unpaid invoices are
available only for emergency stabilisation, on the beneficiary's express option, and not for unit-cost
projects. -/
def invoiceAdvanceAvailable (emergency optedExpressly unitCosts : Bool) : Bool :=
  emergency && optedExpressly && !unitCosts

open Law.Prazos in
/-- Source: Portaria 134/2015 [decreto] art. 35 n.ºs 7-8 (vigor 2025-05-27). An invoice advance must be regularised
within 45 working days of receipt; otherwise it is repaid within a further 30 working days, with default interest
from the payment date. Returns (regularisation due, repayment due). -/
def invoiceAdvanceDeadlines (C : Cal) (received : Nat) : Nat × Nat :=
  let reg := cpaEnd C false received 45
  (reg, cpaEnd C false reg 30)

/-- Source: Portaria 134/2015 [decreto] art. 35 n.º 9 (vigor 2025-05-27). At most four payment requests per
approved application, the advance not counted. -/
def requestCountOk (nonAdvanceRequests : Nat) : Bool := decide (nonAdvanceRequests ≤ 4)

/-- Source: Portaria 134/2015 [decreto] art. 35 n.ºs 10-11 (vigor 2025-05-27). The last payment request is rejected
if submitted more than 90 days after completion of the investment, unless IFAP extended the period. -/
def lastRequestRejected (daysAfterCompletion : Nat) (extendedTo : Option Nat) : Bool :=
  decide (daysAfterCompletion > extendedTo.getD 90)

/-- Source: Portaria 134/2015 [decreto] art. 35 n.ºs 3, 14 (vigor 2025-05-27). Accepted means of payment (transfer,
direct debit, cheque, proven by bank statement); not applicable to unit-cost parts. -/
inductive PayMeans | transfer | debit | cheque | cash
  deriving DecidableEq, Repr

/-- Source: Portaria 134/2015 [decreto] art. 35 n.ºs 3, 14 (vigor 2025-05-27). An expense counts in a payment
request if paid by an accepted means with a bank statement, or if it is a unit-cost expense. -/
def expenseAccepted (unitCost : Bool) (m : PayMeans) (bankStatement : Bool) : Bool :=
  unitCost || (m != .cash && bankStatement)

/-- A cash-paid expense is accepted only in unit-cost projects. -/
theorem cash_only_unit_cost (u b : Bool) : expenseAccepted u .cash b = u := by
  cases u <;> cases b <;> rfl

/-! ## Art. 39 — reductions and exclusions -/

/-- Source: Portaria 134/2015 [decreto] art. 39 n.º 5 (vigor 2018-11-27). Missing a selection criterion fixed as
compulsory at the last payment request: the majoração is lost and payments are reduced by 25 % (10⁻⁵ cent). -/
def paymentAfterSelectionBreach (base majoracao : Cents) (breach : Bool) : Int :=
  if breach then (base - majoracao) * 75000 else base * 100000

/-- Consequences provided by art. 39. -/
inductive Consequence
  | repayAllGround      -- n.º 3: ground ("suscetível") for repaying all support received
  | excludeOrAnnul      -- n.º 4: exclusion or annulment and repayment of all support
  | reduce25            -- n.º 5
  | revocationGround    -- n.º 7
  deriving DecidableEq, Repr

/-- Source: Portaria 134/2015 [decreto] art. 39 n.ºs 3, 4, 5, 7 (vigor 2018-11-27). Consequences triggered by the
facts: breach of eligibility criteria, false or omitted information for selection, breach of a compulsory selection
criterion at the last payment request, no proof of start of execution in time. -/
def consequences (eligBreach falseInfo selectionBreach noStartProof : Bool) : List Consequence :=
  (if eligBreach then [.repayAllGround] else []) ++ (if falseInfo then [.excludeOrAnnul] else []) ++
  (if selectionBreach then [.reduce25] else []) ++ (if noStartProof then [.revocationGround] else [])

/-! ## Art. 41 — entry into force -/

/-- Source: Portaria 134/2015 [decreto] art. 41 (vigor 1900-01-01). In force 12 days after publication
(DR of 2015-05-18), except art. 10 a), from 2015-06-15. -/
def entryIntoForce (art10a : Bool) : Date :=
  if art10a then ⟨2015, 6, 15⟩ else Date.addDays ⟨2015, 5, 18⟩ 12

end Law.Acts.Portaria_134_2015.P007
