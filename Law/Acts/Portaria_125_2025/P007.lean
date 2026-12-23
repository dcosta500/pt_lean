import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 125/2025 (PEPAC C.3.2.4, restoring forest potential after catastrophes), part 7

## Articles formalized
[decreto] 3 (definitions with numeric thresholds: d) contiguous areas, r) operations not materially concluded,
u) forest stand), 3-A (operations with relevant territorial scale: 750 ha, or 500 ha burnt/affected for emergency
stabilisation), 9 (eligibility of farm-level operations, with the n.º 2 area rule and the n.ºs 3-6 timing of
authorisations), 10 (eligibility of relevant-scale operations), 11 (eligible expenses: dates, the 2-5 year post-fire
window, exclusions, the relevant-scale exceptions), 13 (support level with progressive reduction above € 250 000 and
€ 500 000), 17 (45 / 60 / 5 working-day deadlines for opinion, decision, communication), 18 (30 working days to
accept, with lapse), 19 (beneficiary obligations with a computable condition: 3-year retention, 5-year lock and
holding, 90-day interruption, 3 working days' notice, start proof), 20 (6 / 24 / 12-month execution deadlines),
22 (payment requests: advance ≤ 50 % with 100 % guarantee, ≥ 10 % per request, 90-day deadlines, closure-year rule),
23 (45 working-day opinion on payment requests), 26 (reduction when declared exceeds validated by more than 10 %,
capped at full recovery).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Areas in ares (1 ha = 100 ares), lengths in centimetres.
* Working-day deadlines (17, 18, 23) are counted with `Law.Prazos.cpaEnd` (CPA art. 87: start day
  excluded, weekends and holidays skipped, end on a closed day moved forward) on day numbers (`Date.toDays`), for any
  calendar `C`. The notice of 19 n.º 2 h) counts back from the execution, whose own day does not
  count. "Dias seguidos" periods (19 n.º 2 f), 22 n.ºs 7-8) are plain calendar days. Month/year
  periods use `Law.Prazos.addMonths` (CC 279 c)); "seis meses antes" uses the mirror `subMonths`
  defined here.
* 3 r): "execução física e financeira igual ou inferior a 50 %" is read as both executions ≤ 50 %.
* 9 n.º 1 a)/b) are identical except for the cause recognised in iv); the agent is therefore only a label.
  The recognition of iv), the authorisation of vi) and the PGF of vii) each hold either at submission, or when
  requested before submission and issued/approved no later than the art. 17 n.º 3 opinion deadline (n.ºs 3-6).
* 11 n.º 4: "após a data de submissão" is read strictly (an expense on the submission day is not eligible).
  11 n.º 5: the 2 and 5 years are measured back from the submission date (the text gives no reference date).
* 13 n.ºs 6-7: the reduction is progressive by tranche (≤ 250 000 at the base level, 250 000-500 000 at −10 p.p.,
  above at −20 p.p.); the support is the sum of the tranches (= weighted-average level × investment). The base level
  of anexo II is a parameter. Public entities and the listed managing entities get the base level throughout.
* 26 n.º 3: "diferença ... superior a 10 %" has no stated base; reading A takes 10 % of the validated amount,
  reading B of the declared amount (`reducao_leituras_diferem`). The support is computed on the validated amount
  ("reduzido na mesma proporção") minus the difference itself; n.º 4 floors the result at zero.
* Judgement calls (coerência técnica, edafoclimatic justification, "motivo justificado", "casos excecionais") are
  `Bool` inputs. Revocation in 19 n.ºs 5 and 7 is only "suscetível": modelled as a ground, not an automatic effect.

## Notes (not findings)
* 10 n.º 1 b) is implied by a) whenever the ICNF identification is for emergency stabilisation, through 3-A n.º 2
  (`art10_b_follows_from_a`): a redundancy.
* 22 n.º 6 ("Cada pedido ... no mínimo 10 %") with no exception for the final request: at most 10 requests
  (`at_most_ten_requests`), and a residual balance under 10 % cannot be claimed on its own; harmless in practice.
* The 0,50 ha minimum in 9 n.º 1 a)/b) i) equals the minimum area of a forest stand in 3 u).
* 19 n.º 2 f) (no interruption > 90 days, proven by a payment request) and 22 n.º 7 (intercalar request within 90
  days of the previous liquidation) use different start points but both 90 consecutive days.

## Findings
* `etr_fire_needs_two_years`, `etr_emergency_blocked_example`: depends on the reading. 11 n.º 5: «No
  caso de operações após incêndio, apenas são elegíveis áreas nas quais este tenha ocorrido há mais
  de dois anos e menos de cinco anos». By 11 n.º 8 the expenses of operations with relevant
  territorial scale «são elegíveis após a data de ocorrência do incêndio». 3-A n.º 2 takes in burnt
  areas «para efeitos de estabilização de emergência», and 10 n.º 1 a) «para efeitos de
  estabilização da emergência».
  - If n.º 5 applies to every post-fire operation, including those of arts. 7 and 10, no
    relevant-scale operation can be submitted within two years of the fire. Unlike n.º 7, n.º 5
    makes no exception for them.
  - If n.º 8 is the special rule for the emergency operations with relevant scale, n.º 5 applies
    only to the others. No defect. No theorem encodes this reading.

## Left out
Anexo I (eligible expenses, limits) and anexo II (support levels) are not in this batch: the base level is a
parameter. Pure procedure (17 n.ºs 1-2, 4-5; 18 n.º 1; 22 n.ºs 1-3, 10-11; 23 n.ºs 2-5; 26 n.ºs 1-2) and the
non-quantified obligations of 19 n.º 1 are not encoded beyond what is said above.
-/

namespace Law.Acts.Portaria_125_2025.P007

open Law Law.Prazos

/-- Mirror of `Law.Prazos.addMonths`: `k` months before `t`, day clamped to the month's length. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 3 — definitions with thresholds -/

/-- Source: Portaria 125/2025 [decreto] art. 3 n.º 1 d) (vigor 2026-06-30). Contiguous areas: bordering, or separated
by a natural or artificial element of width ≤ 20 m (gap in cm; 0 = bordering). -/
def contiguous (gapCm : Nat) : Bool := gapCm ≤ 2000

/-- Source: Portaria 125/2025 [decreto] art. 3 n.º 1 r) (vigor 2026-06-30). Operation not materially concluded nor
fully executed: physical and financial execution ≤ 50 %. -/
def notConcluded (physical financial : Rate) : Bool := physical ≤ 50000 && financial ≤ 50000

/-- Source: Portaria 125/2025 [decreto] art. 3 n.º 1 u) (vigor 2026-06-30). Forest stand: cover ≥ 10 %, height at
maturity > 5 m, area ≥ 0,50 ha, mean width ≥ 20 m. -/
def forestStand (cover : Rate) (heightCm areaAres widthCm : Nat) : Bool :=
  cover ≥ 10000 && heightCm > 500 && areaAres ≥ 50 && widthCm ≥ 2000

/-! ## Art. 3-A — relevant territorial scale -/

/-- Source: Portaria 125/2025 [decreto] art. 3-A n.ºs 1-2 (vigor 1900-01-01). Relevant scale: operation area ≥ 750 ha,
or (for emergency stabilisation) burnt/affected area ≥ 500 ha identified by ICNF. -/
def relevantScale (opAres affectedAres : Nat) (icnfEmergency : Bool) : Bool :=
  opAres ≥ 75000 || (icnfEmergency && affectedAres ≥ 50000)

/-! ## Art. 17 — deadlines for the application decision (used by art. 9) -/

/-- Source: Portaria 125/2025 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Opinion within 45 working days from the
application deadline (`d` = day number of that deadline). -/
def opinionDeadline (C : Cal) (d : Nat) : Nat := cpaEnd C false d 45

/-- Source: Portaria 125/2025 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Decision within 60 working days from the
application deadline; communication within 5 working days of the decision. -/
def decisionDeadline (C : Cal) (d : Nat) : Nat := cpaEnd C false d 60
def communicationDeadline (C : Cal) (decision : Nat) : Nat := cpaEnd C false decision 5

/-- The opinion deadline never falls after the decision deadline, for every calendar. -/
theorem cpaEnd_mono_n (C : Cal) (s : Nat) {j k : Nat} (h : j ≤ k) :
    cpaEnd C false s j ≤ cpaEnd C false s k := by
  unfold cpaEnd
  simp only [Bool.false_eq_true, ite_false]
  exact roll_mono _ (addC_mono_k _ _ h)

theorem opinion_le_decision (C : Cal) (d : Nat) : opinionDeadline C d ≤ decisionDeadline C d :=
  cpaEnd_mono_n C d (j := 45) (k := 60) (by decide)

/-! ## Art. 9 — farm-level operations -/

inductive Agent | biotic | abiotic
  deriving DecidableEq, Repr

/-- Status of a document that 9 n.ºs 3-6 allow to be pending at submission. -/
inductive DocStatus
  | atSubmission
  | requested (issued : Option Nat)   -- requested before submission; day issued, if any
  | missing

/-- Source: Portaria 125/2025 [decreto] art. 9 n.ºs 3-6 (vigor 2026-06-30). A document counts if held at submission,
or requested before it and issued by the art. 17 n.º 3 opinion deadline. -/
def docOk (C : Cal) (appDeadline : Nat) : DocStatus → Bool
  | .atSubmission => true
  | .requested (some day) => day ≤ opinionDeadline C appDeadline
  | .requested none => false
  | .missing => false

structure Op9 where
  agent : Agent
  typesAndObjectives : Bool      -- art. 6 investment types, art. 2 objectives
  contiguousAres : Nat           -- contiguous forest area of the operation
  infraOnlyAres : Nat            -- area of investments exclusively in infrastructure (n.º 2)
  investment : Cents
  techCoherence : Bool
  destroyed : Rate               -- share of productive capacity destroyed, as recognised by ICNF
  recognition : DocStatus        -- iv)
  speciesOk : Bool               -- v) PROF species, or justified by local conditions
  rjaarAuth : DocStatus          -- vi)
  pgfMandatory : Bool
  pgf : DocStatus                -- vii)
  noOtherFunding : Bool          -- viii) (pending/approved/financed elsewhere, unless withdrawn)

/-- Source: Portaria 125/2025 [decreto] art. 9 n.ºs 1-6 (vigor 2026-06-30). Eligibility of a farm-level operation
(biotic a) or abiotic b): same conditions): ≥ 0,50 ha contiguous excluding infrastructure-only areas, investment
≥ € 5 000, ≥ 20 % destruction recognised by ICNF, RJAAR authorisation, PGF when mandatory, no double funding. -/
def eligible9 (C : Cal) (appDeadline : Nat) (o : Op9) : Bool :=
  o.typesAndObjectives
  && o.contiguousAres - o.infraOnlyAres ≥ 50
  && o.investment ≥ 500000
  && o.techCoherence
  && o.destroyed ≥ 20000 && docOk C appDeadline o.recognition
  && o.speciesOk
  && docOk C appDeadline o.rjaarAuth
  && (!o.pgfMandatory || docOk C appDeadline o.pgf)
  && o.noOtherFunding

/-- Infrastructure-only areas never reach the area minimum (n.º 2). -/
theorem infra_only_ineligible (C : Cal) (d : Nat) (o : Op9) (h : o.contiguousAres ≤ o.infraOnlyAres) :
    eligible9 C d o = false := by
  have : o.contiguousAres - o.infraOnlyAres = 0 := by omega
  simp [eligible9, this]

/-! ## Art. 10 — relevant-scale operations (abiotic agents) -/

structure Op10 where
  typesAndObjectives : Bool      -- art. 7 types, art. 2 objectives
  affectedAres : Nat             -- burnt (fire) or affected area
  icnfEmergency : Bool           -- identified by ICNF for emergency stabilisation
  opAres : Nat
  inReport : Bool                -- d) in the emergency stabilisation / ICNF assessment report
  techCoherence : Bool
  noOtherFunding : Bool

/-- Source: Portaria 125/2025 [decreto] art. 10 n.º 1 (vigor 2026-06-30). Eligibility of a relevant-scale operation. -/
def eligible10 (o : Op10) : Bool :=
  o.typesAndObjectives
  && (o.icnfEmergency && o.affectedAres ≥ 50000)
  && relevantScale o.opAres o.affectedAres o.icnfEmergency
  && o.inReport && o.techCoherence && o.noOtherFunding

/-- Note: 10 n.º 1 a) implies b) through 3-A n.º 2. -/
theorem art10_b_follows_from_a (o : Op10) (h : o.icnfEmergency = true ∧ o.affectedAres ≥ 50000) :
    relevantScale o.opAres o.affectedAres o.icnfEmergency = true := by
  simp [relevantScale, h.1]; omega

/-! ## Art. 11 — eligible expenses -/

/-- Source: Portaria 125/2025 [decreto] art. 11 n.º 4 (vigor 2026-06-30). Expenses eligible after submission, except
anexo I points 39, 40 and 54, eligible from six months before submission. -/
def expenseDateOk (point : Nat) (submission expense : Date) : Bool :=
  decide (submission < expense)
  || ((point == 39 || point == 40 || point == 54) && decide (subMonths submission 6 ≤ expense))

/-- Source: Portaria 125/2025 [decreto] art. 11 n.º 5 (vigor 2026-06-30). After a fire, only areas burnt more than
two and less than five years before (the submission) are eligible. -/
def fireWindow (fire submission : Date) : Bool :=
  decide (addMonths fire 24 < submission) && decide (submission < addMonths fire 60)

/-- Source: Portaria 125/2025 [decreto] art. 11 n.ºs 5-7 (vigor 2026-06-30). Area/investment
admissibility: n.º 5 fire window for post-fire operations, read as applying to all of them; n.º 6
incompatibility with PEPAC commitments; n.º 7 similar operation or commitments in force (except
relevant-scale operations). -/
def areaAdmissible (afterFire : Bool) (fire submission : Date) (incompatiblePEPAC similarInForce etr : Bool) : Bool :=
  (!afterFire || fireWindow fire submission) && !incompatiblePEPAC && (etr || !similarInForce)

/-- Source: Portaria 125/2025 [decreto] art. 11 n.º 8 (vigor 2026-06-30). Relevant-scale expenses are eligible after
the event date, provided the operation was not materially concluded (art. 3 r)) before submission. -/
def etrExpenseOk (event expense : Date) (physical financial : Rate) : Bool :=
  decide (event < expense) && notConcluded physical financial

/-- Finding that depends on the reading: if art. 11 n.º 5 applies to every post-fire operation, a
relevant-scale one is inadmissible unless submitted more than two years after the fire. If n.º 8 is
the special rule for those operations, there is no defect. -/
theorem etr_fire_needs_two_years (fire s : Date) (incomp similar : Bool)
    (h : areaAdmissible true fire s incomp similar true = true) : addMonths fire 24 < s := by
  simp [areaAdmissible, fireWindow] at h
  exact h.1.1

/-- Example of the same reading: 600 ha burnt on 1 Aug 2025, identified by ICNF for emergency
stabilisation, application on 1 Dec 2025: eligible under art. 10 and 11 n.º 8, inadmissible if 11
n.º 5 also applies. -/
theorem etr_emergency_blocked_example :
    let o : Op10 := ⟨true, 60000, true, 60000, true, true, true⟩
    eligible10 o = true
    ∧ etrExpenseOk ⟨2025, 8, 1⟩ ⟨2025, 9, 1⟩ 0 0 = true
    ∧ areaAdmissible true ⟨2025, 8, 1⟩ ⟨2025, 12, 1⟩ false false true = false := by
  decide

/-! ## Art. 13 — support level and progressive reduction -/

def tranche1 : Cents := 25000000   -- € 250 000
def tranche2 : Cents := 50000000   -- € 500 000

/-- Source: Portaria 125/2025 [decreto] art. 13 n.ºs 6-7 (vigor 2026-06-30). Progressive support (Cents × Rate):
base level up to € 250 000, −10 p.p. on 250 000-500 000, −20 p.p. above. -/
def supportProgressive (base : Rate) (I : Cents) : Int :=
  base * min I tranche1 + (base - 10000) * (min I tranche2 - tranche1).toNat
    + (base - 20000) * (I - tranche2).toNat

/-- Source: Portaria 125/2025 [decreto] art. 13 n.ºs 5-7 (vigor 2026-06-30). The reduction applies to private natural
or legal persons other than ZIF/AIGP/baldio managers, groups of baldios, EGF, UGF and OPF, when eligible investment
exceeds € 250 000; otherwise the anexo II base level applies to the whole investment. -/
def support (privateBenef exemptEntity : Bool) (base : Rate) (I : Cents) : Int :=
  if privateBenef && !exemptEntity && decide (I > tranche1) then supportProgressive base I else base * I

/-- The non-progressive reading (whole investment at the reduced level), excluded by n.º 7. -/
def supportFlat (base : Rate) (I : Cents) : Int :=
  if I > tranche2 then (base - 20000) * I else if I > tranche1 then (base - 10000) * I else base * I

/-- No cliff: with base ≥ 20 p.p., the support never decreases as eligible investment grows. -/
theorem support_mono (base : Rate) (hb : 20000 ≤ base) (I J : Cents) (h0 : 0 ≤ I) (h : I ≤ J) :
    supportProgressive base I ≤ supportProgressive base J := by
  unfold Cents Rate at *
  unfold supportProgressive
  have h1 : base * min I tranche1 ≤ base * min J tranche1 :=
    Int.mul_le_mul_of_nonneg_left (by unfold tranche1; omega) (by omega)
  have h2 : (base - 10000) * ((min I tranche2 - tranche1).toNat : Int)
      ≤ (base - 10000) * ((min J tranche2 - tranche1).toNat : Int) :=
    Int.mul_le_mul_of_nonneg_left (by unfold tranche1 tranche2; omega) (by omega)
  have h3 : (base - 20000) * ((I - tranche2).toNat : Int) ≤ (base - 20000) * ((J - tranche2).toNat : Int) :=
    Int.mul_le_mul_of_nonneg_left (by unfold tranche2; omega) (by omega)
  omega

/-- Below € 250 000 the progressive formula is the base level: the "exceder os 250 mil euros" trigger is seamless. -/
theorem progressive_eq_base_below (base : Rate) (I : Cents) (h0 : 0 ≤ I) (h : I ≤ tranche1) :
    supportProgressive base I = base * I := by
  unfold Cents Rate at *
  unfold supportProgressive tranche1 tranche2 at *
  have e1 : min I 25000000 = I := by omega
  have e2 : (min I 50000000 - 25000000).toNat = 0 := by omega
  have e3 : (I - 50000000).toNat = 0 := by omega
  simp [e1, e2, e3]

/-- Above € 500 000 the weighted-average level lies strictly between base − 20 p.p. and the base level. -/
theorem progressive_bounds (base : Rate) (I : Cents) (h : I > tranche2) :
    (base - 20000) * I < supportProgressive base I ∧ supportProgressive base I < base * I := by
  unfold Cents Rate at *
  unfold supportProgressive tranche1 tranche2 at *
  have e1 : min I 25000000 = 25000000 := by omega
  have e2 : (min I 50000000 - 25000000).toNat = (25000000 : Int) := by omega
  have e3 : ((I - 50000000).toNat : Int) = I - 50000000 := by omega
  rw [e1, e2, e3]
  simp only [Int.sub_mul, Int.mul_sub]
  constructor <;> omega

/-- The flat reading would have a cliff: with a 60 % base, € 250 000,01 gets less than € 250 000. -/
theorem flat_reading_cliff :
    supportFlat 60000 (tranche1 + 1) < supportFlat 60000 tranche1
    ∧ supportProgressive 60000 tranche1 < supportProgressive 60000 (tranche1 + 1) := by
  decide

/-! ## Art. 18 — acceptance -/

/-- Source: Portaria 125/2025 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance term is
not submitted within 30 working days of the notification, unless a justified reason not attributable to the
beneficiary is accepted. -/
def approvalLapses (C : Cal) (notified submitted : Nat) (justified : Bool) : Bool :=
  decide (submitted > cpaEnd C false notified 30) && !justified

/-! ## Art. 20 and 19 — execution deadlines and obligations -/

/-- Source: Portaria 125/2025 [decreto] art. 20 n.ºs 1-2 (vigor 1900-01-01). Start within 6 months and conclusion
within 24 months of the authenticated acceptance (12 months for relevant-scale operations); n.º 3 extensions and
notice-specific periods are outside. -/
def startDeadline (accepted : Date) : Date := addMonths accepted 6
def endDeadline (etr : Bool) (accepted : Date) : Date := addMonths accepted (if etr then 12 else 24)

/-- Source: Portaria 125/2025 [decreto] art. 19 n.º 2 a), n.ºs 4-6 (vigor 2026-06-30) and art. 20 n.º 1 (vigor
1900-01-01). Start proven by a (non-advance) payment request, or for unit-cost operations a dated geo-referenced photo,
within the start deadline, unless extended. -/
def startProven (accepted proof : Date) (isAdvance extended : Bool) : Bool :=
  extended || (!isAdvance && decide (proof ≤ startDeadline accepted))

/-- Source: Portaria 125/2025 [decreto] art. 19 n.º 2 f), n.ºs 4-5 (vigor 2026-06-30). Non-interruption proven by a
payment request at most 90 consecutive days after the previous one (day numbers), unless extended; failure is a ground
for revocation. -/
def interruptionBreach (previous next : Nat) (isAdvance extended : Bool) : Bool :=
  !extended && (isAdvance || decide (next > previous + 90))

/-- Source: Portaria 125/2025 [decreto] art. 19 n.º 2 e), g) (vigor 2026-06-30). No leasing/sale of cofinanced
equipment, stands and installations without authorisation, and holding of the areas, for five years from the
liquidation of the last payment. -/
def inLockPeriod (lastLiquidation t : Date) : Bool := decide (t < addMonths lastLiquidation 60)

/-- Source: Portaria 125/2025 [decreto] art. 19 n.º 1 d) (vigor 2026-06-30). Documents kept for three years from
closure, or longer if national or State-aid law sets a longer period (`otherEnd`). -/
def mustRetain (closure : Date) (otherEnd : Option Date) (t : Date) : Bool :=
  decide (t < addMonths closure 36) || (match otherEnd with | some e => decide (t < e) | none => false)

/-- Execution of drilling, fertilisation, pH correction and irrigation must be notified at least
three business days in advance: three from the day of the notice, which counts, to the eve of the
execution («com uma antecedência mínima de três dias úteis»).

Source: Portaria 125/2025 [decreto] art. 19 n.º 2 h) (vigor 2026-06-30); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01), counted back. -/
def noticeOk (C : Cal) (notice execution : Nat) : Bool :=
  decide (addC C.biz (notice - 1) 3 < execution)

/-- For an execution on Wednesday 18 March 2026, Sunday the 15th is too late and Friday the 13th is
in time. -/
example :
    let execution := Date.toDays ⟨2026, 3, 18⟩
    noticeOk pt (Date.toDays ⟨2026, 3, 15⟩) execution = false ∧
    noticeOk pt (Date.toDays ⟨2026, 3, 13⟩) execution = true := by decide +kernel

/-! ## Art. 22 — payment requests -/

/-- Source: Portaria 125/2025 [decreto] art. 22 n.º 4 (vigor 2026-06-30). Advance at most 50 % of the approved public
expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (publicExp advance guarantee : Cents) : Bool :=
  decide (2 * advance ≤ publicExp) && decide (guarantee ≥ advance)

/-- Source: Portaria 125/2025 [decreto] art. 22 n.º 6 (vigor 2026-06-30). Each request at least 10 % of the approved
public expenditure. -/
def requestSizeOk (publicExp request : Cents) : Bool := decide (10 * request ≥ publicExp)

/-- Source: Portaria 125/2025 [decreto] art. 22 n.ºs 7-9, 15 (vigor 2026-06-30). Intercalar requests within 90
consecutive days of the previous liquidation; the final one within 90 days of conclusion (unless IFAP extends), and in
the PEPAC closure year no later than six months before the closure date. -/
def intercalarOk (prevLiquidation submitted : Nat) : Bool := decide (submitted ≤ prevLiquidation + 90)
def finalOk (conclusion submitted : Date) (extended : Bool) (closure : Option Date) : Bool :=
  (extended || decide (submitted.toDays ≤ conclusion.toDays + 90))
  && (match closure with | some c => decide (submitted ≤ subMonths c 6) | none => true)

/-- 22 n.º 6 caps the number of requests: requests that each meet the 10 % minimum and do not exceed the approved
amount in total are at most ten. -/
theorem at_most_ten_requests (P : Nat) (hP : 0 < P) (l : List Nat) (hmin : ∀ a ∈ l, P ≤ 10 * a)
    (hsum : l.sum ≤ P) : l.length ≤ 10 := by
  have key : ∀ l : List Nat, (∀ a ∈ l, P ≤ 10 * a) → l.length * P ≤ 10 * l.sum := by
    intro l
    induction l with
    | nil => simp
    | cons a t ih =>
      intro h
      have ha := h a (by simp)
      have ht := ih (fun x hx => h x (by simp [hx]))
      simp only [List.length_cons, List.sum_cons, Nat.succ_mul]
      omega
  have h1 := key l hmin
  have h2 : l.length * P ≤ 10 * P := by omega
  exact Nat.le_of_mul_le_mul_right h2 hP

/-! ## Art. 23 — payment opinion -/

/-- Source: Portaria 125/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Opinion on a payment request within 45
working days of its submission. -/
def paymentOpinionDeadline (C : Cal) (submitted : Nat) : Nat := cpaEnd C false submitted 45

/-! ## Art. 26 — reductions -/

/-- Source: Portaria 125/2025 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Difference above 10 %: reading A measures it
against the validated amount, reading B against the declared amount. -/
def exceedsA (declared validated : Cents) : Bool := decide (10 * (declared - validated) > validated)
def exceedsB (declared validated : Cents) : Bool := decide (10 * (declared - validated) > declared)

/-- Source: Portaria 125/2025 [decreto] art. 26 n.ºs 3-4 (vigor 1900-01-01). Expenditure base of the support: the
validated amount, minus the difference when it exceeds 10 %, never below zero (reductions capped at full recovery). -/
def reducedBase (exceeds : Cents → Cents → Bool) (declared validated : Cents) : Cents :=
  max 0 (validated - (if exceeds declared validated then declared - validated else 0))

/-- Cliff at the threshold (reading A): declaring € 110,00 against € 100,00 validated keeps € 100,00; declaring one cent
more drops the base to € 89,99. -/
theorem reducao_cliff :
    reducedBase exceedsA 11000 10000 = 10000 ∧ reducedBase exceedsA 11001 10000 = 8999 := by decide

/-- The two readings of the 10 % base differ (declared 110,50 vs validated 100,00). -/
theorem reducao_leituras_diferem :
    reducedBase exceedsA 11050 10000 = 8950 ∧ reducedBase exceedsB 11050 10000 = 10000 := by decide

/-- n.º 4: declaring at least twice the validated amount wipes out the support (both readings). -/
theorem reducao_total (D V : Cents) (h : 2 * V ≤ D) (hpos : 0 < V) :
    reducedBase exceedsA D V = 0 ∧ reducedBase exceedsB D V = 0 := by
  unfold Cents at *
  have e : 10 * (D - V) = 10 * D - 10 * V := Int.mul_sub 10 D V
  have hA : exceedsA D V = true := by unfold exceedsA; rw [e]; simp only [decide_eq_true_eq]; unfold Cents; omega
  have hB : exceedsB D V = true := by unfold exceedsB; rw [e]; simp only [decide_eq_true_eq]; unfold Cents; omega
  simp only [reducedBase, hA, hB, if_true]
  constructor <;> omega

end Law.Acts.Portaria_125_2025.P007
