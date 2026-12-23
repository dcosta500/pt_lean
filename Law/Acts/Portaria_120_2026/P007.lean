import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 120/2026 (PEPAC forestry support, «Silvicultura sustentável»), part 7

## Articles formalized
Diploma: 3 (definitions with a decidable test: a) «áreas contíguas» ≤ 20 m, q) «povoamento florestal» 10 % cover,
> 5 m, 0,50 ha, ≥ 20 m width, s) «povoamento em subprodução» < 50 %), 8 (eligibility of operations: 0,50 ha net of
infrastructure-only areas, € 5 000, RJAAR authorisation / PGF at submission or approved within the art. 14 n.º 3
analysis period), 9 (complementary expenses, annex limits by proportional reduction, expenses after submission or up to
six months before for anexo I n.ºs 24–25, rearborização after cut, PEPAC / RDP incompatibilities), 11 (cumulative caps
€ 3 M / € 1,5 M excluding C.3.2.4/.7/.8, proportional reduction, 50 % single-beneficiary rule, progressive 10 / 20 p.p.
reduction above € 250 000 / € 500 000 and weighted average rate), 14 (45 / 60 / 5 dias úteis, non-delivery of
documents), 15 (30 dias úteis for the termo de aceitação, lapse unless justified), 16 (proof of start and of
non-interruption > 90 days, advance claims not counting, photo for unit-cost operations, 5-year lock-in and holding,
3-dias-úteis notice, document retention, revocation grounds), 17 (6 / 24 months from acceptance, aviso override,
extension), 19 (advance ≤ 50 % with 100 % guarantee, each claim ≥ 10 %, 90-day intercalary and final deadlines, closure
year six months before closure), 20 (45 dias úteis), 23 (n.º 3 over-declaration > 10 %: proportional plus additional
reduction; n.º 4 floor at total recovery).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Cents`, `Law.Rate`); aid amounts `Cents × Rate` kept exact (10⁻⁵ cent).
  Areas in m², lengths in cm, ownership shares in milli-percent.
* «dias úteis» periods are counted with `Law.Prazos.cpaEnd C false` (business days, start day excluded, end moved to
  the next open day), parametric in the calendar `C`; «dias seguidos» are calendar days (`+ 90`); months and years use
  `Law.Prazos.addMonths` (corresponding day or last day of the month); «seis meses antes» uses the backward analogue
  `subMonths` defined here. Day numbers are `Date.toDays`. The «antecedência» of 16 n.º 2 h) counts
  back from the execution: the day of the notice counts, that of the execution does not.
* 3 a): an element «com largura igual ou inferior a 20 m» keeps areas contiguous; confining areas have width 0.
* 8 n.º 1 a): read as the net contiguous area of the operation (after excluding infrastructure-only areas, n.º 2) being
  at least 0,50 ha; how patches are aggregated is the caller's input. Judgement terms («coerência técnica», «bem
  adaptadas», «contribui para o aumento do valor económico») are `Bool` inputs.
* 8 n.ºs 4–5: the late-approval tolerance covers only the RJAAR «autorização» (a «comunicação prévia» must be valid at
  submission) and a PGF whose approval was requested; «dentro do prazo de análise ... n.º 3 do artigo 14.º» = issued no
  later than the art. 14 n.º 3 parecer deadline.
* 9 n.º 2: a complementary expense needs, at the same investment location, a different non-complementary eligible
  expense the annex allows as its partner (`canAnchor`, annex parameter). Reading: complementary expenses cannot anchor
  each other.
* 9 n.º 4: «após a data de submissão» read strictly (the submission day itself is not «após»); the n.ºs 24–25 window
  starts six months before and has no end.
* 11 n.º 9–10: the reduced levels apply band by band (n.º 10), so the aid is
  `base·I − 10 p.p.·(I in ]250k,500k]) − 20 p.p.·(I above 500k)`; the anexo II level `base` is a parameter.
* 23 n.º 3: amounts are support amounts; «diferença ... superior a 10 %» does not say 10 % of what. Reading A (default):
  10 % of the validated amount; reading B: of the declared amount (`n23_readings_differ`).

## Notes (not findings)
* 11 n.º 5 a) lists «grupo ou agrupamento de baldios» but not a single «entidade gestora de baldio», which n.º 9 does
  list among the entities exempt from the reduction; OPF are exempt under n.º 9 but get the € 1,5 M cap of n.º 5 b).
  Two different lists for two different purposes, not a contradiction.
* 11 n.º 9 needs `base ≥ 20 p.p.` for the aid to grow with the investment (`aid_mono`, `aid_not_mono_low_base`); the
  anexo II levels are not in this batch, so this is a condition, not a finding.
* 11 n.º 10 avoids the cliff that a flat reading of n.º 9 a) would create at € 250 000 (`flat_cliff`, `aid_continuous`).
* 16 n.º 2 f) gives no starting point for the 90 days; 19 n.º 7 counts 90 days from the liquidation of the previous
  claim. Here f) is checked as gaps of at most 90 days between successive counting proofs.
* 23 n.º 3 has a cliff at exactly 10 % (`n23_cliff`); n.º 4 floors the payable support at 0 (`n23_floor`).
* Art. 3 b)–p), r), t)–v) only point to other acts; they are not encoded.

## Findings
* 19 n.º 6 (`residual_unclaimable`; depends on the reading): «Cada pedido de pagamento deve
  representar no mínimo 10 % do montante da despesa pública aprovada». If the minimum applies to
  every claim, the last one included, as «Cada» says to the letter, then once claims add up to more
  than 90 % of the approved public expenditure the rest can never be claimed in a compliant request.
  N.os 7 and 8 set the «pedidos de pagamento intercalares» apart from «O último pedido de
  pagamento»; if the minimum applies only to the intercalary claims, the last one can claim the rest
  and the defect disappears. No definition encodes that second reading.

## Left out
Anexos I–III (expense lists, limits, levels, reductions), the content of the avisos and OT, the art. 2 and 6 objectives
and investment types, the EU-law tests for «empresa em dificuldade», the visit criteria of art. 20 n.º 5.
-/

namespace Law.Acts.Portaria_120_2026.P007

open Law Law.Prazos

/-! ## Art. 3 — definitions with a decidable test -/

/-- Source: Portaria 120/2026 [decreto] art. 3 a) (vigor 2026-06-30). Two areas are contiguous if they confine
(`separationCm = 0`) or are separated by natural or artificial elements (roads, paths, watercourses) at most 20 m wide. -/
def contiguous (separationCm : Nat) : Bool := decide (separationCm ≤ 2000)

/-- Source: Portaria 120/2026 [decreto] art. 3 q) (vigor 2026-06-30). Forest stand: tree cover ≥ 10 %, height at
maturity > 5 m, area ≥ 0,50 ha and mean width ≥ 20 m (young stands, windbreaks and shelter belts included). -/
def forestStand (coverMilliPct : Nat) (heightAtMaturityCm areaM2 meanWidthCm : Nat) : Bool :=
  decide (coverMilliPct ≥ 10000) && decide (heightAtMaturityCm > 500) && decide (areaM2 ≥ 5000) &&
    decide (meanWidthCm ≥ 2000)

/-- Source: Portaria 120/2026 [decreto] art. 3 s) (vigor 2026-06-30). Under-producing stand: production value below
50 % of the production estimated for the site, age and phase. -/
def underProducing (productionValue estimatedProduction : Nat) : Bool :=
  decide (2 * productionValue < estimatedProduction)

/-! ## Art. 14 — analysis and decision periods (needed by art. 8) -/

/-- Source: Portaria 120/2026 [decreto] art. 14 n.º 3 (vigor 1900-01-01). The parecer is due within 45 dias úteis of
the closing date for applications (`closingDay`, a `Date.toDays` number). -/
def parecerDeadline (C : Cal) (closingDay : Nat) : Nat := cpaEnd C false closingDay 45

/-- Source: Portaria 120/2026 [decreto] art. 14 n.º 6 (vigor 1900-01-01). The decision is due within 60 dias úteis of
the closing date for applications. -/
def decisionDeadline (C : Cal) (closingDay : Nat) : Nat := cpaEnd C false closingDay 60

/-- Source: Portaria 120/2026 [decreto] art. 14 n.º 6 (vigor 1900-01-01). The decision is communicated within five
dias úteis of the decision date. -/
def communicationDeadline (C : Cal) (decisionDay : Nat) : Nat := cpaEnd C false decisionDay 5

/-- Source: Portaria 120/2026 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents,
clarifications or information, or no answer, is a ground for not approving the application. -/
def notApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

theorem cpaEnd_mono_n (C : Cal) (s : Nat) {n n' : Nat} (h : n ≤ n') :
    cpaEnd C false s n ≤ cpaEnd C false s n' := by
  unfold cpaEnd
  simp only [Bool.false_eq_true, ↓reduceIte]
  exact roll_mono _ (addC_mono_k _ _ h)

/-- For every calendar, the parecer deadline never falls after the decision deadline. -/
theorem parecer_before_decision (C : Cal) (d : Nat) : parecerDeadline C d ≤ decisionDeadline C d :=
  cpaEnd_mono_n C d (by decide)

/-! ## Art. 8 — eligibility of operations -/

/-- Status of a document required at submission (RJAAR authorisation or PGF). -/
inductive DocStatus
  | validAtSubmission
  | requested (approvalDay : Option Nat)   -- requested before submission; day of issue/approval, if any
  | missing
  deriving DecidableEq, Repr

/-- Source: Portaria 120/2026 [decreto] art. 8 n.º 3, n.º 4 e n.º 5 (vigor 1900-01-01). A document required by
n.º 1 d) or e) counts if valid at submission, or (when the late tolerance applies) if requested before submission and
issued no later than the art. 14 n.º 3 analysis deadline. -/
def docOK (C : Cal) (closingDay : Nat) (lateToleranceApplies : Bool) : DocStatus → Bool
  | .validAtSubmission => true
  | .requested (some day) => lateToleranceApplies && decide (day ≤ parecerDeadline C closingDay)
  | .requested none => false
  | .missing => false

inductive ArborisationTitle | authorisation | priorCommunication
  deriving DecidableEq, Repr

structure OperationInputs where
  investmentTypesAndObjectives : Bool     -- n.º 1 proémio: art. 6 investment types, art. 2 objectives
  netContiguousAreaM2 : Nat               -- a) with n.º 2: infrastructure-only areas excluded
  totalInvestment : Cents                 -- b)
  technicalCoherence : Bool               -- c)
  arborisationTitle : ArborisationTitle   -- d)
  arborisationStatus : DocStatus          -- d)
  pgfMandatory : Bool                     -- e)
  pgfStatus : DocStatus                   -- e)
  speciesFromPROFOrAdapted : Bool         -- f)
  pendingOrFundedByEUFunds : Bool         -- g)
  withdrawalSubmitted : Bool              -- g)
  increasesEconomicValue : Bool           -- h)

/-- Source: Portaria 120/2026 [decreto] art. 8 n.º 1 a)–h) e n.º 2 (vigor 1900-01-01). Eligibility of an operation:
net contiguous area ≥ 0,50 ha (infrastructure-only areas not counted), total investment ≥ € 5 000, technical coherence,
RJAAR title, PGF when mandatory, PROF / adapted species, no double funding unless withdrawn, economic value.
Source: Portaria 120/2026 [decreto] art. 8 n.º 3 (vigor 1900-01-01). d) and e) are checked at submission, subject to
n.ºs 4–5 (`docOK`); the late tolerance covers only the authorisation, not the prior communication. -/
def operationEligible (C : Cal) (closingDay : Nat) (o : OperationInputs) : Bool :=
  o.investmentTypesAndObjectives &&
  decide (o.netContiguousAreaM2 ≥ 5000) &&
  decide (o.totalInvestment ≥ 500000) &&
  o.technicalCoherence &&
  docOK C closingDay (o.arborisationTitle == .authorisation) o.arborisationStatus &&
  (!o.pgfMandatory || docOK C closingDay true o.pgfStatus) &&
  o.speciesFromPROFOrAdapted &&
  (!o.pendingOrFundedByEUFunds || o.withdrawalSubmitted) &&
  o.increasesEconomicValue

/-- An authorisation issued after the parecer deadline does not count, even if it comes before the decision deadline
(the n.º 4 window is the art. 14 n.º 3 period, not the n.º 6 one). -/
theorem late_authorisation_fails (C : Cal) (d day : Nat) (h : parecerDeadline C d < day) :
    docOK C d true (.requested (some day)) = false := by
  simp [docOK]; omega

/-! ## Art. 9 — eligible expenses -/

/-- Months back from a date: the corresponding day, or the last day of the month if it does not exist. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 120/2026 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Expenses are eligible after the submission
date; those of anexo I n.ºs 24 and 25 may be incurred up to six months before it. -/
def expenseDateEligible (annexItem24or25 : Bool) (submission expense : Date) : Bool :=
  if annexItem24or25 then decide (subMonths submission 6 ≤ expense) else decide (submission < expense)

structure Expense where
  id : Nat
  kind : Nat
  location : Nat
  complementary : Bool
  eligible : Bool

/-- Source: Portaria 120/2026 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A complementary expense counts only together
with at least one other eligible expense of the annex at the same investment location (`canAnchor` from anexo I). -/
def complementaryOK (canAnchor : Nat → Nat → Bool) (all : List Expense) (e : Expense) : Bool :=
  !e.complementary ||
    all.any (fun f => f.id != e.id && f.location == e.location && f.eligible && !f.complementary &&
      canAnchor f.kind e.kind)

/-- Source: Portaria 120/2026 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Annex I limits are checked per application
and may cut the eligible investment proportionally (the operation is not thereby altered). -/
def withinAnnexLimit (validated limit : Cents) : Cents := min validated limit

/-- Source: Portaria 120/2026 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Rearborização after cut is eligible only with
structural or compositional change raising economic value and, for a monospecific stand inside the RNAP or Rede Natura
2000, diversification with native broadleaves on at least 20 % of the area. -/
def reforestationAfterCutEligible (changeRaisesValue monospecific inProtectedNetwork : Bool)
    (nativeBroadleafAreaM2 interventionAreaM2 : Nat) : Bool :=
  changeRaisesValue &&
    (!(monospecific && inProtectedNetwork) || decide (5 * nativeBroadleafAreaM2 ≥ interventionAreaM2))

/-- Source: Portaria 120/2026 [decreto] art. 9 n.º 6 e n.º 7 (vigor 1900-01-01). Not eligible: investments incompatible
with existing PEPAC commitments, or on an area with a similar approved operation or commitments in force under rural
development programmes. -/
def notExcluded (incompatibleWithPEPAC similarOperationOrCommitments : Bool) : Bool :=
  !incompatibleWithPEPAC && !similarOperationOrCommitments

/-! ## Art. 11 — form, level and limits of support -/

inductive Holder | zif | aigp | baldioGroup | egf | ugf | nationalForest | forestPerimeter | other
  deriving DecidableEq, Repr

/-- Source: Portaria 120/2026 [decreto] art. 11 n.º 5 a) e b) (vigor 2026-06-30). Cumulative eligible investment cap
for C.3.2: € 3 000 000 per ZIF, AIGP, baldio group, EGF, UGF, national forest and forest perimeter; € 1 500 000 for
others. -/
def cumulativeCap : Holder → Cents
  | .other => 150000000
  | _ => 300000000

/-- Typologies of C.3.2 whose investment does not count towards the cap. -/
inductive Typology | c3_2_4 | c3_2_7 | c3_2_8 | otherC3_2
  deriving DecidableEq, Repr

/-- Source: Portaria 120/2026 [decreto] art. 11 n.º 5 (vigor 2026-06-30). Investment counted towards the cumulative
cap: C.3.2.4, C.3.2.7 and C.3.2.8 are not counted. -/
def countedInvestment : List (Typology × Cents) → Cents
  | [] => 0
  | (t, x) :: l => (if t = .otherC3_2 then x else 0) + countedInvestment l

/-- Source: Portaria 120/2026 [decreto] art. 11 n.º 6 (vigor 2026-06-30). Above the cap the cumulative eligible
investment is reduced proportionally to the cap. -/
def afterCap (h : Holder) (cumulative : Cents) : Cents := min cumulative (cumulativeCap h)

/-- Source: Portaria 120/2026 [decreto] art. 11 n.º 7 (vigor 2026-06-30). One beneficiary: one candidate holds, or is
held by, the other in ≥ 50 % of the capital (directly or indirectly), or both are held ≥ 50 % by the same persons. -/
def singleBeneficiary (aHoldsBMilliPct bHoldsAMilliPct sameSubstratumHoldsAMilliPct sameSubstratumHoldsBMilliPct : Nat) :
    Bool :=
  decide (aHoldsBMilliPct ≥ 50000) || decide (bHoldsAMilliPct ≥ 50000) ||
    (decide (sameSubstratumHoldsAMilliPct ≥ 50000) && decide (sameSubstratumHoldsBMilliPct ≥ 50000))

/-- Beneficiary categories relevant for n.º 9. -/
inductive Beneficiary
  | privatePerson            -- natural or private legal person not in the exempt list
  | exemptManager            -- managers of ZIF, AIGP, baldio, baldio groups, EGF, UGF, OPF
  | publicEntity
  deriving DecidableEq, Repr

/-- Source: Portaria 120/2026 [decreto] art. 11 n.º 9 (vigor 2026-06-30). The reduction applies only to private
persons outside the exempt list. -/
def reductionApplies : Beneficiary → Bool
  | .privatePerson => true
  | _ => false

/-- Positive part on integers. -/
def pos (x : Int) : Int := if x < 0 then 0 else x

/-- Source: Portaria 120/2026 [decreto] art. 11 n.º 9 a) e b) e n.º 10 (vigor 2026-06-30). Aid for eligible investment
`I` at anexo II level `base`: when the reduction applies, the band ]€ 250 000, € 500 000] gets `base − 10 p.p.` and
the band above € 500 000 `base − 20 p.p.` (progressive); the weighted average rate is `aid / I`. Units 10⁻⁵ cent. -/
def aid (b : Beneficiary) (base : Rate) (I : Cents) : Int :=
  if reductionApplies b then
    I * base - 10000 * (pos (min I 50000000 - 25000000)) - 20000 * pos (I - 50000000)
  else I * base

/-- Flat (non-progressive) reading of n.º 9 alone, which n.º 10 excludes. -/
def aidFlat (base : Rate) (I : Cents) : Int :=
  if I > 50000000 then I * (base - 20000) else if I > 25000000 then I * (base - 10000) else I * base

/-- The weighted average rate lies between `base − 20 p.p.` and `base`. -/
theorem aid_bounds (b : Beneficiary) (base : Rate) (I : Cents) (hI : 0 ≤ I) :
    I * (base - 20000) ≤ aid b base I ∧ aid b base I ≤ I * base := by
  unfold aid pos Cents Rate at *
  split
  · constructor <;> (repeat' split) <;> simp only [Int.min_def] at * <;> (repeat' split at *) <;>
      first | omega | (rw [Int.mul_sub]; omega)
  · constructor
    · rw [Int.mul_sub]; omega
    · omega

/-- Progressive reading: one more cent never changes the aid by more than the base level (no cliff). -/
theorem aid_continuous (base : Rate) (I : Cents) (hb : 0 ≤ base) :
    aid .privatePerson base I ≤ aid .privatePerson base (I + 1) + 20000 ∧
      aid .privatePerson base (I + 1) ≤ aid .privatePerson base I + base := by
  unfold aid pos reductionApplies Cents Rate at *
  simp only [if_true, Int.min_def, Int.add_mul, Int.one_mul]
  constructor <;> (repeat' split) <;> omega

/-- With a base level of at least 20 p.p., the aid never decreases when the investment grows. -/
theorem aid_mono (b : Beneficiary) (base : Rate) (hb : 20000 ≤ base) (I J : Cents) (h : I ≤ J) :
    aid b base I ≤ aid b base J := by
  have key : ∀ k : Nat, aid b base I ≤ aid b base (I + k) := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have : aid b base (I + k) ≤ aid b base (I + k + 1) := by
        unfold aid pos Cents Rate at *
        cases b <;> simp only [reductionApplies, Bool.false_eq_true, if_true, if_false, Int.min_def,
          Int.add_mul, Int.one_mul] <;> (repeat' split) <;> omega
      have e : I + ((k + 1 : Nat) : Int) = I + k + 1 := by push_cast; ac_rfl
      rw [e]; exact Int.le_trans ih this
  obtain ⟨k, hk⟩ : ∃ k : Nat, J = I + k := ⟨(J - I).toNat, by unfold Cents at *; omega⟩
  subst hk; exact key k

/-- Below 20 p.p. the aid can fall when the investment grows (marginal rate `base − 20 p.p.` < 0). -/
theorem aid_not_mono_low_base : aid .privatePerson 15000 50000001 < aid .privatePerson 15000 50000000 := by decide

/-- The flat reading would have a cliff at € 250 000: one more cent loses aid for every level up to 100 %. -/
theorem flat_cliff (base : Rate) (h1 : 10000 ≤ base) (h2 : base ≤ 100000) :
    aidFlat base 25000001 < aidFlat base 25000000 := by
  unfold aidFlat Rate at *; simp; omega

/-! ## Art. 15 — acceptance -/

/-- Source: Portaria 120/2026 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The termo de aceitação must be submitted and
authenticated within 30 dias úteis of the notification of its availability. -/
def acceptanceDeadline (C : Cal) (notificationDay : Nat) : Nat := cpaEnd C false notificationDay 30

/-- Source: Portaria 120/2026 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The approval lapses if the term is not
submitted in time, unless for a justified reason not imputable to the beneficiary and accepted by the managing
authority. -/
def approvalLapses (C : Cal) (notificationDay : Nat) (submissionDay : Option Nat)
    (justifiedNotImputableAccepted : Bool) : Bool :=
  let late := match submissionDay with
    | some d => decide (acceptanceDeadline C notificationDay < d)
    | none => true
  late && !justifiedNotImputableAccepted

/-! ## Art. 17 — execution periods -/

/-- Source: Portaria 120/2026 [decreto] art. 17 n.º 1 e n.º 2 (vigor 1900-01-01). Start of physical and financial
execution within 6 months of the authenticated acceptance, unless the aviso sets otherwise, plus any authorised
extension (months). -/
def startDeadline (acceptance : Date) (avisoMonths : Option Nat) (extensionMonths : Nat) : Date :=
  addMonths acceptance (avisoMonths.getD 6 + extensionMonths)

/-- Source: Portaria 120/2026 [decreto] art. 17 n.º 1 e n.º 2 (vigor 1900-01-01). Conclusion within 24 months of the
authenticated acceptance, unless the aviso sets otherwise, plus any authorised extension (months). -/
def completionDeadline (acceptance : Date) (avisoMonths : Option Nat) (extensionMonths : Nat) : Date :=
  addMonths acceptance (avisoMonths.getD 24 + extensionMonths)

/-! ## Art. 16 — obligations -/

/-- A piece of evidence of execution. -/
structure Proof where
  day : Nat                 -- `Date.toDays`
  isAdvanceClaim : Bool     -- payment claim by way of advance
  isPhotoOrDoc : Bool       -- georeferenced dated photo or other document (n.º 6), not a claim

/-- Source: Portaria 120/2026 [decreto] art. 16 n.º 2 a) e f) e n.º 6 (vigor 1900-01-01). Evidence that counts for
a) and f): a payment claim that is not an advance; for operations entirely under unit costs, also a georeferenced dated
photo or the document set by specific rules. -/
def counts (unitCostOnly : Bool) (p : Proof) : Bool :=
  if p.isPhotoOrDoc then unitCostOnly else !p.isAdvanceClaim

/-- Source: Portaria 120/2026 [decreto] art. 16 n.º 2 a) e n.º 4 (vigor 1900-01-01). Start of execution proven by
counting evidence by the start deadline (art. 17, `deadlineDay`, possibly extended). -/
def startProven (unitCostOnly : Bool) (deadlineDay : Nat) (ps : List Proof) : Bool :=
  ps.any (fun p => counts unitCostOnly p && decide (p.day ≤ deadlineDay))

/-- All gaps between successive days are at most `g`. -/
def gapsAtMost (g : Nat) : List Nat → Bool
  | a :: b :: l => decide (b ≤ a + g) && gapsAtMost g (b :: l)
  | _ => true

/-- Source: Portaria 120/2026 [decreto] art. 16 n.º 2 f) e n.º 4 (vigor 1900-01-01). No interruption of execution
for more than 90 consecutive days (`limit`, 90 unless extended): successive counting evidence (sorted days) at most
that far apart. -/
def noInterruption (unitCostOnly : Bool) (limit : Nat) (ps : List Proof) : Bool :=
  gapsAtMost limit ((ps.filter (counts unitCostOnly)).map (·.day))

/-- Source: Portaria 120/2026 [decreto] art. 16 n.º 5 e n.º 7 (vigor 1900-01-01). Grounds that may lead to revocation of
the approval: failure of 16 n.º 2 a) or f), or of the art. 17 execution periods. -/
def revocationGround (startOK noInterruptionOK executionPeriodsOK : Bool) : Bool :=
  !startOK || !noInterruptionOK || !executionPeriodsOK

/-- An advance claim alone never proves the start of execution. -/
theorem advance_does_not_prove_start (u : Bool) (d day : Nat) :
    startProven u d [⟨day, true, false⟩] = false := by
  simp [startProven, counts]

/-- Source: Portaria 120/2026 [decreto] art. 16 n.º 2 e) e g) (vigor 1900-01-01). Lock-in: five years from the
liquidation of the last payment; a lease or sale of co-financed equipment, stands or installations before then without
prior authorisation breaches e); loss of holding of the areas before then breaches g). -/
def lockInEnd (lastPayment : Date) : Date := addMonths lastPayment 60

/-- Source: Portaria 120/2026 [decreto] art. 16 n.º 2 e) (vigor 1900-01-01). Lease or sale within the five years
without prior authorisation. -/
def disposalBreach (lastPayment disposal : Date) (priorAuthorisation : Bool) : Bool :=
  decide (disposal < lockInEnd lastPayment) && !priorAuthorisation

/-- Execution of drilling, fertilisation, pH correction and irrigation must be notified at least
three business days in advance: three from the day of the notice, which counts, to the eve of the
execution («com uma antecedência mínima de três dias úteis»).

Source: Portaria 120/2026 [decreto] art. 16 n.º 2 h) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01), counted back. -/
def noticeInTime (C : Cal) (noticeDay executionDay : Nat) : Bool :=
  decide (addC C.biz (noticeDay - 1) 3 < executionDay)

/-- For an execution on Wednesday 18 March 2026, Sunday the 15th is too late and Friday the 13th is
in time. -/
example :
    let execution := Date.toDays ⟨2026, 3, 18⟩
    noticeInTime pt (Date.toDays ⟨2026, 3, 15⟩) execution = false ∧
    noticeInTime pt (Date.toDays ⟨2026, 3, 13⟩) execution = true := by decide +kernel

/-- Source: Portaria 120/2026 [decreto] art. 16 n.º 1 d) (vigor 1900-01-01). Documents kept for three years from
closure (of the operation or of PEPAC, as applicable), or for a longer period set by national or State-aid law. -/
def retentionEnd (closure : Date) (longerLegalYears : Nat) : Date :=
  addMonths closure (12 * max 3 longerLegalYears)

/-! ## Art. 19 — payment claims -/

/-- Source: Portaria 120/2026 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Advance: at most 50 % of the approved public
expenditure, against a guarantee of 100 % of the advance in favour of IFAP. -/
def advanceOK (approvedPublic advance guarantee : Cents) : Bool :=
  decide (2 * advance ≤ approvedPublic) && decide (guarantee ≥ advance)

/-- Source: Portaria 120/2026 [decreto] art. 19 n.º 6 (vigor 1900-01-01). Each claim represents at
least 10 % of the approved public expenditure. Whether the last claim is included depends on the
reading. -/
def claimMinOK (approvedPublic claim : Cents) : Bool := decide (10 * claim ≥ approvedPublic)

/-- Source: Portaria 120/2026 [decreto] art. 19 n.º 7 (vigor 1900-01-01). Intercalary claims within 90 consecutive days
of the liquidation of the previous claim. -/
def intercalaryInTime (previousLiquidationDay claimDay : Nat) : Bool := decide (claimDay ≤ previousLiquidationDay + 90)

/-- Source: Portaria 120/2026 [decreto] art. 19 n.º 8, n.º 9 e n.º 12 (vigor 1900-01-01). Last claim within 90
consecutive days of conclusion (plus any IFAP extension), on pain of rejection; in the PEPAC closure year also at
least six months before the closure date. -/
def lastClaimInTime (conclusion claim : Date) (extensionDays : Nat) (closure : Option Date) : Bool :=
  decide (claim.toDays ≤ conclusion.toDays + 90 + extensionDays) &&
    (match closure with
     | some c => decide (claim ≤ subMonths c 6)
     | none => true)

/-- Finding (depends on the reading): once claims add up to more than 90 % of the approved public
expenditure, the rest can never be claimed in a claim respecting n.º 6, if its minimum also applies
to the last claim. If it applies only to the intercalary claims, the last one can claim the rest. -/
theorem residual_unclaimable (P claimed : Cents) (h : 10 * claimed > 9 * P) (c : Cents)
    (hc : c ≤ P - claimed) : claimMinOK P c = false := by
  unfold claimMinOK Cents at *; simp; omega

/-- Concrete case, only in the reading in which the minimum also applies to the last claim: after
95 % has been claimed, a final claim of the remaining 5 % is non-compliant. -/
theorem residual_example : claimMinOK 10000000 500000 = false := by decide

/-! ## Art. 20 — analysis of payment claims -/

/-- Source: Portaria 120/2026 [decreto] art. 20 n.º 1 e n.º 2 (vigor 1900-01-01). Parecer on a payment claim within 45
dias úteis of its submission; missing requested elements are a ground for not approving the claim. -/
def paymentParecerDeadline (C : Cal) (submissionDay : Nat) : Nat := cpaEnd C false submissionDay 45

/-! ## Art. 23 — reductions and exclusions -/

/-- Source: Portaria 120/2026 [decreto] art. 23 n.º 3 e n.º 4 (vigor 1900-01-01). Payable support after checking
(support amounts, `validated ≤ declared`): if the difference exceeds 10 % (reading A: of the validated amount), the
support is reduced to the validated amount and further by the difference; the total reduction never exceeds full
recovery (floor 0). -/
def payableA (declared validated : Cents) : Cents :=
  let diff := declared - validated
  if 10 * diff > validated then max 0 (validated - diff) else validated

/-- Reading B of 23 n.º 3: the 10 % is of the declared amount. -/
def payableB (declared validated : Cents) : Cents :=
  let diff := declared - validated
  if 10 * diff > declared then max 0 (validated - diff) else validated

theorem n23_readings_differ : payableA 111 100 = 89 ∧ payableB 111 100 = 100 := by decide

/-- Cliff at 10 %: one more cent declared above 110 % of the validated amount costs about 10 % of the support. -/
theorem n23_cliff (V : Cents) (hV : 0 < V) :
    payableA (V + V / 10) V = V ∧ (10 * (V / 10 + 1) > V → payableA (V + V / 10 + 1) V = V - V / 10 - 1) := by
  dsimp only [payableA]
  unfold Cents at *
  constructor
  · rw [show V + V / 10 - V = V / 10 by omega, if_neg (by omega)]
  · intro h
    simp only [show V + V / 10 + 1 - V = V / 10 + 1 by omega]
    rw [if_pos h]; omega

/-- n.º 4: the reductions never exceed full recovery; at a declaration of twice the validated amount nothing is paid. -/
theorem n23_floor (D V : Cents) (hV : 0 ≤ V) : 0 ≤ payableA D V ∧ payableA D V ≤ V ∧
    (D ≥ 2 * V → 0 < V → payableA D V = 0) := by
  dsimp only [payableA]
  unfold Cents at *
  refine ⟨?_, ?_, ?_⟩
  · split <;> omega
  · split <;> omega
  · intro h1 h2; rw [if_pos (by omega)]; omega

end Law.Acts.Portaria_120_2026.P007
