import Law.Common
import Law.Prazos.Counting

/-!
# DL 109-H/2021 (Regime das empresas de investimento), anexo, arts. 39-100 (batch 020)

## Articles formalized
* 39: subsidiaries and branches in third countries (90-day procedure, 3-month tacit refusal for branches,
  two managers, new establishments by mere communication, scope of operations, one-month prior notice).
* 46: scope of the remuneration section (small and non-interconnected firms, 6-month entry period,
  12-month compliance period, variable remuneration from the following exercise, individual/consolidated basis).
* 50, 55: risk committee and remuneration committee (100 M EUR four-year average threshold, composition).
* 60, 61, 62: discretionary pension benefits (5 years), at least 50 % in instruments, deferral of 40 % / 60 %
  over 3-5 years, pro rata vesting, 1 000 000 EUR "particularly high" floor.
* 65: exceptions to 60 n.º 2, 61 and 62 (firm thresholds 100 M / 300 M EUR, employee 50 000 EUR and one quarter).
* 66: reporting of employees earning 1 M EUR or more, in 1 M EUR bands.
* 68, 69: fit-and-proper non-opposition period (30 days), 5 business days reporting, provisional suspension and
  its cessation (30 days).
* 71, 72, 74: qualifying holdings (20/33/50 % thresholds, underwriting exclusion, 60 business days assessment,
  request until day 50, suspension 20 / 30 business days, tacit approval, grounds for opposition, opinion of the
  home authority; notices: immediate, 15 days, April).
* 77, 78: internal models review (at least every three years, consequences of non-compliance), additional
  own funds (difference, 3/4 Tier 1, 3/4 of that CET1).
* 84, 87, 88, 89: recovery plans (annual review and triggers, simplified obligations excluded above 30 000 M EUR
  or 20 % of GDP unless below 5 000 M EUR, 6-month assessment with suspension, 2+1 months revised plan, 1 month
  amended plan).
* 95, 96, 99, 100: group recovery plan and intragroup financial support: 4-month joint decision, individual
  decision otherwise, EBA referral and its one-month limit.

## Modelling choices and readings
* Money in integer cents (`Cents`), shares in milli-percent (`Rate`, 1 % = 1000). Calendar-day periods are offsets
  on an abstract day counter; business-day periods (arts. 69, 72) are offsets on a business-day counter; the
  counting rule (whether CPA-style suspension applies) is outside these articles and is not modelled.
  Month periods use `Law.Prazos.addMonths` on `Date`.
* "Em média ... durante o período de quatro anos" (50, 55, 65): the averaging method is not given; the average
  is an input `avgAssets`.
* Judgment facts ("fundado motivo", "fundamentos razoáveis", "particularmente elevado", "impacto relevante",
  "número elevado de excessos", "pouco provável") are `Bool` inputs.
* 55 n.º 2 "membros do órgão de fiscalização e do órgão de administração sem funções executivas" is read like
  50 n.º 1 (each member belongs to one of the two groups), not as requiring membership of both organs.
* 62 n.º 2 "não pode ser constituída de forma mais rápida do que ... um regime proporcional" is read as: after
  `k` of `T` deferral years, at most `k/T` of the deferred amount has vested.
* 71 n.º 1: notification is due when a qualifying holding is acquired, or when an increase reaches 20, 33 or 50 %
  or makes the firm a subsidiary. What counts as "participação qualificada" is defined elsewhere: input.
* 72 n.º 4-6: a single suspension is modelled (the first valid request); whether several requests can each
  suspend is not settled by the text. The suspension counts only for requests made by day 50 (n.º 3, 5).
* 46 n.º 2: «decorridos seis meses» is time elapsed, true from the day after the last one (Código
  Civil, art. 279 c)); a Sunday or holiday does not move it. The other reading applies art. 279 e)
  and waits for the next working day.
* 88 n.º 1 and 3: the 6-month period is extended by the days of suspension (`addDays` after `addMonths`).
* 95 n.º 4 and 5: the individual decision is due "no prazo de quatro meses a contar da data de comunicação",
  the same end date as the joint-decision period of n.º 3 (`individual_deadline_eq_joint_deadline`): read
  literally the individual decision has no window of its own once the joint process runs to its end. Recorded as
  a note: the EBA referral of art. 96 already overrides the deadline when invoked.
* 68 n.º 4 refers to "alíneas a) a c) do n.º 4 do artigo anterior"; art. 67 n.º 4 (read in the DB) has no
  alíneas, the list of CMVM assessments being 67 n.º 10 a)-d). Read as 67 n.º 10 a)-c). Under both readings the
  lapse of the opposition period suffices (`mayExercise_lapse_suffices`); recorded as a note.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* 96 n.º 2: the CMVM waits for the EBA only when the question is about «alguma das matérias
  previstas nas alíneas a) a c) do n.º 2 do artigo 90.º». This was a finding and was withdrawn.
  Those measures (risk profile, own funds, funding strategy) are a matter of the joint decision:
  art. 95 n.º 3 c) names «A aplicação das medidas em caso de deficiência e impedimentos à execução
  do plano de recuperação ou de desadequação do plano de recuperação», and art. 90 is about the
  «Desadequação do plano de recuperação». RGICSF (DL 298/92) art. 116-O n.º 7 limits the wait in the
  same way, to «alguma das matérias previstas nas alíneas a) a c) do n.º 2 do artigo 116.º-L», which
  lists the same three measures. `decider96_scopes_differ_for_individual_plans` compares this scope
  with a wider one, the three matters of art. 95 n.º 3, which the text does not ask for.

## Left out
Purely descriptive duties with nothing to decide: 50 n.º 2, 55 n.º 4, 60 n.º 1, 61 n.º 3-4 (beyond a flag),
66 n.º 1, 3-4, 72 n.º 8, 13-14, 77 n.º 2 and 8, 78 n.º 6-7, 87 n.º 1 a)-g) (factors), 87 n.º 3-4, 88 n.º 2, 4,
95 n.º 1-2 and 7, 99 n.º 2, 4, 6.
-/

namespace Law.Acts.DL_109_H_2021.P020

open Law Law.Prazos

/-- One million euros in cents. -/
def oneMillionEUR : Int := 100000000

/-! ## Article 39 — third-country subsidiaries and branches -/

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 2 c) (vigor 1900-01-01). Last day of the 90-day procedure for
authorising a third-country subsidiary, counted from the day the request is filed. -/
def subsidiaryProcedureEnd (requestDay : Nat) : Nat := requestDay + 90

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 2 b) (vigor 1900-01-01). The CMVM may refuse a subsidiary only
"com fundado motivo" (judgment input). -/
def subsidiaryRefusalLawful (fundadoMotivo : Bool) : Bool := fundadoMotivo

/-- Status of a branch application. -/
inductive BranchStatus | authorised | refused | pending
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 3 d) e) (vigor 1900-01-01). Status of a third-country branch
application filed on `filed`, observed on `today`: a decision (`true` = authorise) notified within 3 months
counts; after 3 months of silence the request is deemed refused. A late explicit decision is ignored
(the tacit refusal has already formed). -/
def branchStatus (filed today : Date) (decision : Option (Date × Bool)) : BranchStatus :=
  let deadline := addMonths filed 3
  match decision with
  | some (d, ok) =>
      if d ≤ deadline then (if ok then .authorised else .refused)
      else if deadline < today then .refused else .pending
  | none => if deadline < today then .refused else .pending

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 3 c) d) (vigor 1900-01-01). An express opposition to a branch is
lawful only with "fundado motivo" and if reasoned and notified within 3 months. -/
def branchRefusalLawful (fundadoMotivo reasoned : Bool) (filed notified : Date) : Bool :=
  fundadoMotivo && reasoned && decide (notified ≤ addMonths filed 3)

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 4 (vigor 1900-01-01). Management of a third-country branch:
at least two managers, each meeting all requirements for board members (one `Bool` per manager). -/
def branchManagementOk (managers : List Bool) : Bool :=
  decide (2 ≤ managers.length) && managers.all id

/-- How a new establishment is opened. -/
inductive OpeningRegime | authorisation | communicationOnly
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 1 e 5 (vigor 1900-01-01). A new establishment in a third
country where the firm already has a branch needs only notice of the new address; otherwise authorisation. -/
def openingRegime (branchAlreadyInCountry : Bool) : OpeningRegime :=
  if branchAlreadyInCountry then .communicationOnly else .authorisation

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 6 (vigor 1900-01-01). A third-country branch may carry out an
operation only if the firm is authorised for it and it is in the programme of activities. -/
def branchOperationAllowed (firmAuthorised inProgramme : Bool) : Bool := firmAuthorised && inProgramme

/-- Elements of art. 19 n.º 1 referred to by art. 39 (letters only). -/
inductive Art19Elem | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 3 a) (vigor 1900-01-01). Elements of art. 19 n.º 1 that the
branch application must include. -/
def branchApplicationElems : List Art19Elem := [.a, .b, .c, .f]

/-- Source: DL 109-H/2021 [anexo] art. 39 n.º 7 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. A change to element b), c) or f) must be communicated at least
one month before it is made; other elements are not covered by this paragraph. -/
def branchChangeNoticeOk (el : Art19Elem) (notice change : Date) : Bool :=
  match el with
  | .b | .c | .f => decide (notice ≤ mesesAntes change 1)
  | _ => true

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : branchChangeNoticeOk .b ⟨2027, 1, 31⟩ ⟨2027, 2, 28⟩ = false := by decide

/-- After three months of silence a branch request is refused. -/
theorem branch_silence_is_refusal (filed today : Date) (h : addMonths filed 3 < today) :
    branchStatus filed today none = .refused := by
  simp [branchStatus, h]

/-! ## Article 46 — scope of the remuneration section -/

/-- Source: DL 109-H/2021 [anexo] art. 46 n.º 1 e 2 (vigor 1900-01-01). The section ceases to apply
to a firm that has met the small and non-interconnected conditions without interruption since
`since`, after the last day of six months and once it has notified the CMVM. -/
def sectionDisapplied (since : Option Date) (notified : Bool) (today : Date) : Bool :=
  match since with
  | none => false
  | some d => notified && decide (addMonths d 6 < today)

/-- Conditions met since 14 January 2026: the section still applies on 14 July. -/
example : [14, 15].map (fun d => sectionDisapplied (some ⟨2026, 1, 14⟩) true ⟨2026, 7, d⟩) =
    [false, true] := by
  decide

/-- Source: DL 109-H/2021 [anexo] art. 46 n.º 3 (vigor 1900-01-01). A firm that assesses it no longer meets the
conditions must notify the CMVM and comply with the chapter within 12 months of the assessment. -/
def complianceDeadline (assessment : Date) : Date := addMonths assessment 12

/-- Source: DL 109-H/2021 [anexo] art. 46 n.º 4 (vigor 1900-01-01). First exercise whose remuneration is
subject to the variable remuneration regime: the one following the assessment year. -/
def variableRegimeFirstYear (assessmentYear : Nat) : Nat := assessmentYear + 1

/-- Source: DL 109-H/2021 [anexo] art. 46 n.º 5 e 6 (vigor 1900-01-01). Bases of application
(individual, consolidated): individual under the group capital test or prudential consolidation, consolidated
under prudential consolidation, except a third-country subsidiary whose EU parent shows compliance is illegal
there. -/
def applicationBases (groupCapitalTest consolidation thirdCountrySubIllegal : Bool) : Bool × Bool :=
  (groupCapitalTest || consolidation, consolidation && !thirdCountrySubIllegal)

/-- Leaving the section takes at least six months from when the conditions are first met. -/
theorem disapplied_needs_six_months (d today : Date) (n : Bool)
    (h : sectionDisapplied (some d) n today = true) : addMonths d 6 < today := by
  simp [sectionDisapplied] at h; exact h.2

/-! ## Articles 50, 55 — committees -/

/-- Source: DL 109-H/2021 [anexo] art. 50 n.º 3 (vigor 1900-01-01). 100 M EUR, in cents. -/
def committeeThreshold : Int := 100 * oneMillionEUR

/-- Source: DL 109-H/2021 [anexo] art. 50 n.º 1 e 3 (vigor 1900-01-01). The risk committee is mandatory unless
average on- and off-balance-sheet assets over the prior four years are at most 100 M EUR. -/
def riskCommitteeRequired (avgAssets : Int) : Bool := decide (avgAssets > committeeThreshold)

/-- Source: DL 109-H/2021 [anexo] art. 55 n.º 1 (vigor 1900-01-01). A remuneration committee is required when
the four-year average of assets exceeds 100 M EUR. -/
def remunerationCommitteeRequired (avgAssets : Int) : Bool := decide (avgAssets > 100 * oneMillionEUR)

/-- Kind of committee member. -/
inductive MemberKind | supervisoryBody | nonExecutiveDirector | executiveDirector | outsider
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 50 n.º 1 (vigor 1900-01-01). A risk-committee member is from the
supervisory body or a non-executive director. -/
def eligibleRiskMember : MemberKind → Bool
  | .supervisoryBody | .nonExecutiveDirector => true
  | _ => false

/-- Source: DL 109-H/2021 [anexo] art. 55 n.º 2 e 3 (vigor 1900-01-01). Remuneration committee composition:
all members (chair included) from the supervisory body or non-executive directors, and gender-balanced
(judgment input). -/
def remunerationCommitteeOk (members : List MemberKind) (genderBalanced : Bool) : Bool :=
  members.all eligibleRiskMember && genderBalanced

/-- Both committees are triggered by exactly the same assets. -/
theorem committees_same_trigger (a : Int) :
    riskCommitteeRequired a = remunerationCommitteeRequired a := rfl

/-! ## Articles 60, 61, 62 — pension benefits, instruments, deferral -/

/-- Event ending employment, for discretionary pension benefits. -/
inductive PensionEvent | leavesBeforeRetirement | retires
  deriving DecidableEq, Repr

/-- Treatment of discretionary pension benefits. -/
structure PensionTreatment where
  paidNow : Bool
  inInstruments : Bool
  years : Nat
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 60 n.º 2 (vigor 1900-01-01). Leaving before retirement: retained by the
firm for five years in art. 61 instruments; retirement: paid in those instruments, subject to a five-year
retention period. -/
def pensionTreatment : PensionEvent → PensionTreatment
  | .leavesBeforeRetirement => ⟨false, true, 5⟩
  | .retires => ⟨true, true, 5⟩

/-- Source: DL 109-H/2021 [anexo] art. 61 n.º 1 e 2 (vigor 1900-01-01). At least 50 % of variable remuneration
is in eligible instruments: types a)-d) of n.º 1, or, if the firm issues none of them, a CMVM-approved
alternative (`instruments` is the amount in such eligible form, `prohibited` an n.º 4 ban by the CMVM). -/
def instrumentShareOk (vr instruments : Int) (prohibited : Bool) : Bool :=
  !prohibited && decide (vr ≤ 2 * instruments)

/-- Source: DL 109-H/2021 [anexo] art. 61 n.º 2 (vigor 1900-01-01). An alternative mechanism is usable only if
the firm issues none of the n.º 1 instruments and the CMVM approved it. -/
def alternativeMechanismUsable (issuesAnyListed cmvmApproved : Bool) : Bool :=
  !issuesAnyListed && cmvmApproved

/-- Source: DL 109-H/2021 [anexo] art. 62 n.º 1 b) e n.º 3 (vigor 1900-01-01). Variable remuneration is
"particularly high" if so judged, and always when above 1 000 000 EUR. -/
def particularlyHigh (vr : Int) (judgedHigh : Bool) : Bool :=
  judgedHigh || decide (vr > oneMillionEUR)

/-- Source: DL 109-H/2021 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Minimum deferred share: 40 %, or 60 % for
particularly high variable remuneration (milli-percent). -/
def minDeferredRate (high : Bool) : Int := if high then 60000 else 40000

/-- Source: DL 109-H/2021 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Deferral is compliant when it lasts 3 to 5
years and covers at least the minimum share of the variable remuneration. -/
def deferralOk (vr deferred : Int) (years : Nat) (judgedHigh : Bool) : Bool :=
  decide (3 ≤ years) && decide (years ≤ 5) &&
    decide (vr * minDeferredRate (particularlyHigh vr judgedHigh) ≤ deferred * 100000)

/-- Cumulative sum of the first `k` entries. -/
def cumVested : List Int → Nat → Int
  | [], _ => 0
  | _, 0 => 0
  | x :: xs, k + 1 => x + cumVested xs k

/-- Source: DL 109-H/2021 [anexo] art. 62 n.º 2 (vigor 1900-01-01). Vesting `schedule` (one amount per deferral
year) is no faster than pro rata: after `k` of `T` years at most `k/T` of the deferred amount has vested. -/
def vestingProRataOk (deferred : Int) (schedule : List Int) : Prop :=
  ∀ k, k ≤ schedule.length → (schedule.length : Int) * cumVested schedule k ≤ (k : Int) * deferred

/-- Cliff at 1 000 000 EUR: one cent more raises the minimum deferral from 40 % to 60 % (absent a judgment). -/
theorem deferral_cliff :
    particularlyHigh oneMillionEUR false = false ∧ particularlyHigh (oneMillionEUR + 1) false = true ∧
    minDeferredRate (particularlyHigh oneMillionEUR false) = 40000 ∧
    minDeferredRate (particularlyHigh (oneMillionEUR + 1) false) = 60000 := by
  decide

/-! ## Article 65 — exceptions -/

/-- Source: DL 109-H/2021 [anexo] art. 65 n.º 1 a) (vigor 1900-01-01). Firm exempt: four-year average assets
at most 100 M EUR. -/
def exemptSmallFirm (avgAssets : Int) : Bool := decide (avgAssets ≤ 100 * oneMillionEUR)

/-- Source: DL 109-H/2021 [anexo] art. 65 n.º 1 b) (vigor 1900-01-01). Employee exempt: annual variable
remuneration not above 50 000 EUR and not more than one quarter of total annual remuneration. -/
def exemptEmployee (vr total : Int) : Bool :=
  decide (vr ≤ 5000000) && decide (4 * vr ≤ total)

/-- Source: DL 109-H/2021 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Mid-size firm exempt: average assets above
100 M and below 300 M EUR, not among the three largest PT firms, no or simplified recovery and resolution
duties, trading book at most 150 M EUR, derivatives at most 100 M EUR. -/
def exemptMidFirm (avgAssets : Int) (notTop3 noOrSimplifiedPlans : Bool) (tradingBook derivatives : Int) :
    Bool :=
  decide (100 * oneMillionEUR < avgAssets) && decide (avgAssets < 300 * oneMillionEUR) && notTop3 &&
    noOrSimplifiedPlans && decide (tradingBook ≤ 150 * oneMillionEUR) &&
    decide (derivatives ≤ 100 * oneMillionEUR)

/-- Source: DL 109-H/2021 [anexo] art. 65 n.º 1 e 2 (vigor 1900-01-01). Whether art. 60 n.º 2, 61 and 62 apply
to an employee's remuneration. -/
def deferralRulesApply (avgAssets : Int) (notTop3 noOrSimplifiedPlans : Bool)
    (tradingBook derivatives vr total : Int) : Bool :=
  !(exemptSmallFirm avgAssets || exemptEmployee vr total ||
    exemptMidFirm avgAssets notTop3 noOrSimplifiedPlans tradingBook derivatives)

/-- A firm without a mandatory remuneration committee is always exempt from 60 n.º 2, 61 and 62, and conversely
a firm exempt under 65 n.º 1 a) has neither committee. -/
theorem small_firm_iff_no_committee (a : Int) :
    exemptSmallFirm a = !remunerationCommitteeRequired a := by
  simp only [exemptSmallFirm, remunerationCommitteeRequired]
  by_cases h : a ≤ 100 * oneMillionEUR <;> simp [h] <;> omega

/-- An employee whose variable remuneration is "particularly high" by the 1 M EUR floor is never exempt as an
employee. -/
theorem high_never_employee_exempt (v t : Int) (h : v > oneMillionEUR) : exemptEmployee v t = false := by
  simp [exemptEmployee, oneMillionEUR] at *; omega

/-! ## Article 66 — remuneration reporting -/

/-- Source: DL 109-H/2021 [anexo] art. 66 n.º 2 a) (vigor 1900-01-01). Reporting band of an employee's annual
remuneration: none below 1 M EUR; otherwise `k` for the band [k M, (k+1) M). -/
def reportingBand (r : Int) : Option Int :=
  if r ≥ oneMillionEUR then some (r / oneMillionEUR) else none

/-- Every reported remuneration lies in its band. -/
theorem band_contains (r k : Int) (h : reportingBand r = some k) :
    1 ≤ k ∧ k * oneMillionEUR ≤ r ∧ r < (k + 1) * oneMillionEUR := by
  unfold reportingBand at h
  split at h
  · cases h; simp [oneMillionEUR] at *; omega
  · cases h

/-! ## Article 68 — fit and proper, initial -/

/-- Source: DL 109-H/2021 [anexo] art. 68 n.º 2 (vigor 1900-01-01). The firm may propose a person only if it
assessed them beforehand and concluded they are fit. -/
def mayPropose (assessedByFirm foundFit : Bool) : Bool := assessedByFirm && foundFit

/-- Source: DL 109-H/2021 [anexo] art. 68 n.º 3 (vigor 1900-01-01). End of the CMVM opposition period: 30 days
from receipt of the complete request, or, if complementary information was requested, from its receipt. -/
def oppositionPeriodEnd (completeRequest : Nat) (infoReceived : Option Nat) : Nat :=
  (infoReceived.getD completeRequest) + 30

/-- Source: DL 109-H/2021 [anexo] art. 68 n.º 3 e 4 (vigor 1900-01-01). The member may take office (and be
definitively registered) after a positive CMVM assessment (68 n.º 4 cross-reference, read as 67 n.º 10 a)-c)), or
once the opposition period has run without opposition. -/
def mayExercise (cmvmAssessedFit opposed : Bool) (completeRequest : Nat) (infoReceived : Option Nat)
    (today : Nat) : Bool :=
  !opposed && (cmvmAssessedFit || decide (oppositionPeriodEnd completeRequest infoReceived ≤ today))

/-- Literal reading of 68 n.º 4: the cross-reference is void, only the lapse of the period counts. -/
def mayExerciseLiteral (opposed : Bool) (completeRequest : Nat) (infoReceived : Option Nat)
    (today : Nat) : Bool :=
  !opposed && decide (oppositionPeriodEnd completeRequest infoReceived ≤ today)

/-- Under both readings the lapse of the opposition period without opposition suffices, and the readings
differ only before the period ends. -/
theorem mayExercise_lapse_suffices (f : Bool) (c : Nat) (i : Option Nat) (t : Nat)
    (h : oppositionPeriodEnd c i ≤ t) :
    mayExercise f false c i t = true ∧ mayExerciseLiteral false c i t = true := by
  simp [mayExercise, mayExerciseLiteral, h]

/-! ## Article 69 — fit and proper, ongoing -/

/-- Source: DL 109-H/2021 [anexo] art. 69 n.º 2 (vigor 1900-01-01). Last business day to report facts
affecting fitness: five business days after knowledge (business-day counter). -/
def fitnessReportDeadline (knowledgeBizDay : Nat) : Nat := knowledgeBizDay + 5

/-- Source: DL 109-H/2021 [anexo] art. 69 n.º 4 e 5 (vigor 1900-01-01). Whether a provisional suspension
ordered on day `s` is still in force on day `t`: it ends by CMVM decision, by adoption of measure d) or e) of
n.º 3, or 30 days after the suspension if no procedure for an n.º 3 measure was started by then. -/
def suspensionInForce (s t : Nat) (lifted measureDorE : Bool) (procedureStarted : Option Nat) : Bool :=
  !lifted && !measureDorE && decide (s ≤ t) &&
    (decide (t < s + 30) ||
      match procedureStarted with
      | some p => decide (p ≤ s + 30)
      | none => false)

/-- Without a procedure, a provisional suspension lasts less than 30 days. -/
theorem suspension_max_30 (s t : Nat) (h : suspensionInForce s t false false none = true) : t < s + 30 := by
  simp [suspensionInForce] at h; omega

/-- Once a procedure is started in time, the provisional suspension has no time limit of its own: it lasts until
the CMVM decides (an n.º 5 a)-b) event). -/
theorem suspension_unbounded_with_procedure (s n : Nat) :
    suspensionInForce s (s + n) false false (some s) = true := by
  simp [suspensionInForce]

/-! ## Article 71 — qualifying holdings, notification -/

/-- Source: DL 109-H/2021 [anexo] art. 71 n.º 1 (vigor 1900-01-01). Thresholds of 20 %, 33 % and 50 % of
voting rights or capital, in milli-percent. -/
def holdingThresholds : List Int := [20000, 33000, 50000]

/-- Number of thresholds reached by a holding (milli-percent). -/
def holdingLevel (h : Int) : Nat := (holdingThresholds.filter (fun t => decide (t ≤ h))).length

/-- Source: DL 109-H/2021 [anexo] art. 71 n.º 1 (vigor 1900-01-01). Prior notification to the CMVM is due when
a qualifying holding is acquired, or when the project would make the holding reach or exceed 20, 33 or 50 %, or
make the firm a subsidiary. Holdings in milli-percent of votes or capital (the larger of the two). -/
def mustNotify (acquiresQualifying : Bool) (before after : Int) (becomesSubsidiary : Bool) : Bool :=
  acquiresQualifying || becomesSubsidiary ||
    holdingThresholds.any (fun t => decide (before < t) && decide (t ≤ after))

/-- Source: DL 109-H/2021 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Votes counted: votes held from firm
underwriting or placing with guarantee are excluded if not exercised nor used to intervene in management and
disposed of within one year of acquisition. -/
def countedVotes (total underwriting : Int) (notExercised disposedWithinYear : Bool) : Int :=
  if notExercised && disposedWithinYear then total - underwriting else total

/-- Crossing a threshold is exactly a rise in level. -/
theorem threshold_cross_iff_level (b a : Int) :
    holdingThresholds.any (fun t => decide (b < t) && decide (t ≤ a)) = true ↔
      (holdingLevel b < holdingLevel a) := by
  simp only [holdingThresholds, holdingLevel, List.any_cons, List.any_nil, List.filter_cons, List.filter_nil]
  by_cases h1 : (20000:Int) ≤ b <;> by_cases h2 : (33000:Int) ≤ b <;> by_cases h3 : (50000:Int) ≤ b <;>
  by_cases g1 : (20000:Int) ≤ a <;> by_cases g2 : (33000:Int) ≤ a <;> by_cases g3 : (50000:Int) ≤ a <;>
  simp [h1, h2, h3, g1, g2, g3] <;> omega

/-! ## Article 72 — assessment procedure (business-day counter) -/

/-- Source: DL 109-H/2021 [anexo] art. 72 n.º 4 e 6 (vigor 1900-01-01). Maximum suspension: 20 business days,
or up to 30 if the CMVM extends it for an acquirer outside the EU or not supervised under the listed regimes. -/
def maxSuspension (thirdCountryOrUnsupervised cmvmExtends : Bool) : Nat :=
  if thirdCountryOrUnsupervised && cmvmExtends then 30 else 20

/-- Source: DL 109-H/2021 [anexo] art. 72 n.º 1, 3, 4, 5 e 6 (vigor 1900-01-01). Last business day of the
assessment: 60 business days from receipt of the complete file, plus the suspension caused by a complementary
information request made by day 50 of the period (`request = (dayOfPeriod, businessDaysUntilAnswer)`), capped by
`maxSuspension`. Later requests do not suspend. -/
def assessmentEnd (receipt : Nat) (request : Option (Nat × Nat)) (eligible ext : Bool) : Nat :=
  receipt + 60 +
    match request with
    | some (day, wait) => if day ≤ 50 then min wait (maxSuspension eligible ext) else 0
    | none => 0

/-- Source: DL 109-H/2021 [anexo] art. 72 n.º 11 (vigor 1900-01-01). The CMVM may oppose only on reasonable
grounds under art. 70 or for incomplete information. -/
def oppositionLawful (groundsArt70 incompleteInfo : Bool) : Bool := groundsArt70 || incompleteInfo

/-- Source: DL 109-H/2021 [anexo] art. 72 n.º 7 e 9 (vigor 1900-01-01). The acquisition is deemed approved
unless a written opposition is notified within the assessment period; the opposition must be notified within two
business days of the decision and not after the period. -/
def acquisitionApproved (endDay : Nat) (opposition : Option (Nat × Nat)) : Bool :=
  match opposition with
  | some (decided, notified) => !(decide (notified ≤ decided + 2) && decide (notified ≤ endDay))
  | none => true

/-- Entity types for the home-authority opinion. -/
inductive AcquirerType
  | regulatedOtherMSOrSector | parentOfRegulated | controllerOfRegulated | other
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 72 n.º 12 (vigor 1900-01-01). The CMVM must request the opinion of the
home Member State authority for acquirers of types a)-c). -/
def homeOpinionRequired : AcquirerType → Bool
  | .other => false
  | _ => true

/-- The assessment never lasts more than 90 business days, and at most 80 without the extension. -/
theorem assessment_bounds (r : Nat) (q : Option (Nat × Nat)) (e x : Bool) :
    assessmentEnd r q e x ≤ r + 90 ∧ assessmentEnd r q false x ≤ r + 80 := by
  unfold assessmentEnd maxSuspension
  cases q with
  | none => simp
  | some p =>
    obtain ⟨d, w⟩ := p
    by_cases hd : d ≤ 50 <;> cases e <;> cases x <;> simp [hd] <;> omega

/-! ## Article 74 — notices on qualifying holdings -/

/-- Source: DL 109-H/2021 [anexo] art. 74 b) (vigor 1900-01-01). Last day to notify completion of an
acquisition or disposal: 15 days after it. Potential crossings (a) are notified immediately. -/
def completionNoticeDeadline (completionDay : Nat) : Nat := completionDay + 15

/-- Source: DL 109-H/2021 [anexo] art. 74 c) (vigor 1900-01-01). The annual list of qualifying holders is sent
in April. -/
def annualNoticeOnTime (sent : Date) (year : Nat) : Bool := sent.y == year && sent.m == 4

/-! ## Article 77 — internal models -/

/-- Source: DL 109-H/2021 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Successive reviews of internal-model
compliance are at most three years apart. -/
def reviewIntervalOk (last next : Date) : Bool := decide (next ≤ addMonths last 36)

/-- Outcome of an internal-model non-compliance. -/
inductive ModelOutcome | keep | keepWithPlan | revokeOrLimit
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 77 n.º 5 e 7 (vigor 1900-01-01). After non-compliance: kept if the firm
adequately shows the effect is immaterial; kept under a plan if conformity is likely within the period; otherwise
revoked or limited to conforming areas. -/
def modelOutcome (immaterialShown conformityLikely : Bool) : ModelOutcome :=
  if immaterialShown then .keep else if conformityLikely then .keepWithPlan else .revokeOrLimit

/-- Source: DL 109-H/2021 [anexo] art. 77 n.º 6 (vigor 1900-01-01). The CMVM orders the plan revised if
restoring conformity is unlikely or the deadline is inadequate. -/
def planRevisionOrdered (restoreLikely deadlineAdequate : Bool) : Bool := !restoreLikely || !deadlineAdequate

/-! ## Article 78 — additional own funds -/

/-- Source: DL 109-H/2021 [anexo] art. 78 n.º 1 (vigor 1900-01-01). The CMVM may impose additional own funds
when any of conditions a)-e) is established. -/
def mayImposeP2R (a b c d e : Bool) : Bool := a || b || c || d || e

/-- Source: DL 109-H/2021 [anexo] art. 78 n.º 2 e 4 (vigor 1900-01-01). Additional own funds: the amount by
which the capital the CMVM deems adequate exceeds the EU own-funds requirement (zero if it does not). -/
def additionalOwnFunds (adequate requirement : Int) : Int :=
  if adequate > requirement then adequate - requirement else 0

/-- Source: DL 109-H/2021 [anexo] art. 78 n.º 5 (vigor 1900-01-01). Composition: at least 3/4 Tier 1, at least
3/4 of that Tier 1 CET1, and none of it used for the EU requirement. -/
def p2rCompositionOk (p2r tier1 cet1 : Int) (usedForPillar1 : Bool) : Bool :=
  decide (3 * p2r ≤ 4 * tier1) && decide (3 * tier1 ≤ 4 * cet1) && decide (cet1 ≤ tier1) && !usedForPillar1

/-- At least 9/16 of the additional requirement is met with CET1. -/
theorem p2r_cet1_floor (p t c : Int) (u : Bool) (h : p2rCompositionOk p t c u = true) : 9 * p ≤ 16 * c := by
  simp [p2rCompositionOk] at h; omega

/-- The additional requirement is positive exactly when risks are not sufficiently covered in the sense of n.º 2. -/
theorem p2r_pos_iff (a r : Int) : 0 < additionalOwnFunds a r ↔ a > r := by
  unfold additionalOwnFunds; split <;> omega

/-! ## Articles 84, 87, 88, 89 — recovery plans -/

/-- Source: DL 109-H/2021 [anexo] art. 84 (vigor 1900-01-01). A review of the recovery plan is due when a year
has elapsed since the last one, after a relevant event, a relevant change in assumptions, or a CMVM request. -/
def recoveryReviewDue (lastReview today : Date) (event assumptionChange cmvmRequest : Bool) : Bool :=
  decide (addMonths lastReview 12 ≤ today) || event || assumptionChange || cmvmRequest

/-- Source: DL 109-H/2021 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Simplified obligations are excluded if total
assets exceed 30 000 M EUR, or if assets exceed 20 % of GDP unless assets are below 5 000 M EUR. -/
def simplifiedAllowed (assets gdp : Int) : Bool :=
  !(decide (assets > 30000 * oneMillionEUR) ||
    (decide (5 * assets > gdp) && !decide (assets < 5000 * oneMillionEUR)))

/-- Below 5 000 M EUR simplified obligations are never excluded by n.º 2; above 30 000 M EUR always. -/
theorem simplified_bounds (a g : Int) :
    (a < 5000 * oneMillionEUR → simplifiedAllowed a g = true) ∧
    (a > 30000 * oneMillionEUR → simplifiedAllowed a g = false) := by
  constructor <;> intro h <;> simp [simplifiedAllowed, oneMillionEUR] at * <;> omega

/-- Source: DL 109-H/2021 [anexo] art. 88 n.º 1 e 3 (vigor 1900-01-01). Deadline for the CMVM's assessment: six
months from submission, extended by the days the period was suspended pending complementary information. -/
def recoveryAssessmentDeadline (submitted : Date) (suspendedDays : Nat) : Date :=
  Date.addDays (addMonths submitted 6) suspendedDays

/-- Source: DL 109-H/2021 [anexo] art. 89 n.º 1 (vigor 1900-01-01). Deadline for the revised plan: two months
from the determination, three if the CMVM approves the one-month extension. -/
def revisedPlanDeadline (determination : Date) (extended : Bool) : Date :=
  addMonths determination (if extended then 3 else 2)

/-- Source: DL 109-H/2021 [anexo] art. 89 n.º 3 (vigor 1900-01-01). Deadline for the amended plan with the
specific changes of n.º 2: one month from that determination. -/
def amendedPlanDeadline (determination : Date) : Date := addMonths determination 1

/-! ## Articles 95, 96 — group recovery plan -/

/-- Who decides on a group matter. -/
inductive Decider | joint | cmvmIndividual | followEBA
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 95 n.º 3 (vigor 1900-01-01). End of the period for a joint decision:
four months from communication of the group plan. -/
def jointDeadline95 (communicated : Date) : Date := addMonths communicated 4

/-- Source: DL 109-H/2021 [anexo] art. 95 n.º 4 e 5 (vigor 1900-01-01). Deadline for the individual decision in
the absence of a joint one: four months from communication of the plan. -/
def individualDeadline95 (communicated : Date) : Date := addMonths communicated 4

/-- The individual decision is due on the very day the joint-decision period ends. -/
theorem individual_deadline_eq_joint_deadline (c : Date) :
    individualDeadline95 c = jointDeadline95 c := rfl

/-- Matters of the joint decision, art. 95 n.º 3. -/
inductive Matter95 | assessment | individualPlans | measures
  deriving DecidableEq, Repr

/-- Measures of art. 90 n.º 2 (read in the DB); `other` covers d)-i). -/
inductive Measure90 | riskProfile | ownFunds | fundingStrategy | other
  deriving DecidableEq, Repr

/-- Subject of a referral to the EBA. -/
inductive Referral | matter (m : Matter95) | measure (m : Measure90)
  deriving DecidableEq, Repr

/-- Source: DL 109-H/2021 [anexo] art. 96 n.º 2 (vigor 1900-01-01). Scope of the referral that stays
the CMVM's decision: «alíneas a) a c) do n.º 2 do artigo 90.º». -/
def staysLiteral : Referral → Bool
  | .measure .riskProfile | .measure .ownFunds | .measure .fundingStrategy => true
  | _ => false

/-- A wider scope, only for comparison: the matters a) to c) of art. 95 n.º 3. The text does not ask
for it (see the notes of the header). -/
def staysArt95n3Matters : Referral → Bool
  | .matter _ => true
  | _ => false

/-- Source: DL 109-H/2021 [anexo] art. 96 n.º 2 e 3 (vigor 1900-01-01). Who decides: the joint decision if
reached; if a qualifying referral was made before the deadline or the joint decision, the EBA's decision, unless
the EBA does not decide within one month, in which case the CMVM; otherwise the CMVM individually. -/
def decider96 (scope : Referral → Bool) (jointReached : Bool) (referral : Option Referral)
    (ebaDecidedWithinMonth : Bool) : Decider :=
  if jointReached then .joint
  else match referral with
    | some r => if scope r && ebaDecidedWithinMonth then .followEBA else .cmvmIndividual
    | none => .cmvmIndividual

/-- Not a finding: a referral on the need for individual plans (95 n.º 3 b)) does not stay the CMVM
under art. 96 n.º 2, and would do so only under the wider scope `staysArt95n3Matters`. -/
theorem decider96_scopes_differ_for_individual_plans :
    decider96 staysLiteral false (some (.matter .individualPlans)) true = .cmvmIndividual ∧
    decider96 staysArt95n3Matters false (some (.matter .individualPlans)) true = .followEBA := by
  decide

/-! ## Articles 99, 100 — intragroup financial support -/

/-- Source: DL 109-H/2021 [anexo] art. 99 n.º 3 (vigor 1900-01-01). End of the period for the joint decision on
an intragroup financial support agreement: four months from receipt of the request. -/
def jointDeadline99 (received : Date) : Date := addMonths received 4

/-- Source: DL 109-H/2021 [anexo] art. 99 n.º 3 e 5 e art. 100 n.º 2 e 3 (vigor 1900-01-01). Who decides on the
authorisation: joint decision if reached within the period; if a dispute was referred to EBA mediation before the
end of the period, the CMVM follows the EBA's decision, or its own decision applies if the EBA does not decide
within one month; otherwise the CMVM individually. -/
def decider99 (received : Date) (jointOn : Option Date) (referredOn : Option Date)
    (ebaDecidedWithinMonth : Bool) : Decider :=
  match jointOn with
  | some d => if d ≤ jointDeadline99 received then .joint else fallback
  | none => fallback
where
  fallback : Decider :=
    match referredOn with
    | some r => if r ≤ jointDeadline99 received && ebaDecidedWithinMonth then .followEBA else .cmvmIndividual
    | none => .cmvmIndividual

/-- Source: DL 109-H/2021 [anexo] art. 100 n.º 3 (vigor 1900-01-01). Latest date of the EBA decision that the
CMVM must follow: one month after the referral. -/
def ebaDeadline100 (referredOn : Date) : Date := addMonths referredOn 1

end Law.Acts.DL_109_H_2021.P020
