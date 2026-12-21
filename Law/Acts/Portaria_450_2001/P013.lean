import Law.Common

/-!
# Portaria 450/2001 (Regulamento dos PITER, programas integrados turísticos de natureza estruturante e base
regional), batch 013

## Articles formalized (all of the anexo)
3 (conditions for a project to integrate a PITER: 6 months, 18 months for studies, 25 % / 50 % executed),
8 (pre-candidatura deadlines: 5, 35, 20, 15 and 6 working days, suspension, withdrawal), 10 (candidatura within one
year, extension up to 6 months, lapse and two-year bar), 11 (requirements of the PITER declaration: 15 M€ / 10 M€,
public share, four years; anchor projects and the 30-day window), 13 (candidatura deadlines: 15, 30, 20, 15 and 6
working days), 14 (effects; two-year bar after a refusal), 15 (sanctions: 3 and 5 years), 16 (new projects: majority
of promoters), 19 (exclusions: timeshare, prior support), 20 (eligibility of promoters, 60 working days), 21
(eligibility of projects: pre-candidatura expenses, 2 years, > 150 000 €), 22 (selection: score 50), 23 (eligible
expenses: golf land, antique furniture, patents, exclusions, timeshare proportion), 26 and 27 (types a) and b):
75 %, caps 100 000 € and 500 000 € / 5 %), 29-33 (group I: rates, majorations, realization premium, caps,
repayment), 34-36 (group II: rates, majorations, caps), 37 (global ESB cap).

Outside the batch, read from the DB and defined locally: art. 17 (the four project types) and art. 28 (group I and
group II of expenses), each with its own `Source:` line.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); `Cents × Rate` products are kept exact (10⁻⁵ cent).
  Working-day and month periods are plain counts; no calendar is applied. Judgement facts are named `Bool` inputs.
* 3 n.º 1 e): «não se terem iniciado há mais de 6 meses, com excepção dos estudos realizados há menos de 18 meses»:
  works other than studies started at most 6 months ago; studies count as a start only when 18 months old or more.
* 8 n.º 5 / 13 n.º 4: the suspension lasts until the reply (at most the 15 working days). The 20 working days of
  8 n.º 3 are read as running after the 35 of n.º 2; the 30 of 13 n.º 1 a)-b) after the 15 of the check. So the
  latest final opinion is 55 (pre-candidatura) or 65 (candidatura) working days plus suspensions. The statute does
  not limit the number of requests for clarification, so no overall bound exists (`art8_no_overall_bound`); the
  ministerial decision itself has no deadline.
* 10 n.º 5: the two-year bar runs from the end of the n.º 1 year even when an extension was granted, so after a
  fully extended deadline the bar lasts only 18 months (`art10_bar_after_extended_deadline`). Not a finding: it is
  what the text says and removes no rule.
* 11 n.º 1 b): «não podendo o investimento público ser superior a 50% daquele montante» is read as 50 % of the
  programme's fixed investment. The literal alternative (50 % of 15 M€, i.e. 7,5 M€) differs for programmes above
  15 M€ (`art11_public_cap_readings_differ`). Any public cent raises the minimum from 10 M€ to 15 M€
  (`art11_public_cent_cliff`). n.º 5 lets a despacho replace the minimums (`adjustedMinimum`).
* 11 n.º 3 a)-c): the incentive candidatura is timely on the day of the PITER candidatura or up to 30 days before;
  works may begin only strictly after the PITER candidatura.
* 16 n.º 1 d) sends to «as condições referidas no n.º 2 do artigo 3.º», i.e. conditions b)-d) of art. 3 n.º 1; the
  timing and execution limits of art. 3 n.º 1 e) are therefore not required of new projects
  (`art16_timing_limits_not_required`). Read literally this is coherent (the project joins during execution), so it is
  a note, not a finding. «maioria dos promotores» is a strict majority (`art16_tie_fails`).
* 19 n.º 1: construction is excluded if any part is timeshare; remodelling only if wholly timeshare (the partial case
  is handled by 23 n.º 4) (`art19_asymmetry`).
* 20: a)-e) may be met up to the contract (n.º 2) but the declaration of n.º 3 is required at the candidatura;
  type a) promoters need only a), c)-g), i) (n.º 5).
* 21 n.º 1 d): an acquisition paid partly before the candidatura is excluded entirely unless the prepayment is a
  deposit of at most 50 % of its cost. 21 n.º 2 a) «investimento mínimo superior a (euro) 150000» is strict
  (`art21_exactly_150k_fails`).
* 23 n.º 1.3 a) golf land «até ao limite máximo de 30% do custo total do projecto ou de 50% do valor do terreno»:
  lesser-of and greater-of readings both encoded; they differ (`art23_golf_readings_differ`). n.º 4 proportion
  floors to the cent.
* 27: «(euro) 500000 ou 5% do montante global do PITER»: for every PITER of at least 10 M€ (all PITERs meeting
  11 n.º 1 b) without a n.º 5 adjustment) 5 % ≥ 500 000 €, so one alternative is dead under either reading
  (`art27_one_alternative_dead`). Redundancy, not a finding.
* 29 n.º 1 b) «sendo 25% do incentivo sob a forma de incentivo não reembolsável» is a share of the incentive (after
  majorations), not 25 points of expenses. 30 n.º 1 majorations «em 10%» are percentage points; 30 n.º 2 replaces
  the 40 % base by 30 % before majorations.
* 31: the premium is capped at the given share of the reimbursable incentive; the compliance-based amount (anexo A
  n.º 5) is an input. Cliff at 600 000 € for PME outside Grande Lisboa: 60 % → 45 % (`art31_cliff_600k`).
* 33: with the component caps of n.º 1 (grace, amortization) applied as written, their sum already equals the total,
  so the one-year extension of n.º 2 cannot be used unless it is read as also lifting a component
  (`art33_extension_unusable_with_component_caps`). Note only. The semiannual schedule ends exactly at the total
  term (`art33_last_instalment_at_term_end`).
* 35-36: the 50 % cap on other intangibles never binds (30 + 5 + 15) (`art36_other_intangible_cap_never_binds`);
  the training caps of anexo B are a parameter.
* 37: the ESB of a non-reimbursable incentive is its nominal amount (modelling assumption). Hence the 75 % of
  art. 26 can never be granted in full to a private-promoter type b) project (`art26_vs_art37_private_common`); this
  is the cap's purpose, not a conflict. The ESB of reimbursable incentives is not given by the text and is an input.
* Art. 30 excludes the PME majoration in the «zona da Grande Lisboa» while art. 35 n.º 1 grants +5 % outside the
  «zona de Lisboa e Vale do Tejo»: two different areas, kept as separate inputs.

## Findings
* 32 n.º 1 (depends on the reading): the incentive «não pode exceder», for type c) projects, «(euro)
  1500000 ou 15% do montante das respectivas despesas elegíveis» (a)) and, for type d), 3 750 000 €
  or 30 % (b)). The text does not say which of the two limits holds. If it is the lower one, the
  usual reading of a ceiling, every type c) project is cut to at most 15 % of its eligible expenses,
  below the 25 % base rate of art. 29 n.º 1 a), so that rate and the art. 30 majorations never apply
  to type c) (`art32_lesser_reading_voids_rate_c`); type d) never exceeds 30 %, voiding the 40 %
  base and the majorations (`art32_lesser_reading_caps_anchor_at_30`). If it is the higher one, the
  rules are coherent and the defect disappears: type c) projects up to 3 333 333,33 € are not cut
  (`art32_greater_reading_small_c_uncut`). `art32Incentive` encodes both readings.

## Left out
Anexo A (financial balance, own funds, scoring method, compliance degree), anexo B (training caps), anexo C (zones):
inputs or parameters. The regional aid map of 32 n.º 2 and the de minimis regime of 36 n.º 2 are outside the text
(flagged only). The content of opinions and forms, the composition of the committees (13 n.º 2, 15 n.º 1), the
structural-nature effect of 14 n.º 1, the market-cost adjustment of 23 n.º 5 and the guarantee of 33 n.º 5.
-/

namespace Law.Acts.Portaria_450_2001.P013

open Law

/-! ## Project typology (outside the batch) -/

/-- Source: Portaria 450/2001 [anexo] art. 17 (vigor 1900-01-01). The four supportable project types: a) preparation and coordination of the PITER candidatura, b) common projects, c) private projects not eligible under other measures, d) private anchor projects. -/
inductive ProjType where
  | prep | common | privateOther | anchor
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 28 n.º 1 (vigor 1900-01-01). Expenses of type c) and d) projects are grouped in group I (land, buildings, equipment, technology transfer) and group II (training, other intangibles). -/
inductive GroupIType where
  | privateOther | anchor
  deriving DecidableEq, Repr

/-! ## Art. 3 — projects integrating a PITER -/

inductive Stage where
  | preCandidatura | candidatura
  deriving DecidableEq, Repr

structure Art3Project where
  contributesToStrategy : Bool          -- a)
  designApprovedOrNA : Bool             -- b)
  licensedOrNA : Bool                   -- c)
  financingSecured : Bool               -- d)
  isPublic : Bool
  worksStartedMonthsAgo : Option Nat    -- start of anything but studies; `none` = not started
  oldestStudyMonthsAgo : Option Nat
  executedShare : Rate                  -- share already executed, milli-percent
  deriving Repr

/-- Source: Portaria 450/2001 [anexo] art. 3 n.º 1 e) (vigor 1900-01-01). Not started more than 6 months ago (studies less than 18 months old excepted); executed at most 25 % (private) or 50 % (public). -/
def art3TimingOk (p : Art3Project) : Bool :=
  (match p.worksStartedMonthsAgo with | none => true | some m => decide (m ≤ 6)) &&
  (match p.oldestStudyMonthsAgo with | none => true | some m => decide (m < 18)) &&
  decide (p.executedShare ≤ (if p.isPublic then 50000 else 25000))

/-- Source: Portaria 450/2001 [anexo] art. 3 n.º 1 a)-d) e n.º 2 (vigor 1900-01-01). Conditions to integrate a PITER; b)-d) need only be met by the candidatura. -/
def art3Integrates (s : Stage) (p : Art3Project) : Bool :=
  p.contributesToStrategy && art3TimingOk p &&
  (s == .preCandidatura || (p.designApprovedOrNA && p.licensedOrNA && p.financingSecured))

/-- A project meeting the private limits meets the public ones. -/
theorem art3_public_more_lenient (p : Art3Project) :
    art3TimingOk { p with isPublic := false } = true → art3TimingOk { p with isPublic := true } = true := by
  simp only [art3TimingOk, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨h1, h2⟩, h3⟩
  refine ⟨⟨h1, h2⟩, ?_⟩
  simp at h3 ⊢; unfold Rate at *; omega

theorem art3_candidatura_stricter (p : Art3Project) :
    art3Integrates .candidatura p = true → art3Integrates .preCandidatura p = true := by
  simp [art3Integrates]; intro h1 h2 _ _ _; exact ⟨h1, h2⟩

/-! ## Art. 8 and 13 — decision deadlines (working days) -/

inductive ClarOutcome where
  | answered | withdrawn
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 8 n.º 4 (vigor 1900-01-01). A request for clarification must be answered within 15 working days; no answer means withdrawal. -/
def clarification (replyDay : Option Nat) : ClarOutcome :=
  match replyDay with
  | some d => if d ≤ 15 then .answered else .withdrawn
  | none => .withdrawn

/-- Source: Portaria 450/2001 [anexo] art. 8 n.º 1, n.º 2, n.º 3 e n.º 5 (vigor 1900-01-01). Latest working day (from receipt) for the IFT final opinion on a pre-candidatura: 35 for the opinions, then 20, plus suspensions while clarifications run; `none` if the pre-candidatura is withdrawn. The 5-day check runs inside the 35. -/
def art8LatestFinalOpinion (replies : List (Option Nat)) : Option Nat :=
  if replies.all (fun r => clarification r == .answered) then
    some (35 + 20 + (replies.map (fun r => r.getD 0)).foldr (· + ·) 0)
  else none

/-- Source: Portaria 450/2001 [anexo] art. 8 n.º 7 (vigor 1900-01-01). Notification of the ministerial decision within 6 working days of its receipt. -/
def art8Notify : Nat := 6

/-- Source: Portaria 450/2001 [anexo] art. 13 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 1900-01-01). Latest working day (from filing) for the committee's final opinion on a candidatura: 15 for the check, 30 for the opinions, 20 for the final opinion, plus suspensions; `none` if withdrawn (no reply within 15 working days). -/
def art13LatestFinalOpinion (replies : List (Option Nat)) : Option Nat :=
  if replies.all (fun r => clarification r == .answered) then
    some (15 + 30 + 20 + (replies.map (fun r => r.getD 0)).foldr (· + ·) 0)
  else none

/-- Source: Portaria 450/2001 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Notification of the decision within 6 working days of its receipt. -/
def art13Notify : Nat := 6

/-- Requests for clarification are not limited in number, so the procedure has no overall bound. -/
theorem art8_no_overall_bound (N : Nat) :
    ∃ rs, ∃ t, art8LatestFinalOpinion rs = some t ∧ N < t := by
  refine ⟨List.replicate N (some 1), 55 + N, ?_, by omega⟩
  have hall : (List.replicate N (some 1)).all (fun r => clarification r == .answered) = true := by
    simp [clarification]
  have hsum : ∀ n, ((List.replicate n (some 1)).map (fun r : Option Nat => r.getD 0)).foldr (· + ·) 0 = n := by
    intro n; induction n with
    | zero => rfl
    | succ k ih => simp [List.replicate_succ, Option.getD] at ih ⊢; omega
  simp only [art8LatestFinalOpinion, hall, if_true, hsum]

/-! ## Art. 10 — filing the candidatura (months from notification) -/

/-- Source: Portaria 450/2001 [anexo] art. 10 n.º 1 e n.º 2 (vigor 1900-01-01). Months from notification of the qualification within which the candidatura must be filed: 12, plus a justified extension of up to 6. -/
def art10Deadline (extension : Nat) (justified : Bool) : Nat :=
  12 + (if justified then min extension 6 else 0)

/-- Source: Portaria 450/2001 [anexo] art. 10 n.º 5 (vigor 1900-01-01). The qualification lapses when the candidatura is not filed in time. -/
def art10Lapses (filedAtMonth : Option Nat) (extension : Nat) (justified : Bool) : Bool :=
  match filedAtMonth with
  | none => true
  | some m => decide (m > art10Deadline extension justified)

/-- Source: Portaria 450/2001 [anexo] art. 10 n.º 5 (vigor 1900-01-01). After a lapse, a new pre-candidatura is barred until two years after the end of the one-year period of n.º 1 (month 36 from notification). -/
def art10BarEnd : Nat := 12 + 24

theorem art10_bar_after_extended_deadline : art10BarEnd - art10Deadline 6 true = 18 := by decide

/-! ## Art. 11 — requirements of the PITER declaration -/

structure Program where
  fixedInvestment : Cents
  publicInvestment : Cents
  executionMonths : Nat
  longerExecutionJustified : Bool
  judgementReqs : Bool              -- a), d)-l): strategy, synergies, value chains, effects, employment, …
  adjustedMinimum : Option Cents    -- n.º 5 despacho
  deriving Repr

/-- Source: Portaria 450/2001 [anexo] art. 11 n.º 1 b) e n.º 5 (vigor 1900-01-01). Minimum fixed investment: 15 M€, or 10 M€ if exclusively private, unless adjusted by despacho. -/
def art11Minimum (p : Program) : Cents :=
  match p.adjustedMinimum with
  | some m => m
  | none => if p.publicInvestment = 0 then 1000000000 else 1500000000

/-- Public share at most 50 % of the programme's investment (adopted reading). -/
def publicCapShare (fixed pub : Cents) : Bool := decide (2 * pub ≤ fixed)
/-- Public investment at most 50 % of 15 M€ (literal alternative). -/
def publicCapLiteral (pub : Cents) : Bool := decide (pub ≤ 750000000)

/-- Source: Portaria 450/2001 [anexo] art. 11 n.º 1 b) e c) (vigor 1900-01-01). Investment threshold, public share at most 50 %, execution at most four years unless justified. -/
def art11Declarable (p : Program) : Bool :=
  p.judgementReqs && decide (art11Minimum p ≤ p.fixedInvestment) &&
  publicCapShare p.fixedInvestment p.publicInvestment &&
  (decide (p.executionMonths ≤ 48) || p.longerExecutionJustified)

/-- Any public investment in a programme under 15 M€ (no despacho) blocks the declaration, though 10 M€ suffices if all private. -/
theorem art11_public_cent_cliff (p : Program) (h0 : p.adjustedMinimum = none)
    (hlt : p.fixedInvestment < 1500000000) (hpub : 0 < p.publicInvestment) : art11Declarable p = false := by
  unfold Cents at *
  have : p.publicInvestment ≠ 0 := by intro h; rw [h] at hpub; exact Int.lt_irrefl 0 hpub
  simp [art11Declarable, art11Minimum, h0, this]
  intro _ h; exact absurd h (Int.not_le.mpr hlt)

theorem art11_public_cap_readings_differ :
    publicCapShare 4000000000 1000000000 = true ∧ publicCapLiteral 1000000000 = false := by decide

/-- Source: Portaria 450/2001 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Anchor projects: proof of application to a support system if the promoters intend to apply, otherwise works already started. -/
def art11AnchorOk (intendsSupport appliedProof worksStarted : Bool) : Bool :=
  if intendsSupport then appliedProof else worksStarted

/-- Source: Portaria 450/2001 [anexo] art. 11 n.º 3 a) e b) (vigor 1900-01-01). The incentive candidatura of an anchor project is timely on the day of the PITER candidatura or up to 30 days before, unless justified and authorized; otherwise it lapses. -/
def art11IncentiveTimely (incentiveDay piterDay : Int) (authorized : Bool) : Bool :=
  authorized || decide (incentiveDay ≤ piterDay ∧ piterDay - incentiveDay ≤ 30)

/-- Source: Portaria 450/2001 [anexo] art. 11 n.º 3 c) e n.º 4 (vigor 1900-01-01). Works of an anchor project applied to the PITER incentive may begin only after the PITER candidatura; on transit to another system the reference date for the start of works is the incentive candidatura date. -/
def art11WorksStartOk (worksStart piterDay : Int) : Bool := decide (piterDay < worksStart)

/-! ## Art. 14, 15 — effects and sanctions -/

/-- Source: Portaria 450/2001 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Once declared a PITER, promoters may present their type b)-d) projects to the associated incentive system. -/
def art14MayApply (declared : Bool) (t : ProjType) : Bool := declared && t != .prep

/-- Source: Portaria 450/2001 [anexo] art. 14 n.º 3 (vigor 1900-01-01). After a refusal, a new pre-candidatura is allowed only two years (24 months) after the presentation of the refused candidatura. -/
def art14NewPreCandAllowed (monthsSinceRefusedCand : Nat) : Bool := decide (24 ≤ monthsSinceRefusedCand)

structure Sanction where
  newPiterBarYears : Nat
  poeBarYears : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 15 n.º 2 e n.º 3 (vigor 1900-01-01). Breach of the concerted commitment: 3 years barred from any new PITER; if due to false information or falsified data, also 5 years barred from all POE support. -/
def art15Sanction (breach falseInfo : Bool) : Sanction :=
  if !breach then ⟨0, 0⟩ else if falseInfo then ⟨3, 5⟩ else ⟨3, 0⟩

/-! ## Art. 16 — new projects -/

/-- Source: Portaria 450/2001 [anexo] art. 16 n.º 1 (vigor 1900-01-01). A new project may join during execution if accepted by a majority of promoters, proposed by the PITER promoter, fits the strategy, ends within the PITER term and meets the conditions b)-d) referred to in art. 3 n.º 2. -/
def art16Admissible (accepting promoters : Nat) (proposed fitsStrategy : Bool)
    (projectEnd piterEnd : Nat) (p : Art3Project) : Bool :=
  decide (promoters < 2 * accepting) && proposed && fitsStrategy && decide (projectEnd ≤ piterEnd) &&
  p.designApprovedOrNA && p.licensedOrNA && p.financingSecured

theorem art16_tie_fails (n e pe : Nat) (b c : Bool) (p : Art3Project) :
    art16Admissible n (2 * n) b c e pe p = false := by
  simp [art16Admissible]

/-- The art. 3 n.º 1 e) limits are not carried over to new projects. -/
theorem art16_timing_limits_not_required :
    ∃ p, art3TimingOk p = false ∧ art16Admissible 2 3 true true 10 20 p = true :=
  ⟨⟨true, true, true, true, false, some 24, none, 90000⟩, by decide, by decide⟩

/-! ## Art. 19 — exclusions -/

inductive Works where
  | construction | remodelOrExpansion
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Excluded: construction of establishments run wholly or partly in timeshare; remodelling or expansion only if run wholly in timeshare. -/
def art19TimeshareExcluded (w : Works) (timeshareShare : Rate) : Bool :=
  match w with
  | .construction => decide (0 < timeshareShare)
  | .remodelOrExpansion => decide (100000 ≤ timeshareShare)

theorem art19_asymmetry :
    art19TimeshareExcluded .construction 1000 = true ∧ art19TimeshareExcluded .remodelOrExpansion 99000 = false := by
  decide

/-- Source: Portaria 450/2001 [anexo] art. 19 n.º 2 (vigor 1900-01-01). An establishment previously supported by the POE in similar measures needs one year since the earlier candidatura and the earlier project concluded. -/
def art19PriorSupportOk (previouslySupported : Bool) (monthsSincePrevCand : Nat) (prevConcluded : Bool) : Bool :=
  !previouslySupported || (decide (12 ≤ monthsSincePrevCand) && prevConcluded)

/-! ## Art. 20 — eligibility of promoters -/

structure Promoter where
  constituted : Bool              -- a)
  constitutedWithin60wd : Bool    -- n.º 4
  registrationRequested : Bool    -- n.º 4
  capacity : Bool                 -- b)
  licensed : Bool                 -- c)
  accounts : Bool                 -- d)
  taxSocialSecurityClear : Bool   -- e)
  techMgmtCapacity : Bool         -- f)
  financialBalance : Bool         -- g) (anexo A n.º 2)
  commitsAffectation : Bool       -- h)
  priorObligationsOk : Bool       -- i)
  hasTraining : Bool
  fseRulesOk : Bool               -- j)
  declaresAccess : Bool           -- n.º 3
  deriving Repr

inductive Moment where
  | candidatura | contract
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 20 n.º 1 a) e n.º 4 (vigor 1900-01-01). Legally constituted, or constituted in the 60 working days before the candidatura and registration requested. -/
def art20Constituted (p : Promoter) : Bool :=
  p.constituted || (p.constitutedWithin60wd && p.registrationRequested)

/-- Source: Portaria 450/2001 [anexo] art. 20 n.º 1, n.º 2, n.º 3 e n.º 5 (vigor 1900-01-01). Promoter eligibility: a)-e) may be met up to the contract, with a declaration at the candidatura; type a) promoters need only a), c)-g) and i). -/
def art20Eligible (t : ProjType) (m : Moment) (p : Promoter) : Bool :=
  let ae := art20Constituted p && (t == .prep || p.capacity) && p.licensed && p.accounts && p.taxSocialSecurityClear
  let aeOk := match m with
    | .candidatura => p.declaresAccess
    | .contract => ae
  let common := p.techMgmtCapacity && p.financialBalance && p.priorObligationsOk
  if t == .prep then aeOk && common
  else aeOk && common && p.commitsAffectation && (!p.hasTraining || p.fseRulesOk)

/-- Source: Portaria 450/2001 [anexo] art. 20 n.º 1 h) (vigor 1900-01-01). End of the commitment to keep the tourist use and location: end of repayment of a reimbursable incentive, otherwise five years after the contract. -/
def art20CommitmentEnd (contractYear : Nat) (repaymentEndYear : Option Nat) : Nat :=
  repaymentEndYear.getD (contractYear + 5)

/-! ## Art. 21 — eligibility of projects -/

/-- Source: Portaria 450/2001 [anexo] art. 21 n.º 1 d) e n.º 3 a) (vigor 1900-01-01). An acquisition paid partly before the candidatura counts only if the prepayment is a deposit of at most 50 % of its cost. -/
def art21AcquisitionCounts (prepaidDeposit prepaidOther cost : Cents) : Bool :=
  decide (prepaidOther = 0) && decide (2 * prepaidDeposit ≤ cost)

/-- Source: Portaria 450/2001 [anexo] art. 21 n.º 1 d) e n.º 3 a) (vigor 1900-01-01). A study made before the candidatura counts if less than one year old; for types b)-d), less than two years in justified cases. -/
def art21StudyCounts (t : ProjType) (justified : Bool) (monthsOld : Option Nat) : Bool :=
  match monthsOld with
  | none => true
  | some m => decide (m < 12) || (justified && t != .prep && decide (m < 24))

/-- Source: Portaria 450/2001 [anexo] art. 21 n.º 1 e) (vigor 1900-01-01). Execution in at most two years unless justified and authorized, and always within the PITER term. -/
def art21ExecutionOk (months : Nat) (authorized : Bool) (endMonth piterEnd : Nat) : Bool :=
  (decide (months ≤ 24) || authorized) && decide (endMonth ≤ piterEnd)

/-- Source: Portaria 450/2001 [anexo] art. 21 n.º 2 a) (vigor 1900-01-01). Type c) and d) projects: total investment above 150 000 €. -/
def art21MinInvestment (inv : Cents) : Bool := decide (15000000 < inv)

theorem art21_exactly_150k_fails : art21MinInvestment 15000000 = false := by decide

/-- Source: Portaria 450/2001 [anexo] art. 21 n.º 1 a)-g), n.º 2 e n.º 3 b)-d) (vigor 1900-01-01). Judgement conditions (strategy, interest for tourism, grounds, financing, training plan, viability, own funds, large-project procedure; for type a) the operating unit data) as one input, with the decidable ones. -/
def art21Eligible (t : ProjType) (judgement : Bool) (inv : Cents) (months : Nat) (authorized : Bool)
    (endMonth piterEnd : Nat) : Bool :=
  judgement &&
  match t with
  | .prep => true
  | .common => art21ExecutionOk months authorized endMonth piterEnd
  | .privateOther | .anchor => art21ExecutionOk months authorized endMonth piterEnd && art21MinInvestment inv

/-! ## Art. 22 — selection -/

/-- Source: Portaria 450/2001 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Not supportable with a total score under 50 or a zero score on adequacy to the PITER (criterion a)); the weighting is in anexo A. -/
def art22Supportable (total scoreA : Nat) : Bool := decide (50 ≤ total) && decide (scoreA ≠ 0)

/-! ## Art. 23 — eligible expenses -/

/-- Source: Portaria 450/2001 [anexo] art. 23 n.º 1.3 a) (vigor 1900-01-01). Golf land cap (10⁻⁵ cent), lesser of 30 % of project cost and 50 % of land value. -/
def art23GolfCapLesser (projectCost landValue : Cents) : Int := min (projectCost * 30000) (landValue * 50000)
/-- Greater-of reading of the same words. -/
def art23GolfCapGreater (projectCost landValue : Cents) : Int := max (projectCost * 30000) (landValue * 50000)

theorem art23_golf_readings_differ : art23GolfCapLesser 100000000 100000000 ≠ art23GolfCapGreater 100000000 100000000 := by
  decide

/-- Source: Portaria 450/2001 [anexo] art. 23 n.º 1.3 f) (vigor 1900-01-01). Antique furniture: 50 % of an external valuation, only if the establishment requires it (10⁻⁵ cent). -/
def art23AntiqueFurniture (valuation : Cents) (required externalValuer : Bool) : Int :=
  if required && externalValuer then valuation * 50000 else 0

/-- Source: Portaria 450/2001 [anexo] art. 23 n.º 1.3 m) (vigor 1900-01-01). For non-PME, patents, licences and know-how at most 25 % of eligible tangible fixed capital. -/
def art23PatentsOk (pme : Bool) (patents tangible : Cents) : Bool := pme || decide (4 * patents ≤ tangible)

/-- Source: Portaria 450/2001 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Type b) common actions are co-financed only if decisive for the PITER and not direct support to a single firm. -/
def art23CommonActionOk (decisive directSupportSingle : Bool) : Bool := decisive && !directSupportSingle

inductive ExpenseItem where
  | buildingPurchase (derelictOrUnfinished : Bool)
  | land (forGolf : Bool)
  | vehicle (isCar animation declaredInterest : Bool)
  | usedGoods (antiqueFurniture : Bool)
  | internalCosts (trainingAllowedByFSE : Bool)
  | goodwillOrSpaceRights | furnitureNotEssential | aircraft | interestDuringConstruction | workingCapital
  | prepStudyInExtension
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 23 n.º 3 a)-l) (vigor 1900-01-01). Whether an item escapes the exclusions of n.º 3 (with the exceptions it refers to). -/
def art23NotExcluded (t : ProjType) : ExpenseItem → Bool
  | .buildingPurchase d => d && (t == .privateOther || t == .anchor)
  | .land g => g && (t == .privateOther || t == .anchor)
  | .vehicle car anim decl => !car && anim && decl
  | .usedGoods a => a
  | .internalCosts fse => fse
  | .goodwillOrSpaceRights | .furnitureNotEssential | .aircraft | .interestDuringConstruction
  | .workingCapital => false
  | .prepStudyInExtension => t != .prep
  | .other => true

/-- Source: Portaria 450/2001 [anexo] art. 23 n.º 4 (vigor 1900-01-01). Remodelling of apartment hotels etc. or partial timeshare: expenses of units in tourist use plus common parts in that proportion (floored to the cent). -/
def art23TouristProportion (touristUnitsExp commonExp : Cents) (touristUnits totalUnits : Nat) : Cents :=
  touristUnitsExp + commonExp * touristUnits / totalUnits

/-! ## Art. 26, 27 — types a) and b) -/

/-- Source: Portaria 450/2001 [anexo] art. 26 n.º 1 e n.º 2 (vigor 1900-01-01). Types a) and b): 75 % of eligible expenses, non-reimbursable. -/
def art26Rate : Rate := 75000

/-- Source: Portaria 450/2001 [anexo] art. 27 (vigor 1900-01-01). Type a) incentive (10⁻⁵ cent): 75 % capped at 100 000 €. -/
def art27IncentivePrep (eligible : Cents) : Int := min (eligible * art26Rate) (10000000 * 100000)

/-- Source: Portaria 450/2001 [anexo] art. 27 (vigor 1900-01-01). Cap (cents) on all type b) projects of a PITER, lesser-of reading of 500 000 € or 5 % of the PITER amount. -/
def art27CapCommonLesser (piterGlobal : Cents) : Cents := min 50000000 (piterGlobal * 5 / 100)
/-- Greater-of reading of the same cap. -/
def art27CapCommonGreater (piterGlobal : Cents) : Cents := max 50000000 (piterGlobal * 5 / 100)

theorem art27_one_alternative_dead (g : Cents) (h : 1000000000 ≤ g) :
    art27CapCommonLesser g = 50000000 ∧ art27CapCommonGreater g = g * 5 / 100 := by
  unfold Cents at *; simp only [art27CapCommonLesser, art27CapCommonGreater]; omega

/-! ## Art. 29-33 — group I -/

structure GroupIProject where
  type : GroupIType
  pme : Bool
  grandeLisboa : Bool
  zoneII : Bool              -- anexo C
  repaymentYears : Nat
  deriving Repr

/-- Source: Portaria 450/2001 [anexo] art. 29 n.º 1 a) e b) e art. 30 n.º 2 (vigor 1900-01-01). Base rate: 25 % (type c)), 40 % (type d)), 30 % for type d) non-PME in Grande Lisboa. -/
def art29BaseRate (p : GroupIProject) : Rate :=
  match p.type with
  | .privateOther => 25000
  | .anchor => if p.grandeLisboa && !p.pme then 30000 else 40000

/-- Source: Portaria 450/2001 [anexo] art. 30 n.º 1 a) e b) (vigor 1900-01-01). Cumulative majorations: +10 points in zone II, +10 points for PME outside Grande Lisboa. -/
def art30Rate (p : GroupIProject) : Rate :=
  art29BaseRate p + (if p.zoneII then 10000 else 0) + (if p.pme && !p.grandeLisboa then 10000 else 0)

/-- Source: Portaria 450/2001 [anexo] art. 29 n.º 1 a), b) e n.º 2 (vigor 1900-01-01). Non-reimbursable share of the group I incentive: none for type c); 25 % for type d), none if non-PME in Grande Lisboa with repayment over five years. -/
def art29NonReimbShare (p : GroupIProject) : Rate :=
  match p.type with
  | .privateOther => 0
  | .anchor => if p.grandeLisboa && !p.pme && decide (5 < p.repaymentYears) then 0 else 25000

/-- Source: Portaria 450/2001 [anexo] art. 31 n.º 2 a) e b) (vigor 1900-01-01). Cap on the realization premium, as a share of the reimbursable incentive: 10 % in Grande Lisboa; outside, 60 % for PME projects under 600 000 €, 45 % otherwise. -/
def art31PremiumCap (pme grandeLisboa : Bool) (investment : Cents) : Rate :=
  if grandeLisboa then 10000 else if pme && decide (investment < 60000000) then 60000 else 45000

/-- Source: Portaria 450/2001 [anexo] art. 31 n.º 1 e n.º 3 (vigor 1900-01-01). Premium (10⁻⁵ cent): the compliance-based amount of anexo A n.º 5, within the cap on the reimbursable incentive (cents). -/
def art31Premium (reimbursable : Cents) (computed : Int) (cap : Rate) : Int :=
  max 0 (min computed (reimbursable * cap))

theorem art31_cliff_600k :
    art31PremiumCap true false 59999999 = 60000 ∧ art31PremiumCap true false 60000000 = 45000 := by decide

/-- Source: Portaria 450/2001 [anexo] art. 32 n.º 1 a) e b) (vigor 1900-01-01). Absolute cap (cents): 1 500 000 € (type c)), 3 750 000 € (type d)). -/
def art32AbsCap : GroupIType → Cents
  | .privateOther => 150000000
  | .anchor => 375000000
/-- Source: Portaria 450/2001 [anexo] art. 32 n.º 1 a) e b) (vigor 1900-01-01). Percentage cap: 15 % (type c)), 30 % (type d)) of eligible expenses. -/
def art32PctCap : GroupIType → Rate
  | .privateOther => 15000
  | .anchor => 30000

/-- Source: Portaria 450/2001 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Group I incentive (10⁻⁵ cent) on eligible expenses `e` after the cap; `lesser` selects the lesser-of reading of «ou», else greater-of. -/
def art32Incentive (lesser : Bool) (p : GroupIProject) (e : Cents) : Int :=
  let a := art32AbsCap p.type * 100000
  let b := e * art32PctCap p.type
  min (e * art30Rate p) (if lesser then min a b else max a b)

/-- Finding (depends on the reading): if the lower limit of art. 32 n.º 1 a) holds, a type c)
project never gets the base rate of art. 29 n.º 1 a). -/
theorem art32_lesser_reading_voids_rate_c (p : GroupIProject) (e : Cents) (ht : p.type = .privateOther)
    (he : 0 < e) : art32Incentive true p e < e * art29BaseRate p := by
  obtain ⟨t, pme, gl, z, r⟩ := p
  unfold Cents at *
  subst ht
  simp only [art32Incentive, art32AbsCap, art32PctCap, art29BaseRate, if_true]
  omega

/-- Finding (depends on the reading): if the lower limit of art. 32 n.º 1 b) holds, a type d)
project never gets more than 30 %. -/
theorem art32_lesser_reading_caps_anchor_at_30 (p : GroupIProject) (e : Cents) (ht : p.type = .anchor) :
    art32Incentive true p e ≤ e * 30000 := by
  obtain ⟨t, pme, gl, z, r⟩ := p
  unfold Cents at *
  subst ht
  simp only [art32Incentive, art32AbsCap, art32PctCap, if_true]
  omega

/-- The other reading: if the higher limit holds, art. 32 n.º 1 a) does not cut a type c) project up
to 3 333 333,33 €, and the defect disappears. -/
theorem art32_greater_reading_small_c_uncut (p : GroupIProject) (e : Cents) (ht : p.type = .privateOther)
    (he : 0 ≤ e) (hs : e ≤ 333333333) : art32Incentive false p e = e * art30Rate p := by
  obtain ⟨t, pme, gl, z, r⟩ := p
  unfold Cents at *
  subst ht
  simp only [art32Incentive, art32AbsCap, art32PctCap, art30Rate, art29BaseRate]
  cases pme <;> cases gl <;> cases z <;> simp <;> omega

inductive RepayCategory where
  | hotelConstruction | listedB | other
  deriving DecidableEq, Repr

structure RepayTerms where
  total : Nat
  grace : Nat
  amort : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 450/2001 [anexo] art. 33 n.º 1 a)-c) (vigor 1900-01-01). Maximum total, grace and amortization years from first use: 12/4/8 (hotel construction), 8/3/5 (remodelling, campsites, rural tourism, golf, marinas, …), 6/2/4 (others). -/
def art33Max : RepayCategory → RepayTerms
  | .hotelConstruction => ⟨12, 4, 8⟩
  | .listedB => ⟨8, 3, 5⟩
  | .other => ⟨6, 2, 4⟩

/-- Source: Portaria 450/2001 [anexo] art. 33 n.º 1 e n.º 2 (vigor 1900-01-01). A plan respects the component caps and the total, the total being raised by one year if authorized by despacho. -/
def art33PlanOk (c : RepayCategory) (authorized : Bool) (grace amort : Nat) : Bool :=
  decide (grace ≤ (art33Max c).grace) && decide (amort ≤ (art33Max c).amort) &&
  decide (grace + amort ≤ (art33Max c).total + (if authorized then 1 else 0))

theorem art33_components_sum_to_total (c : RepayCategory) :
    (art33Max c).grace + (art33Max c).amort = (art33Max c).total := by cases c <;> rfl

theorem art33_extension_unusable_with_component_caps (c : RepayCategory) (g a : Nat) :
    art33PlanOk c true g a = art33PlanOk c false g a := by
  cases c <;> simp only [art33PlanOk, art33Max] <;>
    (apply Bool.eq_iff_iff.mpr; simp only [Bool.and_eq_true, decide_eq_true_eq, if_true]; omega)

/-- Source: Portaria 450/2001 [anexo] art. 33 n.º 4 (vigor 1900-01-01). Semiannual instalments, the first due six months after the grace period: month (from first use) of instalment `k` (from 0); `2 × amort` instalments. -/
def art33InstalmentMonth (grace k : Nat) : Nat := 12 * grace + 6 + 6 * k

theorem art33_last_instalment_at_term_end (g a : Nat) (ha : 1 ≤ a) :
    art33InstalmentMonth g (2 * a - 1) = 12 * (g + a) := by
  simp only [art33InstalmentMonth]; omega

/-! ## Art. 34-36 — group II -/

inductive GroupIIKind where
  | trainingGeneral | trainingSpecific | otherIntangible
  deriving DecidableEq, Repr

structure GroupIIProject where
  pme : Bool
  outsideLVT : Bool          -- outside Lisboa e Vale do Tejo
  nonVocational : Bool       -- 35 n.º 3 a)
  disadvantaged : Bool       -- 35 n.º 3 b)
  deriving Repr

/-- Source: Portaria 450/2001 [anexo] art. 34 n.º 1 e n.º 2 (vigor 1900-01-01). Group II: 30 % non-reimbursable. -/
def art34BaseRate : Rate := 30000

/-- Source: Portaria 450/2001 [anexo] art. 35 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Majorations: +5 outside Lisboa e Vale do Tejo; PME +20 general training, +10 specific training, +15 other intangibles; training +25 non-vocational, +10 disadvantaged workers. -/
def art35Rate (k : GroupIIKind) (p : GroupIIProject) : Rate :=
  let training := k != .otherIntangible
  art34BaseRate + (if p.outsideLVT then 5000 else 0) +
  (if p.pme then (match k with
      | .trainingGeneral => 20000 | .trainingSpecific => 10000 | .otherIntangible => 15000) else 0) +
  (if training && p.nonVocational then 25000 else 0) + (if training && p.disadvantaged then 10000 else 0)

/-- Source: Portaria 450/2001 [anexo] art. 36 n.º 1 a) e b) e n.º 2 (vigor 1900-01-01). Final rate: training capped by anexo B (parameter), other intangibles by 50 %; for non-PME, other intangibles go under de minimis (flag). -/
def art36Rate (anexoB : GroupIIKind → Rate) (k : GroupIIKind) (p : GroupIIProject) : Rate :=
  min (art35Rate k p) (match k with | .otherIntangible => 50000 | _ => anexoB k)

def art36DeMinimis (pme : Bool) (k : GroupIIKind) : Bool := !pme && k == .otherIntangible

theorem art36_other_intangible_cap_never_binds (p : GroupIIProject) :
    art35Rate .otherIntangible p ≤ 50000 := by
  obtain ⟨a, b, c, d⟩ := p
  cases a <;> cases b <;> simp [art35Rate, art34BaseRate]

theorem art35_max_rate (k : GroupIIKind) (p : GroupIIProject) : art35Rate k p ≤ 90000 := by
  obtain ⟨a, b, c, d⟩ := p
  cases k <;> cases a <;> cases b <;> cases c <;> cases d <;> simp [art35Rate, art34BaseRate]

/-! ## Art. 37 — global cap -/

/-- Source: Portaria 450/2001 [anexo] art. 37 (vigor 1900-01-01). The ESB of all incentives may not exceed 50 % (PME) or 45 % (others) of eligible expenses, for type b) with a private promoter and types c), d). -/
def art37Ok (t : ProjType) (privatePromoter pme : Bool) (esb eligible : Cents) : Bool :=
  let applies := match t with
    | .common => privatePromoter
    | .privateOther | .anchor => true
    | .prep => false
  !applies || decide (esb * 100000 ≤ eligible * (if pme then 50000 else 45000))

/-- With the ESB of a grant equal to its nominal amount, the 75 % of art. 26 always exceeds the art. 37 cap for a private type b) project. -/
theorem art26_vs_art37_private_common (pme : Bool) (e : Cents) (he : 0 < e) :
    e * art26Rate > e * (if pme then 50000 else 45000) := by
  unfold Cents at *; cases pme <;> simp [art26Rate] <;> omega

end Law.Acts.Portaria_450_2001.P013
