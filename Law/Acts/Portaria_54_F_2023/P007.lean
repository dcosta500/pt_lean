import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 54-F/2023 batch 007: operational programmes of fruit-and-vegetable producer organisations (OP)

## Articles formalized
* art. 4 (eligibility a)–c); recognised products must be *more than* 50 % of the value of the typology),
* art. 7 (12-month reference period inside [1 Jan Y−3, 31 Dec Y−1]; one justified change; VPC deemed 65 % / 85 %
  of the three-period mean after a fall of at least 35 %),
* art. 9 (n.º 5: ≥ 15 % environment/climate spending, ≥ 3 such actions, ≥ 2 % for objective d); n.º 6 free-distribution
  withdrawals ≤ 1/3; n.º 7 replanting B.1.15.2 ≤ 20 %; n.º 8 agri-environment commitments count as actions when ≥ 80 %
  of members are bound; n.º 10 majority of producer members present),
* art. 10 (duration 3–7 years, calendar-year periods), art. 12 (2 % overhead, 40 013,38 € per technician at 100 %,
  4 001,34 € per external action with a 10 % external share, 10 % certification),
* art. 14 (mutual funds: 20 / 16 / 8 % in years 1 / 2 / 3, nothing later), art. 15 (n.º 4–6: packaging, 80 % of mean
  market price, EU share 50 % → 100 % for withdrawals ≤ 5 % of the 3-year mean volume and free distribution),
* art. 21 (no indemnity below 20 % for calamity-only cover; overcompensation cap 100 %; pest-loss conditions),
* art. 25 (general obligations; asset holding = the shorter of fiscal depreciation and 5 years),
* art. 27 (submission by 30 September of the year before, required elements and assembly minutes),
* art. 30 (≤ 10 working days to supplement; decision by 31 Dec, exceptionally 20 Jan with eligibility from 1 Jan),
* art. 32 (current-year changes: fund +25 % / −40 %, at most 3 by 31 Oct except withdrawals/environment, decision in
  30 working days and by 31 Dec, ≤ 60 % content change, only increases after an advance),
* art. 33 (next-year changes: duration 3–7, at most 2 per year by 30 Sept, decision by 31 Dec or 20 Jan),
* art. 34 (merger: +50 % / −20 % of the original funds, EU limit 50 % → 60 %, request by 30 Sept of the merger year),
* art. 36 (payment request by 15 Feb; late acceptance; deferred spending by 30 April; penultimate-year evaluation),
* art. 37 (advance ≤ 80 % with guarantee ≥ advance), art. 38 (partial requests in April/July/October, ≤ 80 %),
* art. 39 (payment by 15 Oct; guarantee released within 60 days; partial payments by the end of the 3rd month),
* art. 41 (force majeure: 30 working days), art. 42 n.º 2 (deviation bands < 10 % / 10–50 % / > 50 %),
* art. 46 (forecast communication with the submission, or by 15 October), art. 47 (2023/2024 transitional windows).

## Modelling choices and readings
* Money in cents (`Nat`); percentages compared exactly by cross-multiplication, no rounding (the portaria gives none).
* Working days: `Law.Prazos` national calendar `pt.biz`, start day excluded (days are `Date.toDays` numbers).
* art. 7 n.º 1: the reference period is a 12-month window starting on the 1st of a month (`refStartOk`); the text
  allows any window lying inside the 36 months, so 25 starting months are possible (`ref_start_count`).
* art. 7 n.º 6: a) "não imputáveis" and b) disasters "não imputáveis" overlap (b ⊂ a); b) is applied as the special
  rule. The three-period mean is an input.
* art. 12 n.º 2 "considerando uma afetação a 100 %" read as proportional to the allocation (percent).
* art. 14 n.º 3 «uma única vez»: reading A (one claim) and reading B (one fund creation, support in each of years 1–3,
  which n.º 2 and n.º 4 presuppose) differ (`mutual_readings_differ`); B is the default (`mutualEligibleB`).
* art. 21 n.º 2: the payable indemnity is reduced so that indemnity + other compensation ≤ loss of income.
* art. 42 n.º 2 does not say what the deviation is a percentage of; base = amount apurado (`dev42`) and base = amount
  solicitado (`dev42S`) are both encoded and shown to differ (`dev42_readings_differ`). A deviation is the excess of
  the claimed over the established amount (zero if none).
* art. 39 n.º 4: "último dia do terceiro mês seguinte ao da receção" = last day of month (m + 3).

## Notes (not findings)
* art. 7 n.º 6 b) creates a cliff: a product whose value fell by just under 35 % keeps its (lower) real value, one that
  fell by exactly 35 % through a disaster is deemed at 85 % (`disaster_cliff`); in every case the deemed value is at
  least the real one (`deemed_ge_actual`). This is the design of the cited EU rule.
* art. 7 n.º 4 «tendo em conta o disposto no 7.º da Portaria n.º 298/2019» omits "artigo": drafting slip.
* art. 12: 4 001,34 € is 10 % of 40 013,38 € rounded to the cent (`external_is_tenth`).
* art. 32 n.º 2: for a request made by 31 October, the 30 working days always end before 31 December in 2024–2030
  (`decision32_before_dec31`), so «e até 31 de dezembro» never binds for timely requests.
* art. 32 n.º 5 repeats the bounds of n.º 1 b)–c) (`n5_eq_n1`). art. 33 n.º 1 a) uses the same 3–7 years as art. 10
  (`change33_keeps_art10`).
* art. 30 n.º 6 / art. 33 n.º 3: exceptional decisions up to 20 Jan make spending eligible from 1 Jan, i.e. up to 19
  days before the decision (`retro_eligibility`): explicit in the text.
* art. 34 n.º 3 «Os pedidos referidos no número anterior» names only the n.º 2 request; the n.º 1 merger requests have
  no stated deadline here. Not a rule conflict.
* art. 42 n.º 2: the payment is never negative under either reading (`pay42_nonneg_floor`); just above 50 % it drops
  from half the established amount to nothing (`pay42_cliff_50`), the stated penalty design.

## Findings
None.

## Left out
art. 4 n.º 3–4 and art. 9 n.º 1–4, 9 (definitional/organisational extensions); the EU-level ceilings (Reg. 2021/2115
art. 52, Reg. 2022/126 annexes V and VII) are parameters; art. 25 n.º 2 and the annex II commitments; art. 42 n.º 1
(sends to other acts).
-/

namespace Law.Acts.Portaria_54_F_2023.P007

open Law Law.Prazos

/-! ## art. 4 — beneficiaries -/

/-- Source: Portaria 54-F/2023 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Recognised products must represent more
than 50 % of the value of the products covered by the intervention typology. -/
def recognisedShareOk (recognisedValue typologyValue : Nat) : Bool := decide (2 * recognisedValue > typologyValue)

/-- Source: Portaria 54-F/2023 [decreto] art. 4 n.º 1 (vigor 1900-01-01). An OP is a beneficiary if recognised for
fruit and vegetables (a), constitutes an operational fund (b) and has an approved programme (c); n.º 2 applies per
typology applied for. -/
def beneficiary (recognisedFV fundConstituted programmeApproved : Bool) (recognisedValue typologyValue : Nat) : Bool :=
  recognisedFV && fundConstituted && programmeApproved && recognisedShareOk recognisedValue typologyValue

/-- Exactly half is not enough. -/
theorem half_not_enough (v : Nat) : recognisedShareOk v (2 * v) = false := by
  simp [recognisedShareOk]

/-! ## art. 7 — reference period and VPC -/

/-- Source: Portaria 54-F/2023 [decreto] art. 7 n.º 1 (vigor 2025-01-04). A 12-month reference period starting on
the 1st of month `m` of year `y` must start on or after 1 Jan of the 3rd year before the aid year `Y` and end by
31 Dec of the year before. Months are counted as `y*12 + (m-1)`. -/
def refStartOk (aidYear y m : Nat) : Bool :=
  1 ≤ m && m ≤ 12 && decide ((aidYear - 3) * 12 ≤ y * 12 + (m - 1)) &&
    decide (y * 12 + (m - 1) + 11 ≤ (aidYear - 1) * 12 + 11)

/-- 25 admissible starting months (Jan Y−3 … Jan Y−1), e.g. for aid year 2026. -/
theorem ref_start_count :
    ((List.range 5).flatMap (fun dy => (List.range 13).filter (fun m => refStartOk 2026 (2022 + dy) m))).length = 25 := by
  decide

/-- Source: Portaria 54-F/2023 [decreto] art. 7 n.º 2 (vigor 2025-01-04). During a programme the reference period
can be changed only once, and only in justified and proven conditions. -/
def refChangeAllowed (previousChanges : Nat) (justifiedAndProven : Bool) : Bool :=
  justifiedAndProven && previousChanges == 0

/-- Cause of a fall in the value of a product (art. 7 n.º 6). -/
inductive FallCause | imputable | notImputable | disaster
  deriving DecidableEq, Repr

/-- Source: Portaria 54-F/2023 [decreto] art. 7 n.º 6 (vigor 2025-01-04). If the value of a product fell by at least
35 % against the mean of the three previous 12-month periods, the VPC is deemed 65 % of that mean (a: cause not
imputable to the OP) or 85 % (b: natural disaster, climatic event, plant disease or pest, not imputable); otherwise the
actual value counts. Mean and value in cents; the deemed values are floored to the cent. -/
def deemedVPC (actual mean : Nat) (cause : FallCause) : Nat :=
  if 100 * actual ≤ 65 * mean then
    match cause with
    | .imputable => actual
    | .notImputable => 65 * mean / 100
    | .disaster => 85 * mean / 100
  else actual

/-- The deemed value never falls below the actual value. -/
theorem deemed_ge_actual (actual mean : Nat) (c : FallCause) : actual ≤ deemedVPC actual mean c := by
  unfold deemedVPC; split
  · cases c <;> simp <;> omega
  · exact Nat.le_refl _

/-- Cliff: a fall of 34 % keeps 66, a disaster fall of exactly 35 % is deemed at 85. -/
theorem disaster_cliff : deemedVPC 66 100 .disaster = 66 ∧ deemedVPC 65 100 .disaster = 85 := by decide

/-! ## art. 9 — content of the programme -/

/-- Inputs of a programme's spending structure (cents) and actions. -/
structure Programme where
  total : Nat
  envClimate : Nat          -- spending on objectives e) and f) of art. 46 Reg. 2021/2115
  envActions : Nat          -- actions linked to e) and f)
  objD : Nat                -- spending on objective d)
  freeDistWithdrawal : Nat  -- B.1.16 withdrawals for free distribution
  replanting : Nat          -- B.1.15.2
  agriEnvCommitments : Nat  -- commitments under chapter IV title III Reg. 2021/2115
  members : Nat
  membersCommitted : Nat
  deriving Repr

/-- Source: Portaria 54-F/2023 [decreto] art. 9 n.º 8 (vigor 2026-05-21). When at least 80 % of members are bound by
agri-environment-climate commitments, each commitment counts as an action for n.º 5 b). -/
def countedActions (p : Programme) : Nat :=
  if 100 * p.membersCommitted ≥ 80 * p.members then p.envActions + p.agriEnvCommitments else p.envActions

/-- Source: Portaria 54-F/2023 [decreto] art. 9 n.º 5 (vigor 2026-05-21). Also n.º 6 and 7: ≥ 15 % on objectives
e)–f), ≥ 3 such actions, ≥ 2 % on objective d), free-distribution withdrawals ≤ 1/3, replanting B.1.15.2 ≤ 20 %. -/
def programmeOk (p : Programme) : Bool :=
  decide (100 * p.envClimate ≥ 15 * p.total) && decide (countedActions p ≥ 3) &&
  decide (100 * p.objD ≥ 2 * p.total) && decide (3 * p.freeDistWithdrawal ≤ p.total) &&
  decide (100 * p.replanting ≤ 20 * p.total)

/-- Source: Portaria 54-F/2023 [decreto] art. 9 n.º 10 (vigor 2026-05-21). Deliberations on programmes are taken by
majority of the votes of producer members present. -/
def assemblyApproves (votesFor present : Nat) : Bool := decide (2 * votesFor > present)

/-- n.º 8: with 80 % of members bound, three commitments alone satisfy n.º 5 b). -/
theorem commitments_suffice (p : Programme) (h : 100 * p.membersCommitted ≥ 80 * p.members)
    (hc : 3 ≤ p.agriEnvCommitments) : countedActions p ≥ 3 := by
  unfold countedActions; simp [h]; omega

/-! ## art. 10 and art. 33 n.º 1 a) — duration -/

/-- Source: Portaria 54-F/2023 [decreto] art. 10 (vigor 1900-01-01). Programmes last 3 to 7 years, executed in
calendar-year periods (1 Jan – 31 Dec). -/
def durationOk (years : Nat) : Bool := 3 ≤ years && years ≤ 7

/-- Source: Portaria 54-F/2023 [decreto] art. 10 (vigor 1900-01-01). Annual execution period of year `y`. -/
def executionPeriod (y : Nat) : Date × Date := (⟨y, 1, 1⟩, ⟨y, 12, 31⟩)

/-- Source: Portaria 54-F/2023 [decreto] art. 33 n.º 1 a) (vigor 2026-09-12). Extension or reduction of the duration
for the next year must keep 3–7 years and be coherent with the approved content. -/
def durationChangeOk (newYears : Nat) (coherent : Bool) : Bool :=
  coherent && 3 ≤ newYears && newYears ≤ 7

theorem change33_keeps_art10 (n : Nat) : durationChangeOk n true = durationOk n := by
  simp [durationChangeOk, durationOk]

/-! ## art. 12 — overheads and technical assistance -/

/-- Source: Portaria 54-F/2023 [decreto] art. 12 n.º 1 (vigor 2025-01-04). Flat rate for staff and administrative
costs up to 2 % of the approved operational fund. -/
def overheadOk (overhead fund : Nat) : Bool := decide (100 * overhead ≤ 2 * fund)

/-- Source: Portaria 54-F/2023 [decreto] art. 12 n.º 2 (vigor 2025-01-04). Annual cap per OP technician:
40 013,38 € at 100 % allocation, read as proportional to the allocation (percent). -/
def technicianCap (allocationPct : Nat) : Nat := 4001338 * allocationPct / 100

/-- Source: Portaria 54-F/2023 [decreto] art. 12 n.º 3 (vigor 2025-01-04). External qualified staff: occasional and
time-limited, justified added value, ≤ 4 001,34 € per action per technician or entity, external total ≤ 10 % of the
programme's qualified-staff spending. -/
def externalOk (justified : Bool) (perAction externalTotal staffTotal : Nat) : Bool :=
  justified && decide (perAction ≤ 400134) && decide (10 * externalTotal ≤ staffTotal)

/-- Source: Portaria 54-F/2023 [decreto] art. 12 n.º 4 (vigor 2025-01-04). Certification (B.1.8.5 + B.1.8.6) ≤ 10 %
of total programme spending. -/
def certificationOk (certification total : Nat) : Bool := decide (10 * certification ≤ total)

theorem external_is_tenth : (4001338 + 5) / 10 = 400134 := by decide

/-! ## art. 14 — mutual funds -/

/-- Source: Portaria 54-F/2023 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Also n.º 4. Eligible administrative
costs ≤ 20 %, 16 %, 8 % of the OP's contribution to the fund capital in its 1st, 2nd, 3rd year; none afterwards
(n.º 3). -/
def mutualCap (fundYear contribution : Nat) : Nat :=
  match fundYear with
  | 1 => 20 * contribution / 100
  | 2 => 16 * contribution / 100
  | 3 => 8 * contribution / 100
  | _ => 0

/-- Source: Portaria 54-F/2023 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Reading A: support "uma única vez" = one
claim, within the first three years. -/
def mutualEligibleA (previousClaims fundYear : Nat) : Bool :=
  previousClaims == 0 && 1 ≤ fundYear && fundYear ≤ 3

/-- Source: Portaria 54-F/2023 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Reading B: one fund creation supported,
in each of its first three years (as n.º 2 and n.º 4 presuppose). -/
def mutualEligibleB (fundYear : Nat) : Bool := 1 ≤ fundYear && fundYear ≤ 3

theorem mutual_readings_differ : mutualEligibleA 1 2 = false ∧ mutualEligibleB 2 = true := by decide

theorem mutual_cap_antitone (c : Nat) :
    mutualCap 3 c ≤ mutualCap 2 c ∧ mutualCap 2 c ≤ mutualCap 1 c ∧ ∀ y, 4 ≤ y → mutualCap y c = 0 := by
  refine ⟨by simp [mutualCap]; omega, by simp [mutualCap]; omega, ?_⟩
  intro y hy
  match y, hy with
  | n + 4, _ => rfl

/-! ## art. 15 — market withdrawals -/

/-- Source: Portaria 54-F/2023 [decreto] art. 15 n.º 4 (vigor 2025-01-04). Packaging of withdrawn produce for free
distribution in packs under 25 kg net is eligible up to the cost cap of annex VII Reg. 2022/126 (parameter). -/
def packagingEligible (packNetGrams cost annexCap : Nat) : Nat :=
  if packNetGrams < 25000 then min cost annexCap else 0

/-- Source: Portaria 54-F/2023 [decreto] art. 15 n.º 5 (vigor 2025-01-04). For annex V products, packaging plus
withdrawal support ≤ 80 % of the mean "ex-OP" fresh market price of the last three years. -/
def withdrawalSupportOk (packaging support meanPrice : Nat) : Bool :=
  decide (100 * (packaging + support) ≤ 80 * meanPrice)

/-- Source: Portaria 54-F/2023 [decreto] art. 15 n.º 6 (vigor 2025-01-04). The EU share (percent) rises from 50 % to
100 % for withdrawals not exceeding 5 % of the 3-year mean marketed volume and sent to free distribution. -/
def withdrawalEUShare (withdrawnVol meanVol : Nat) (freeDistribution : Bool) : Nat :=
  if freeDistribution && 100 * withdrawnVol ≤ 5 * meanVol then 100 else 50

/-! ## art. 21 — crop insurance indemnities -/

/-- Source: Portaria 54-F/2023 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Also n.º 2. No indemnity for losses
below 20 % of the insured value when the producer chose only calamity-type climatic cover; indemnity plus other
compensation for the risk may not exceed 100 % of the income loss. -/
def indemnity (loss insuredValue incomeLoss gross otherComp : Nat) (calamityOnly : Bool) : Nat :=
  if calamityOnly && 100 * loss < 20 * insuredValue then 0 else min gross (incomeLoss - otherComp)

/-- Source: Portaria 54-F/2023 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Following SNAA advice is impossible when
persistent rain makes treatments ineffective or waterlogging prevents machines. -/
def snaaImpossible (persistentRainIneffective waterlogged : Bool) : Bool := persistentRainIneffective || waterlogged

/-- Source: Portaria 54-F/2023 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Pest/disease losses are indemnified only
with proof of correct phytosanitary records and of compliance with SNAA advice whenever possible. -/
def pestLossIndemnifiable (recordsProved snaaComplied rain waterlogged : Bool) : Bool :=
  recordsProved && (snaaComplied || snaaImpossible rain waterlogged)

theorem no_overcompensation (l iv il g o : Nat) (c : Bool) : indemnity l iv il g o c + o ≤ max il o := by
  unfold indemnity; split <;> omega

/-! ## art. 25 — general obligations -/

/-- Source: Portaria 54-F/2023 [decreto] art. 25 n.º 1 (vigor 2026-08-26). The non-revoked obligations b), d), e), f),
j), k), l), m), n) (h) separately). -/
def obligationsMet (b d e f j k l m n : Bool) : Bool := b && d && e && f && j && k && l && m && n

/-- Source: Portaria 54-F/2023 [decreto] art. 25 n.º 1 h) (vigor 2026-08-26). Assets are kept until the end of the
fiscal depreciation period or for at least 5 years, whichever is shorter (months). -/
def holdingMonths (depreciationMonths : Nat) : Nat := min depreciationMonths 60

theorem holding_le_five_years (d : Nat) : holdingMonths d ≤ 60 := Nat.min_le_right _ _

/-! ## art. 27 and art. 47 n.º 3 — submission -/

/-- Source: Portaria 54-F/2023 [decreto] art. 27 n.º 1 (vigor 2026-09-12). Programmes are submitted to DGADR by
30 September of the year before execution starts. -/
def programmeDeadline (execYear : Nat) : Date := ⟨execYear - 1, 9, 30⟩

/-- Source: Portaria 54-F/2023 [decreto] art. 27 n.º 2 (vigor 2026-09-12). Also n.º 1 and 3. Timely submission with
elements a)–e) and assembly minutes on presentation, content and finances. -/
def submissionOk (execYear : Nat) (submitted : Date) (a b c d e : Bool) (minutesPres minutesContent minutesFin : Bool) :
    Bool :=
  decide (submitted ≤ programmeDeadline execYear) && a && b && c && d && e &&
    minutesPres && minutesContent && minutesFin

/-- Source: Portaria 54-F/2023 [decreto] art. 47 n.º 3 (vigor 2023-09-22). For programmes starting in 2024 the
art. 27 n.º 1 deadline runs to 13 October 2023. -/
def deadline2024 : Date := ⟨2023, 10, 13⟩

theorem extension_2024 : programmeDeadline 2024 < deadline2024 := by decide

/-! ## art. 30 — analysis and decision -/

/-- Source: Portaria 54-F/2023 [decreto] art. 30 n.º 2 (vigor 2025-01-04). DGADR grants at most 10 working days to
supply missing elements; returns the latest admissible end (day number). -/
def supplyDeadline (request : Date) (grantedWorkingDays : Nat) : Nat :=
  addC pt.biz request.toDays (min grantedWorkingDays 10)

/-- Source: Portaria 54-F/2023 [decreto] art. 30 n.º 5 (vigor 2025-01-04). Also n.º 6. Decision notified by 31 Dec of
the submission year; exceptionally (justified) by 20 Jan of the next year. -/
def decisionDeadline (submissionYear : Nat) (exceptional : Bool) : Date :=
  if exceptional then ⟨submissionYear + 1, 1, 20⟩ else ⟨submissionYear, 12, 31⟩

/-- Source: Portaria 54-F/2023 [decreto] art. 30 n.º 6 (vigor 2025-01-04). In the exceptional case spending may be
eligible from 1 Jan of the year after submission. -/
def eligibilityStart (submissionYear : Nat) : Date := ⟨submissionYear + 1, 1, 1⟩

theorem retro_eligibility (y : Nat) :
    (decisionDeadline y true).toDays - (eligibilityStart y).toDays = 19 := by
  simp [decisionDeadline, eligibilityStart, Date.toDays]

/-! ## art. 32 — current-year changes -/

/-- Source: Portaria 54-F/2023 [decreto] art. 32 n.º 1 b) (vigor 2025-01-04). Also c). Fund increase up to 25 % or
reduction up to 40 % of the initially approved amount, within art. 6 (`art6Ok`) and, for an increase, with unchanged
global objectives. -/
def fundChangeOk (initial new : Nat) (art6Ok objectivesKept : Bool) : Bool :=
  art6Ok && (if new ≥ initial then objectivesKept && decide (100 * new ≤ 125 * initial)
             else decide (100 * new ≥ 60 * initial))

/-- Source: Portaria 54-F/2023 [decreto] art. 32 n.º 5 (vigor 2025-01-04). Changes affecting the fund are limited to
+25 % or −40 % of the initially approved amount. -/
def fundBoundsN5 (initial new : Nat) : Bool :=
  decide (100 * new ≤ 125 * initial) && decide (100 * new ≥ 60 * initial)

theorem n5_eq_n1 (i n : Nat) : fundChangeOk i n true true = fundBoundsN5 i n := by
  unfold fundChangeOk fundBoundsN5
  by_cases h : n ≥ i
  · simp [h]; omega
  · simp [h]; omega

/-- Source: Portaria 54-F/2023 [decreto] art. 32 n.º 2 (vigor 2025-01-04). Also n.º 3, 4 and 6. A current-year change
request is admissible if made by 31 October, within three per year (not counting withdrawals or environmental
adaptation), with content changes ≤ 60 % of the year's approved value, and, after an advance request, only if it
increases fund and programme. -/
def currentYearChangeAdmissible (year : Nat) (submitted : Date) (previousCounted : Nat) (exemptFromLimit : Bool)
    (contentChanged approvedYear : Nat) (advanceSubmitted increases : Bool) : Bool :=
  decide (submitted ≤ ⟨year, 10, 31⟩) && (exemptFromLimit || decide (previousCounted < 3)) &&
    decide (100 * contentChanged ≤ 60 * approvedYear) && (!advanceSubmitted || increases)

/-- Source: Portaria 54-F/2023 [decreto] art. 32 n.º 2 (vigor 2025-01-04). Decision within 30 working days of the
request and by 31 Dec of the year concerned: the earlier of the two (day numbers). -/
def decision32 (year : Nat) (submitted : Date) : Nat :=
  min (addC pt.biz submitted.toDays 30) (Date.toDays ⟨year, 12, 31⟩)

theorem decision32_before_dec31 :
    ∀ y ∈ [2024, 2025, 2026, 2027, 2028, 2029, 2030],
      addC pt.biz (Date.toDays ⟨y, 10, 31⟩) 30 < Date.toDays ⟨y, 12, 31⟩ := by
  decide +kernel

/-! ## art. 33 — next-year changes -/

/-- Source: Portaria 54-F/2023 [decreto] art. 33 n.º 2 (vigor 2026-09-12). Also n.º 3. At most two next-year change
requests per year, submitted by 30 Sept of the year before; decision by 31 Dec, exceptionally 20 Jan. -/
def nextYearChangeAdmissible (effectYear : Nat) (submitted : Date) (previousThisYear : Nat) : Bool :=
  decide (submitted ≤ ⟨effectYear - 1, 9, 30⟩) && decide (previousThisYear < 2)

/-- Source: Portaria 54-F/2023 [decreto] art. 33 n.º 3 (vigor 2026-09-12). Decision date limit for a next-year
change submitted in `y`. -/
def decision33 (y : Nat) (exceptional : Bool) : Date := decisionDeadline y exceptional

/-! ## art. 34 — mergers -/

/-- Source: Portaria 54-F/2023 [decreto] art. 34 n.º 1 b) (vigor 1900-01-01). Merged programmes may not raise the
total of the original funds by more than 50 % or cut it by more than 20 %. -/
def mergedFundOk (originalTotal mergedFund : Nat) : Bool :=
  decide (100 * mergedFund ≤ 150 * originalTotal) && decide (100 * mergedFund ≥ 80 * originalTotal)

/-- Source: Portaria 54-F/2023 [decreto] art. 34 n.º 2 (vigor 1900-01-01). The 50 % limit of art. 52 n.º 1 Reg.
2022/126 may be raised to 60 % on request when the programme is the first run by an OP resulting from a merger. -/
def mergerAidLimit (requested firstByMergedOP : Bool) : Nat := if requested && firstByMergedOP then 60 else 50

/-- Source: Portaria 54-F/2023 [decreto] art. 34 n.º 3 (vigor 1900-01-01). The request is filed with DGADR by
30 September of the merger year. -/
def mergerRequestTimely (mergerYear : Nat) (submitted : Date) : Bool := decide (submitted ≤ ⟨mergerYear, 9, 30⟩)

/-! ## art. 36 — payment requests -/

/-- Source: Portaria 54-F/2023 [decreto] art. 36 n.º 1 (vigor 2025-01-04). Also n.º 7. Request by 15 Feb of the year
after execution; later only exceptionally, if controls are done and the art. 39 n.º 1 payment date (15 Oct) has not
passed. -/
def paymentRequestAccepted (execYear : Nat) (submitted : Date) (exceptional controlsDone : Bool) : Bool :=
  decide (submitted ≤ ⟨execYear + 1, 2, 15⟩) ||
    (exceptional && controlsDone && decide (submitted ≤ ⟨execYear + 1, 10, 15⟩))

/-- Source: Portaria 54-F/2023 [decreto] art. 36 n.º 5 (vigor 2025-01-04). Programmed but unexecuted spending may be
claimed if not executable by 31 Dec for reasons beyond the OP, executable by 30 April of the next year, and an
equivalent OP contribution stays in the fund. -/
def deferredClaimOk (beyondOPControl executableBy30Apr contributionKept : Bool) : Bool :=
  beyondOPControl && executableBy30Apr && contributionKept

/-- Source: Portaria 54-F/2023 [decreto] art. 36 n.º 4 (vigor 2025-01-04). Also n.º 3. Requests carry the annual
report; for the penultimate programme year also the evaluation report. -/
def requestDocsOk (year lastYear : Nat) (annualReport evaluationReport : Bool) : Bool :=
  annualReport && (year + 1 != lastYear || evaluationReport)

/-! ## art. 37–39 — advances, partial payments, payments -/

/-- Source: Portaria 54-F/2023 [decreto] art. 37 n.º 1 (vigor 2025-01-04). Also n.º 2. Advance ≤ 80 % of the approved
EU assistance, guarantee ≥ advance, requested by the end of the execution period (31 Dec) and before the payment
request. -/
def advanceOk (year : Nat) (advance approvedEU guarantee : Nat) (submitted : Date) (beforePaymentRequest : Bool) : Bool :=
  decide (100 * advance ≤ 80 * approvedEU) && decide (guarantee ≥ advance) &&
    decide (submitted ≤ ⟨year, 12, 31⟩) && beforePaymentRequest

/-- Source: Portaria 54-F/2023 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Also n.º 3. Partial-payment requests in
April, July or October; amount ≤ 80 % of the EU share of spending executed in the period. -/
def partialOk (requestMonth amount euShareExecuted : Nat) : Bool :=
  (requestMonth == 4 || requestMonth == 7 || requestMonth == 10) && decide (100 * amount ≤ 80 * euShareExecuted)

/-- Source: Portaria 54-F/2023 [decreto] art. 39 n.º 1 (vigor 2025-01-04). Payment by 15 Oct of the year after
execution. -/
def paymentDeadline (execYear : Nat) : Date := ⟨execYear + 1, 10, 15⟩

/-- Source: Portaria 54-F/2023 [decreto] art. 39 n.º 3 (vigor 2025-01-04). The advance is deducted and the guarantee
released within 60 calendar days of payment (day numbers). -/
def guaranteeRelease (paymentDay : Nat) : Nat := paymentDay + 60

/-- Source: Portaria 54-F/2023 [decreto] art. 39 n.º 3 (vigor 2025-01-04). Net payment after deducting the advance. -/
def netPayment (established advance : Nat) : Nat := established - advance

/-- Source: Portaria 54-F/2023 [decreto] art. 39 n.º 4 (vigor 2025-01-04). Partial payments by the last day of the
third month after the month of receipt. -/
def partialPaymentDeadline (receipt : Date) : Date :=
  let k := receipt.m + 2           -- 0-based index of month m + 3
  let y := receipt.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

theorem october_request_paid_by_january : partialPaymentDeadline ⟨2026, 10, 5⟩ = ⟨2027, 1, 31⟩ := by decide

/-! ## art. 41 — force majeure -/

/-- Source: Portaria 54-F/2023 [decreto] art. 41 (vigor 1900-01-01). Force majeure is communicated to DGADR with
evidence within 30 working days of the occurrence. -/
def forceMajeureTimely (occurrence communicated : Date) : Bool :=
  decide (communicated.toDays ≤ addC pt.biz occurrence.toDays 30)

/-! ## art. 42 n.º 2 — deviation between claimed and established amounts -/

/-- Source: Portaria 54-F/2023 [decreto] art. 42 n.º 2 (vigor 2026-08-26). Deviation bands with the deviation measured
against the established amount (reading 1): < 10 % full payment; 10–50 % inclusive, reduced by the difference;
> 50 % nothing. -/
def dev42 (claimed established : Nat) : Nat :=
  let d := claimed - established
  if 100 * d < 10 * established then established
  else if 100 * d ≤ 50 * established then established - d
  else 0

/-- Source: Portaria 54-F/2023 [decreto] art. 42 n.º 2 (vigor 2026-08-26). Same bands with the deviation measured
against the claimed amount (reading 2). -/
def dev42S (claimed established : Nat) : Nat :=
  let d := claimed - established
  if 100 * d < 10 * claimed then established
  else if 100 * d ≤ 50 * claimed then established - d
  else 0

theorem dev42_readings_differ : dev42 111 100 = 89 ∧ dev42S 111 100 = 100 := by decide

/-- Under reading 1, a payment in the reduction band is at least half the established amount; never above it. -/
theorem pay42_nonneg_floor (c e : Nat) :
    dev42 c e ≤ e ∧ (dev42 c e = 0 ∨ 2 * dev42 c e ≥ e) := by
  unfold dev42; simp only
  split
  · omega
  · split <;> omega

theorem pay42_cliff_50 : dev42 150 100 = 50 ∧ dev42 151 100 = 0 := by decide

/-! ## art. 46 — forecast communication -/

/-- Source: Portaria 54-F/2023 [decreto] art. 46 n.º 2 (vigor 2025-01-04). Also n.º 1. The forecast for the next year
goes with the programme or change request; for a running programme without a change request, by 15 October. -/
def forecastDeadline (year : Nat) (withSubmission : Option Date) : Date :=
  match withSubmission with
  | some d => d
  | none => ⟨year, 10, 15⟩

/-! ## art. 47 — transitional rules for 2023 -/

/-- Portaria 54-F/2023 publication date (DR n.º 41/2023, 1.º Suplemento, 2023-02-27). -/
def publication : Date := ⟨2023, 2, 27⟩

/-- Source: Portaria 54-F/2023 [decreto] art. 47 n.º 1 (vigor 2023-09-22). For 2023, programmes may be submitted
during 15 working days counted from the day after publication; the decision is notified within 10 working days of
the end of that period (day numbers). -/
def window2023 : Nat × Nat :=
  let e := addC pt.biz publication.toDays 15
  (e, addC pt.biz e 10)

theorem window2023_dates :
    window2023 = (Date.toDays ⟨2023, 3, 20⟩, Date.toDays ⟨2023, 4, 3⟩) := by decide +kernel

end Law.Acts.Portaria_54_F_2023.P007
