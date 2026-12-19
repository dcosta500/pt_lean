import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente

/-!
# Portaria 203/2021 — aid for indirect emission costs (CELE installations), batch 007

## Articles formalized (all [decreto])
2 (eligibility: CELE coverage + annex II sector in the cost year; the n.º 3 extension from 2027 to installations
excluded from CELE; the five n.º 4 conditions in both the cost year and the payment year; cost years 2021–2030),
2-A (new sectors: trade intensity > 20 % and indirect emission intensity > 0,32 kgCO2/EUR, yearly deadline 1 September,
≥ 3 years of verified data; effect only after Commission approval; 30 March cut-off of n.º 5),
3 (application deadline 30 April of t+1 inclusive; admissible documents; registered-mail fallback),
4 (energy audit: the four alternative situations a)–d), the PME certificate of n.º 6, 3-year investment deadline),
5 (20-day check, 10-day DGEG opinion, 10-day reply on pain of rejection, suspension),
6 (70-day decision, 30-day DGEG opinion, suspension capped at 15 days),
7 (aid intensity 80 % / 75 %; the annex IV formula is encoded locally with its own Source line),
9-A (proof of the investment plan within 3 years of full payment; 30-day assessment; restitution on failure),
10 (deduction of the ISP exemption with a 50 % floor; common part of cumulated aid gets the most favourable cap),
11 (false declarations: cessation, bar until the end of the aid period, restitution within 30 days),
12 (report when the aid budget exceeds 25 % of auction revenue).

## Modelling choices and readings
* Day periods (arts. 5, 6, 9-A n.º 2, 11 n.º 2) are counted with `Law.Prazos.addC c`, the calendar predicate `c`
  (which days count) being a parameter: the portaria does not say whether days are working or calendar days.
* Suspensions (art. 5 n.º 3, art. 6 n.º 3) are modelled as extra counted days added to the period.
* "anos" (art. 2 n.º 4 c), art. 4 n.º 4, art. 9-A n.º 1) = calendar anniversaries (`addYears`, 29 Feb not normalised).
* Judgment calls ("situação regularizada", "custos proporcionados", "muito abaixo do valor de referência",
  "empresa em dificuldade", "comprovada impossibilidade") are `Bool` inputs. Whether DL 68-A/2015 art. 12 n.º 1
  obliges the candidate to an audit is an input (`auditApplies`); that act was not read.
* Art. 7 / annex IV units: Ai in milli-percent; C in 10⁻⁶ tCO2/MWh; P in cents/tCO2; E in 10⁻⁶ MWh/t; AO in t;
  EF in milli-percent; AEC in MWh. The formulas are kept as exact raw integers (the portaria does not round).
* Art. 10 n.º 3 floor "não pode resultar ... valor inferior a 50 %": rounded up to the cent (`(A+1)/2`). `A` is the
  amount "a atribuir" (after the art. 9 corrective factor, "sem prejuízo do previsto no artigo 9.º").
* Art. 2-A n.º 5: the first branch speaks of "apoios do ano (t-1)" (a cost year), the second of being candidate
  "no ano (t+1)" (an application year, i.e. costs of year t). Main reading = literal (`firstCostYear`); the uniform
  reading that treats "(t+1)" as a cost year is also encoded; `art2A_readings_differ` shows they part exactly for
  approvals after 30 March, the uniform reading then skipping cost year t.

## Notes (not findings)
* Art. 2 n.º 3 sends to "quadro 1 do anexo 1". In the consolidated Portaria 203/2021 annex I is the list of
  definitions and has no quadro (`art2n3_literal_empty`: read literally the extension reaches nobody). The DB
  `amended_by` note on Annex II says it was "Alterado pelo/a Anexo I" of Portaria 276/2026/1, the same act that
  amended art. 2: the reference is the amending act's numbering carried into the consolidation, i.e. quadro 1 of
  annex II here. Consolidation artefact; the intended reading is the main one (`art2n3_intended_adds`).
* The DB note on art. 2-A cites art. 6 of Portaria 276/2026/1 (not in the DB): 2-A applies from the 2027
  applications for 2026 costs. Not encoded.
* Art. 6 n.º 1 speaks of "indeferimento", n.º 5 of "decisão de arquivamento": same decision, different word.
* Art. 9-A n.º 3 sends to art. 11 n.º 2 only (the 30-day restitution), not to n.º 1 (cessation and bar): read
  literally, failing the ex-post proof triggers restitution but not the bar. Encoded that way.
* Art. 4 n.º 2 a) is satisfied vacuously when no recommendation has a payback of three years or less
  (`optA_vacuous_long_payback`); this mirrors the condition as written.
* Art. 7 n.º 4: for equal inputs, the quadro 1 amount is exactly 16/15 of the quadro 2 one (`q1_vs_q2_amount`).

## Findings
None.

## Left out
Art. 2 n.º 1 and art. 12 n.º 1–2, 4 (funding source, notification, reporting duties: organisational); art. 10 n.º 1
and n.º 4 (reference to the EU guidelines; AT information request); annex IV n.º 1 c), n.º 2, n.º 3 (outside the
batch, only the two main formulas are used); the substance of DL 12/2020, DL 68-A/2015, Lei 50/2006 beyond the
gravity classes, and the CIEC. Art. 13 is triaged (spent 2021 transitional rule).
-/

namespace Law.Acts.Portaria_203_2021.P007

open Law
open Law.Prazos (addC addC_mono_k)
open Law.Coimas.Ambiente (Grav)

/-- Same month and day, `k` years later (29 February not normalised). -/
def addYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Same month and day, `k` years earlier. -/
def subYears (d : Date) (k : Nat) : Date := ⟨d.y - k, d.m, d.d⟩

theorem addYears_mono (a b : Date) (k : Nat) (h : a ≤ b) : addYears a k ≤ addYears b k := by
  show (addYears a k).key ≤ (addYears b k).key
  have : a.key ≤ b.key := h
  simp only [addYears, Date.key] at *
  omega

/-! ## Art. 2 — eligibility -/

/-- Sector of the installation. `q1`, `q2`: quadro 1 / quadro 2 of annex II; `art2A`: a sector whose inclusion
under art. 2-A is already effective for the cost year; `other`: anything else. -/
inductive Sector | q1 | q2 | art2A | other
  deriving DecidableEq, Repr

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 5 (vigor 2026-06-27). Covered cost years: 1 Jan 2021 – 31 Dec 2030. -/
def coveredCostYear (t : Nat) : Bool := 2021 ≤ t && t ≤ 2030

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 2 (vigor 2026-06-27). Base rule: in CELE and in an annex II
sector (or one added under art. 2-A) in the cost year. -/
def eligibleBase (celeInCostYear : Bool) (s : Sector) : Bool :=
  celeInCostYear && (s == .q1 || s == .q2 || s == .art2A)

/-- Art. 2 n.º 3, literal target "quadro 1 do anexo 1": annex I (definitions) has no quadro. -/
def annexIQuadro1Literal (_ : Sector) : Bool := false

/-- Art. 2 n.º 3, intended target: quadro 1 of annex II. -/
def annexIQuadro1Intended (s : Sector) : Bool := s == .q1

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 3 (vigor 2026-06-27). From the 2027 applications (costs of the
previous year, so cost year ≥ 2026), installations in CELE during 2021–2025 and excluded under DL 12/2020 art. 2
n.º 2 b) (input), in a sector of the referred quadro. -/
def eligibleExcluded (sectorRef : Sector → Bool) (costYear : Nat) (celeDuring2021_2025 excludedDL12 : Bool)
    (s : Sector) : Bool :=
  2027 ≤ costYear + 1 && celeDuring2021_2025 && excludedDL12 && sectorRef s

/-- Per-year status for the n.º 4 conditions. `finalSanctions`: final decisions under Lei 50/2006, as
(gravity, calendar year of the facts). -/
structure YearStatus where
  taxRegular : Bool
  socialSecurityRegular : Bool
  envCompliant : Bool
  finalSanctions : List (Grav × Nat)
  inDifficulty : Bool

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 4 d) (vigor 2026-06-27). A final grave / muito grave sanction
under Lei 50/2006 for facts in the cost year. -/
def seriousSanctionFor (costYear : Nat) (l : List (Grav × Nat)) : Bool :=
  l.any fun (g, y) => (g == .grave || g == .mg) && y == costYear

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 4 a), b), d), e) (vigor 2026-06-27). Conditions checked in one year. -/
def yearOk (costYear : Nat) (st : YearStatus) : Bool :=
  st.taxRegular && st.socialSecurityRegular && st.envCompliant &&
    !seriousSanctionFor costYear st.finalSanctions && !st.inDifficulty

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 4 c) (vigor 2026-06-27). Some board member convicted (final
judgment, arts. 279.º–280.º CP) in the eight years before the submission date. -/
def convictionInWindow (submission : Date) (convictions : List Date) : Bool :=
  convictions.any fun d => decide (subYears submission 8 ≤ d) && decide (d ≤ submission)

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 4 (vigor 2026-06-27). All n.º 4 conditions, in the cost year
and in the payment year. -/
def conditions4 (costYear : Nat) (inCostYear inPayYear : YearStatus) (submission : Date)
    (convictions : List Date) : Bool :=
  yearOk costYear inCostYear && yearOk costYear inPayYear && !convictionInWindow submission convictions

/-- Source: Portaria 203/2021 [decreto] art. 2 n.º 2-5 (vigor 2026-06-27). Overall eligibility (main reading of n.º 3). -/
def eligible (costYear : Nat) (celeInCostYear celeDuring2021_2025 excludedDL12 : Bool) (s : Sector)
    (inCostYear inPayYear : YearStatus) (submission : Date) (convictions : List Date) : Bool :=
  coveredCostYear costYear &&
    (eligibleBase celeInCostYear s ||
      eligibleExcluded annexIQuadro1Intended costYear celeDuring2021_2025 excludedDL12 s) &&
    conditions4 costYear inCostYear inPayYear submission convictions

/-- Read literally, the art. 2 n.º 3 extension reaches nobody. -/
theorem art2n3_literal_empty (t : Nat) (a b : Bool) (s : Sector) :
    eligibleExcluded annexIQuadro1Literal t a b s = false := by
  simp [eligibleExcluded, annexIQuadro1Literal]

/-- Under the intended reading, n.º 3 admits an installation that n.º 2 does not (no longer in CELE). -/
theorem art2n3_intended_adds :
    eligibleExcluded annexIQuadro1Intended 2026 true true .q1 = true ∧ eligibleBase false .q1 = false := by
  decide

/-- The n.º 3 extension never covers quadro 2 sectors, nor cost years before 2026. -/
theorem art2n3_scope (t : Nat) (a b : Bool) (s : Sector)
    (h : eligibleExcluded annexIQuadro1Intended t a b s = true) : s = .q1 ∧ 2026 ≤ t := by
  cases s <;> simp_all [eligibleExcluded, annexIQuadro1Intended] <;> omega

/-! ## Art. 2-A — new sectors -/

/-- Source: Portaria 203/2021 [decreto] art. 2-A n.º 2 (vigor 2026-06-27). Trade intensity (milli-percent) > 20 %
and indirect emission intensity (10⁻⁶ kgCO2/EUR) > 0,32 kgCO2/EUR, both strict. -/
def newSectorCriteria (tradeIntensity : Rate) (emissionIntensityMicroKg : Int) : Bool :=
  decide (tradeIntensity > 20000) && decide (emissionIntensityMicroKg > 320000)

/-- Source: Portaria 203/2021 [decreto] art. 2-A n.º 1 (vigor 2026-06-27). A demonstration for year `y` (≥ 2026)
is timely and well-founded: filed by 1 September of `y`, at least the three most recent years of data, verified by an
independent expert (art. 3 n.º 3), and criteria met. -/
def demonstrationOk (y : Nat) (filed : Date) (dataYears : Nat) (verified : Bool) (ti : Rate) (ei : Int) : Bool :=
  decide (2026 ≤ y) && decide (filed ≤ ⟨y, 9, 1⟩) && decide (3 ≤ dataYears) && verified &&
    newSectorCriteria ti ei

/-- Source: Portaria 203/2021 [decreto] art. 2-A n.º 3-5 (vigor 2026-06-27). First cost year for which a sector
approved by the Commission on `approval` (own demonstration, n.º 3, or another Member State's, n.º 4) may apply:
approval by 30 March of t → support of year t-1; later → candidate in t+1, i.e. costs of year t. -/
def firstCostYear (approval : Date) : Nat :=
  if approval ≤ ⟨approval.y, 3, 30⟩ then approval.y - 1 else approval.y

/-- Alternative reading of art. 2-A n.º 5: "(t+1)" as a cost year. -/
def firstCostYearUniform (approval : Date) : Nat :=
  if approval ≤ ⟨approval.y, 3, 30⟩ then approval.y - 1 else approval.y + 1

theorem art2A_readings_differ (a : Date) :
    (firstCostYear a ≠ firstCostYearUniform a ↔ ¬ a ≤ ⟨a.y, 3, 30⟩) ∧
    (¬ a ≤ ⟨a.y, 3, 30⟩ → firstCostYearUniform a = firstCostYear a + 1) := by
  unfold firstCostYear firstCostYearUniform
  by_cases h : a ≤ ⟨a.y, 3, 30⟩ <;> simp [h]

/-- An approval on 30 March of t leaves 31 days to apply for the costs of t-1 (art. 3 n.º 1 deadline 30 April). -/
theorem art2A_cutoff_window (t : Nat) :
    Date.toDays ⟨t, 4, 30⟩ = Date.toDays ⟨t, 3, 30⟩ + 31 := by
  simp [Date.toDays]

/-! ## Art. 3 — submission -/

/-- Source: Portaria 203/2021 [decreto] art. 3 n.º 1 (vigor 2026-06-27). Deadline for costs of year t: 30 April of
t+1, inclusive. -/
def submissionDeadline (t : Nat) : Date := ⟨t + 1, 4, 30⟩

/-- Source: Portaria 203/2021 [decreto] art. 3 n.º 1 (vigor 2026-06-27). Submission on time (inclusive). -/
def onTime (t : Nat) (sub : Date) : Bool := decide (sub ≤ submissionDeadline t)

/-- Source: Portaria 203/2021 [decreto] art. 3 n.º 3 (vigor 2026-06-27). A document is admitted only if validated by
a TOC or ROC, or by an accredited verifier (Reg. 2018/2067), and sent to the Fundo. -/
def documentAdmitted (byTocOrRoc byAccreditedVerifier sentToFundo : Bool) : Bool :=
  (byTocOrRoc || byAccreditedVerifier) && sentToFundo

/-- Submission channel. -/
inductive Channel | electronic | registeredMail
  deriving DecidableEq, Repr

/-- Source: Portaria 203/2021 [decreto] art. 3 n.º 2, 4 (vigor 2026-06-27). Electronic is the rule; registered mail
only on proven impossibility not attributable to the candidate. -/
def channelAllowed (ch : Channel) (impossibilityProven notImputable : Bool) : Bool :=
  match ch with
  | .electronic => true
  | .registeredMail => impossibilityProven && notImputable

/-! ## Art. 4 — energy audit -/

/-- One audit recommendation: payback in months, proportionate costs, applied. -/
structure Recommendation where
  paybackMonths : Nat
  proportionate : Bool
  applied : Bool

structure AuditCase where
  /-- Whether DL 68-A/2015 art. 12 n.º 1 obliges an audit (input). -/
  auditApplies : Bool
  /-- IAPMEI PME certificate submitted (n.º 6). -/
  pmeCertificate : Bool
  recs : List Recommendation
  /-- Share of electricity from carbon-free sources, milli-percent. -/
  carbonFreeShare : Rate
  aid : Cents
  investGhg : Cents
  ghgWellBelowBenchmark : Bool
  investSystem : Cents
  systemCostReductionShown : Bool

/-- Source: Portaria 203/2021 [decreto] art. 4 n.º 2 a) (vigor 2026-06-27). Every recommendation with payback ≤ 3
years and proportionate costs is applied. -/
def optA (c : AuditCase) : Bool :=
  c.recs.all fun r => !(r.paybackMonths ≤ 36 && r.proportionate) || r.applied

/-- Source: Portaria 203/2021 [decreto] art. 4 n.º 2 b) (vigor 2026-06-27). At least 30 % carbon-free electricity. -/
def optB (c : AuditCase) : Bool := decide (c.carbonFreeShare ≥ 30000)

/-- Source: Portaria 203/2021 [decreto] art. 4 n.º 2 c) (vigor 2026-06-27). ≥ 50 % of the aid in substantial GHG
reductions well below the CELE benchmark. -/
def optC (c : AuditCase) : Bool := decide (2 * c.investGhg ≥ c.aid) && c.ghgWellBelowBenchmark

/-- Source: Portaria 203/2021 [decreto] art. 4 n.º 2 d), n.º 3 (vigor 2026-06-27). ≥ 50 % of the aid in new or
modernised assets shown to reduce electricity-system costs. -/
def optD (c : AuditCase) : Bool := decide (2 * c.investSystem ≥ c.aid) && c.systemCostReductionShown

/-- Source: Portaria 203/2021 [decreto] art. 4 n.º 1, 2, 5, 6 (vigor 2026-06-27). The audit condition: either
non-coverage proven by the PME certificate, or one of a)–d); otherwise no aid (n.º 5). -/
def auditConditionOk (c : AuditCase) : Bool :=
  (!c.auditApplies && c.pmeCertificate) || optA c || optB c || optC c || optD c

/-- Source: Portaria 203/2021 [decreto] art. 4 n.º 4 (vigor 2026-06-27). Investments under the plan to be carried
out within three years of the grant of aid. -/
def investmentDeadline (concession : Date) : Date := addYears concession 3

/-- n.º 2 a) holds with nothing applied when every recommendation pays back in more than three years. -/
theorem optA_vacuous_long_payback (c : AuditCase) (h : ∀ r ∈ c.recs, 36 < r.paybackMonths) : optA c = true := by
  unfold optA
  rw [List.all_eq_true]
  intro r hr
  have := h r hr
  simp
  omega

/-! ## Arts. 5–6 — instruction and decision periods -/

/-- Source: Portaria 203/2021 [decreto] art. 5 n.º 1, 3 (vigor 2026-06-27). Admission check: 20 days from the
submission deadline, suspended while the candidate's reply period (at most 10 days) runs. -/
def admissionDeadline (c : Nat → Bool) (deadlineDay replyDays : Nat) : Nat :=
  addC c deadlineDay (20 + min replyDays 10)

/-- Source: Portaria 203/2021 [decreto] art. 5 n.º 2 (vigor 2026-06-27). DGEG opinion on art. 4 n.º 2 a)/d): 10 days. -/
def dgegAdmissionOpinionDeadline (c : Nat → Bool) (consulted : Nat) : Nat := addC c consulted 10

/-- Source: Portaria 203/2021 [decreto] art. 5 n.º 3 (vigor 2026-06-27). The application is rejected outright if the
candidate does not reply within 10 days of the request. -/
def liminarRejection (c : Nat → Bool) (request : Nat) (reply : Option Nat) : Bool :=
  match reply with
  | none => true
  | some d => decide (addC c request 10 < d)

/-- Source: Portaria 203/2021 [decreto] art. 6 n.º 1, 3 (vigor 2026-06-27). Decision: 70 days from notification of
admission, suspended by requests for at most 15 days. -/
def decisionDeadline (c : Nat → Bool) (admissionNotified suspension : Nat) : Nat :=
  addC c admissionNotified (70 + min suspension 15)

/-- Source: Portaria 203/2021 [decreto] art. 6 n.º 2 (vigor 2026-06-27). DGEG opinion on art. 4 n.º 2 a)/d): 30 days. -/
def dgegDecisionOpinionDeadline (c : Nat → Bool) (madeAvailable : Nat) : Nat := addC c madeAvailable 30

theorem admission_at_most_30 (c : Nat → Bool) (d r : Nat) :
    admissionDeadline c d r ≤ addC c d 30 :=
  addC_mono_k c d (by omega)

theorem decision_at_most_85 (c : Nat → Bool) (n s : Nat) :
    decisionDeadline c n s ≤ addC c n 85 :=
  addC_mono_k c n (by omega)

/-- If DGEG gets the file on the day of admission, its 30-day opinion falls within the 70-day decision period. -/
theorem dgeg_opinion_within_decision (c : Nat → Bool) (n s : Nat) :
    dgegDecisionOpinionDeadline c n ≤ decisionDeadline c n s :=
  addC_mono_k c n (by omega)

/-! ## Art. 7 — maximum aid -/

/-- Source: Portaria 203/2021 [decreto] art. 7 n.º 4 (vigor 2026-06-27). Aid intensity in milli-percent: 80 % for
quadro 1, 75 % for quadro 2 and for sectors added under art. 2-A; none otherwise. -/
def aidIntensity : Sector → Option Rate
  | .q1 => some 80000
  | .q2 => some 75000
  | .art2A => some 75000
  | .other => none

/-- Source: Portaria 203/2021 [anexo4] art. Anexo IV n.º 1 a) (vigor 2026-06-27). Amax_t = Ai × C_t × P_{t-1} × E ×
AO_t, raw exact product (cents × 10⁻¹⁷: Ai milli-%, C and E in 10⁻⁶ units, P in cents/t, AO in t). -/
def maxAidBenchmarkRaw (ai : Rate) (c p e ao : Int) : Int := ai * c * p * e * ao

/-- Source: Portaria 203/2021 [anexo4] art. Anexo IV n.º 1 b) (vigor 2026-06-27). Amax_t = Ai × C_t × P_{t-1} × EF ×
AEC_t, raw exact product (cents × 10⁻¹⁶: Ai and EF in milli-%, C in 10⁻⁶ tCO2/MWh, P in cents/t, AEC in MWh). -/
def maxAidFallbackRaw (ai : Rate) (c p ef aec : Int) : Int := ai * c * p * ef * aec

/-- Source: Portaria 203/2021 [decreto] art. 7 n.º 1, 2, 4 (vigor 2026-06-27). Max aid (raw) of an installation:
annex IV formula with the art. 7 intensity; `none` for an ineligible sector. -/
def maxAidRaw (s : Sector) (benchmarkApplies : Bool) (c p e ef ao aec : Int) : Option Int :=
  (aidIntensity s).map fun ai =>
    if benchmarkApplies then maxAidBenchmarkRaw ai c p e ao else maxAidFallbackRaw ai c p ef aec

/-- For equal inputs a quadro 1 installation gets exactly 16/15 of a quadro 2 one. -/
theorem q1_vs_q2_amount (b : Bool) (c p e ef ao aec : Int) (x y : Int)
    (hx : maxAidRaw .q1 b c p e ef ao aec = some x) (hy : maxAidRaw .q2 b c p e ef ao aec = some y) :
    15 * x = 16 * y := by
  cases b <;>
  simp [maxAidRaw, aidIntensity, maxAidBenchmarkRaw, maxAidFallbackRaw] at hx hy <;>
  subst hx hy <;> simp only [Int.mul_assoc] <;> omega

/-! ## Art. 9-A — ex-post check -/

/-- Source: Portaria 203/2021 [decreto] art. 9-A n.º 1 (vigor 2026-06-27). Proof of the investment plan due within
three years after payment of the total aid. -/
def proofDeadline (fullPayment : Date) : Date := addYears fullPayment 3

/-- Source: Portaria 203/2021 [decreto] art. 9-A n.º 2 (vigor 2026-06-27). ApC assesses the proof within 30 days. -/
def assessmentDeadline (c : Nat → Bool) (submitted : Nat) : Nat := addC c submitted 30

/-- Source: Portaria 203/2021 [decreto] art. 9-A n.º 3 (vigor 2026-06-27). No proof, or insufficient proof, triggers
restitution under art. 11 n.º 2. -/
def expostRestitution (proofGiven sufficient : Bool) : Bool := !(proofGiven && sufficient)

/-- Since the aid is granted before it is paid, the proof deadline never precedes the investment deadline. -/
theorem proof_after_investment (concession payment : Date) (h : concession ≤ payment) :
    investmentDeadline concession ≤ proofDeadline payment :=
  addYears_mono _ _ 3 h

/-! ## Art. 10 — cumulation -/

/-- Source: Portaria 203/2021 [decreto] art. 10 n.º 2, 3 (vigor 1900-01-01). Aid to pay = A minus the ISP exemption
(CIEC art. 89 n.º 1 f)), never below 50 % of A (rounded up to the cent). -/
def netAid (a isp : Cents) : Cents := max (a - isp) ((a + 1) / 2)

/-- Source: Portaria 203/2021 [decreto] art. 10 n.º 5 (vigor 1900-01-01). The common part of expenses eligible
under other aid gets the most favourable ceiling. -/
def commonPartCap (capHere capOther : Cents) : Cents := max capHere capOther

theorem netAid_floor (a isp : Cents) : a ≤ 2 * netAid a isp := by
  unfold netAid Cents at *; omega

theorem netAid_le (a isp : Cents) (ha : 0 ≤ a) (hi : 0 ≤ isp) : netAid a isp ≤ a := by
  unfold netAid Cents at *; omega

/-- Cliff: once the exemption reaches half the aid, further exemption no longer reduces the payment. -/
theorem netAid_flat (a isp : Cents) (h : a ≤ 2 * isp) : netAid a isp = (a + 1) / 2 := by
  unfold netAid Cents at *; omega

/-! ## Art. 11 — false declarations -/

/-- Source: Portaria 203/2021 [decreto] art. 11 n.º 1 (vigor 1900-01-01). After false declarations or omission found
for year `f`, access is barred for every year from `f` to the end of the aid period (2030, art. 2 n.º 5). -/
def barred (f y : Nat) : Bool := f ≤ y && coveredCostYear y

/-- Source: Portaria 203/2021 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Restitution to the Fundo within 30 days of
the Fundo's notification. -/
def restitutionDeadline (c : Nat → Bool) (notified : Nat) : Nat := addC c notified 30

theorem barred_until_2030 (f y : Nat) (h : barred f y = true) : y ≤ 2030 := by
  simp [barred, coveredCostYear] at h; omega

/-! ## Art. 12 — report on the budget -/

/-- Source: Portaria 203/2021 [decreto] art. 12 n.º 3 (vigor 2026-06-27). A report is published when the aid budget
exceeds 25 % of the auction revenue (strict). -/
def reportRequired (budget auctionRevenue : Cents) : Bool := decide (budget * 100 > auctionRevenue * 25)

theorem reportRequired_iff (b r : Cents) : reportRequired b r = true ↔ r < 4 * b := by
  unfold reportRequired Cents at *; simp; omega

end Law.Acts.Portaria_203_2021.P007
