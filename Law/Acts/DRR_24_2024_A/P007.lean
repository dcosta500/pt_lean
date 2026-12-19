import Law.Common

/-!
# DRR 24/2024/A batch 007 — Azores regulation of support for cultural activities (regulating the
RJAAC): support tiers, project categories, edition support, applications, appraisal commissions,
procedure, appraisal criteria, payment, and study / training / creation grants

## Articles formalized (text read from `data/dre.sqlite3`)
* `[corpo] art. 3`: despacho fixing the amounts by 31 December of the previous year (`amountsDespachoOnTime`);
  the eight tiers 50 000 € … 500 € (`tierAmount`); biennial commitment = 2 × tier (`biennialAmount`);
  singular supports ≥ 60 % of the total (`singularShareOk`); redistribution of unawarded amounts
  between tiers (`redistributedShare`), from singular to sustained (`transferUnawardedSingular`),
  or exceptionally to one project (`singleProjectAllowed`); support ≤ 75 % of the budget
  (`supportWithinBudgetCap`); tier-a) exclusivity (`tierAExclusivityOk`).
* `[corpo] art. 5`: routing of multi-area projects (`routeProject`) and the two categories
  (`sustainedEligible`, `singularEligible`).
* `[corpo] art. 7`: who may apply for edition support (`editionApplicantEligible`), print-run and
  content requirements (`editionRequirementsMet`, `minPrintRun`), exclusions (`editionExcluded`).
* `[corpo] art. 10` n.os 6–7: application period 30–90 days ending by 30 September
  (`applicationPeriodOk`); second phase only for tiers e)–h), ending by 31 March
  (`secondPhaseOk`).
* `[corpo] art. 12`: commission composition (`Commission`, `commissionCompositionOk`), additional
  commission above 100 applications (`commissionsRequired`), gratification eligibility
  (`gratificationEligible`) and who bears travel expenses (`expensePayer`).
* `[corpo] art. 13`: deadlines of the procedure (`draftDecisionDue`, `additionalElementsDue`,
  `finalAdmissibilityDue`, `appraisalDue`, `homologationDeadline`).
* `[corpo] art. 15`: the two weight tables (`weightsAC`, `weightsD`), the final score
  (`weightedSum`, `finalScore`), eligibility ≥ 50 % or ≥ 75 % for tier a) (`eligibleScore`).
* `[corpo] art. 17`: payment of 60 % + 40 % (≥ 5000 €) or a single instalment
  (`paymentPlan`), biennial supports per annuity (`biennialAnnuityPlan`), payment and report dates
  (`secondTrancheDate`, `finalReportDue`).
* `[corpo] art. 18`: despacho on grant areas by 31 January (`grantAreasDespachoOnTime`).
* `[corpo] art. 20`: monthly grant 65 % / 40 % of the regional minimum wage (`monthlyGrant`),
  semester payment (`semesterPayment`), travel reimbursement (`travelReimbursement`).
* `[corpo] art. 22`: restitution on renunciation and on failure (`restitutionOwed`), the three-year
  duty to apply to regional public competitions (`postCourseBreach`).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); 60 % / 40 % / 75 % kept exact via
  `Law.scaled` (units of 10⁻⁵ cent); the statute does not round.
* The regional minimum wage (RMMG-RAA), the subsídio social de mobilidade value, the RJAAC
  rule on failure without justification, holidays, and all judgment facts ("devidamente
  justificado", "área predominante", "cruzamentos disciplinares", "mérito") are inputs.
* Art. 13 n.os 1, 3, 5 say "dias" and are counted as calendar days; only n.º 2 says "dias úteis"
  (weekends + a holiday predicate). Whether CPA counting applies to n.os 1/3/5 was not examined.
* Art. 15: subcriterion scores are in thousandths of a point (0..20 000 = 0..20 points, art. 14
  n.º 2 averages need not be integers); `finalScore` is in milli-percent. Eligibility (n.os 5–6) is
  measured on the n.º 3 score, before the majorations of n.º 4, as the text says
  ("pontuação final definida nos termos do n.º 3").
* Art. 17 n.º 1 b): "30 dias após a conclusão do projeto e aprovação do relatório final" is read
  as 30 days after the later of the two events (`secondTrancheDate`).
* Art. 17 n.º 3 has two readings for biennial supports whose annual value is below 5000 €
  (tiers f)–h)): "nos termos do n.º 1" literally (always 60/40) vs. the annual value choosing
  between n.os 1 and 2. `biennialAnnuityPlan` takes the reading as a flag; the readings differ
  exactly below 5000 € (`biennial_readings_differ`).
* Art. 20 n.º 2 b) "desde que não exceda o valor … do subsídio social de mobilidade": a condition
  (all-or-nothing) or a cap. Both are encoded (`TravelReading`); they differ exactly when the
  fare exceeds the value (`travel_readings_differ`).

## Theorems of note
* `tiers_strictly_decreasing`, `weightsAC_total`, `weightsD_total` (both tables sum to 100 %),
  `finalScore_le_100`, `tierA_threshold_cliff`, `min_budget_for_tier` (n.º 9: the budget must be
  ≥ 4/3 of the support), `payment_cliff_at_5000` (4999,99 € paid in full at signature, 5000 € only
  3000 € up front), `second_phase_tiers_payment` (tier e) is split, f)–h) single),
  `second_phase_chain_fits` (2027: worst-case second phase reaches appraisal before the 31 July
  homologation deadline), `commission_cliff`, `routing_gap` (a multi-area project with no
  predominant area and no disciplinary crossing has no rule in art. 5 — a drafting gap, noted, not a
  finding), `voting_members_odd`.

## Findings
None.

## Notes (not findings)
* Art. 3 n.º 4 (≥ 60 % singular) concerns the planned allocation; n.º 6 later moves unawarded
  singular amounts to sustained supports, so the awarded singular share can fall below 60 %.
* Art. 7 n.º 1 a) refers to a majoração "nos termos do n.º 5 do artigo 14.º"; art. 14 n.º 5 (read)
  only says the majorations are fixed by despacho, so the size of the bonus is a parameter.
* Art. 18's title mentions the number of grants and an application date, but the text only fixes
  the thematic areas by despacho before 31 January.
* Art. 10 n.os 1, 3, 4 (platform, manual, form contents) and art. 12 n.os 3, 4, 7, 8 are
  organisational and not encoded beyond the parts above.
-/

namespace Law.Acts.DRR_24_2024_A.P007

open Law

/-! ## Art. 3 — support amounts -/

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 1 (vigor 2026-08-20). The amounts despacho must be published by 31 December of the year before the activities. -/
def amountsDespachoOnTime (activityYear : Nat) (published : Date) : Bool :=
  decide (published ≤ ⟨activityYear - 1, 12, 31⟩)

/-- The eight tiers of art. 3 n.º 2 a)–h). -/
inductive Tier | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 2 (vigor 2026-08-20). Tier amounts in cents, for the artistic areas of RJAAC art. 2 a). -/
def tierAmount : Tier → Cents
  | .a => 5000000 | .b => 2500000 | .c => 1500000 | .d => 1000000
  | .e => 500000  | .f => 250000  | .g => 100000  | .h => 50000

def tierRank : Tier → Nat
  | .a => 0 | .b => 1 | .c => 2 | .d => 3 | .e => 4 | .f => 5 | .g => 6 | .h => 7

def allTiers : List Tier := [.a, .b, .c, .d, .e, .f, .g, .h]

theorem tiers_strictly_decreasing :
    ∀ s ∈ allTiers, ∀ t ∈ allTiers, tierRank s < tierRank t → tierAmount t < tierAmount s := by
  decide

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 3 (vigor 2026-08-20). A sustained multi-year project may take a biennial commitment of twice its tier amount (contract under RJAAC art. 5). -/
def biennialAmount (sustainedPluriannual : Bool) (t : Tier) : Option Cents :=
  if sustainedPluriannual then some (2 * tierAmount t) else none

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 4 (vigor 2026-08-20). The amount for singular supports is at least 60 % of the total of n.º 1. -/
def singularShareOk (singular total : Cents) : Bool :=
  decide (singular * 100000 ≥ total * 60000)

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 5 (vigor 2026-08-20). Share of an unawarded tier amount (no candidates / inadmissible) passing to another tier, proportional to that tier's amount among the remaining tiers (floored: the text does not round). -/
def redistributedShare (unawarded tierBudget remainingTotal : Cents) : Cents :=
  if remainingTotal = 0 then 0 else unawarded * tierBudget / remainingTotal

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 6 (vigor 2026-08-20). Unawarded singular amounts pass to the sustained supports; returns (singular, sustained). -/
def transferUnawardedSingular (singularPlanned singularAwarded sustained : Cents) : Cents × Cents :=
  (singularAwarded, sustained + (singularPlanned - singularAwarded))

theorem transfer_conserves_total (p a s : Cents) :
    (transferUnawardedSingular p a s).1 + (transferUnawardedSingular p a s).2 = p + s := by
  unfold Cents at *; simp only [transferUnawardedSingular]; omega

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 7 (vigor 2026-08-20). Unawarded amounts may exceptionally go to a single project only with justification and a despacho of the culture member. -/
def singleProjectAllowed (justified despacho : Bool) : Bool := justified && despacho

/-- Source: DRR 24/2024/A [corpo] art. 3 n.os 8–9 (vigor 2026-08-20). The support resulting from the chosen tier may not exceed 75 % of the project budget. -/
def supportWithinBudgetCap (support budget : Cents) : Bool :=
  decide (support * 100000 ≤ budget * 75000)

/-- n.º 9 forces a budget of at least 4/3 of the tier: e.g. tier a) needs ≥ 66 666,67 €. -/
theorem min_budget_for_tier (support budget : Cents) :
    supportWithinBudgetCap support budget = true ↔ 4 * support ≤ 3 * budget := by
  simp only [supportWithinBudgetCap, decide_eq_true_eq]
  show support * 100000 ≤ budget * 75000 ↔ 4 * support ≤ 3 * budget
  unfold Cents at *
  omega

/-- Source: DRR 24/2024/A [corpo] art. 3 n.º 10 (vigor 2026-08-20). An applicant to tier a) may not apply to any other RJAAC project. -/
def tierAExclusivityOk (tiersApplied : List Tier) (otherRjaacApplications : Nat) : Bool :=
  if tiersApplied.contains .a then tiersApplied.length == 1 && otherRjaacApplications == 0 else true

/-! ## Art. 5 — projects of RJAAC art. 2 a) -/

/-- Where a project is filed. -/
inductive Route | singleArea | predominantArea | interdisciplinary | noRule
  deriving DecidableEq, Repr

/-- Source: DRR 24/2024/A [corpo] art. 5 n.os 1–2 (vigor 2026-08-20). Multi-area projects go to the predominant area; if none can be determined and they cross disciplines, to "programas interdisciplinares". -/
def routeProject (multiArea predominantDeterminable crossDisciplinary : Bool) : Route :=
  if !multiArea then .singleArea
  else if predominantDeterminable then .predominantArea
  else if crossDisciplinary then .interdisciplinary
  else .noRule

/-- Art. 5 leaves a multi-area project without a predominant area and without crossings unrouted. -/
theorem routing_gap : routeProject true false false = .noRule := rfl

/-- Source: DRR 24/2024/A [corpo] art. 5 n.º 3 a) (vigor 2026-08-20). Sustained support: sequential activity, annual or multi-year award, diachrony of at least four years. -/
def sustainedEligible (sequential : Bool) (diachronyYears : Nat) : Bool :=
  sequential && decide (diachronyYears ≥ 4)

/-- Source: DRR 24/2024/A [corpo] art. 5 n.º 3 b) (vigor 2026-08-20). Singular support: one-off, single award. -/
def singularEligible (oneOff singleAward : Bool) : Bool := oneOff && singleAward

/-! ## Art. 7 — edition support -/

inductive Publisher
  | regionalPublisher
  | nationalPublisher (azoreanAuthorOrTheme : Bool)
  | otherPrivateEntity (seatInAzores : Bool) (yearsRegularActivity : Nat)

/-- Source: DRR 24/2024/A [corpo] art. 7 n.º 1 (vigor 1900-01-01). Applicants for edition-cost support (regional publishers get a majoração of art. 14 n.º 5; national ones only for Azorean authors / açorianidade; other private entities with seat and ≥ 2 years of regular publishing in the Azores). -/
def editionApplicantEligible : Publisher → Bool
  | .regionalPublisher => true
  | .nationalPublisher az => az
  | .otherPrivateEntity seat yrs => seat && decide (yrs ≥ 2)

/-- Source: DRR 24/2024/A [corpo] art. 7 n.º 1 a) (vigor 1900-01-01). Regional publishers' support is majorated (amount set under art. 14 n.º 5: a parameter). -/
def editionSupportWithBonus (p : Publisher) (base bonus : Cents) : Cents :=
  match p with
  | .regionalPublisher => base + bonus
  | _ => base

/-- Source: DRR 24/2024/A [corpo] art. 7 n.º 2 a) (vigor 1900-01-01). Minimum print run: 300 for an author's first work, 500 otherwise. -/
def minPrintRun (firstWork : Bool) : Nat := if firstWork then 300 else 500

/-- Source: DRR 24/2024/A [corpo] art. 7 n.º 2 (vigor 1900-01-01). Requirements for books, CD and DVD: print run, not a reprint, not a yearbook / periodical / offprint / monographic issue / research publication. -/
def editionRequirementsMet (firstWork : Bool) (printRun : Nat) (reprint periodicalLike research : Bool) : Bool :=
  decide (printRun ≥ minPrintRun firstWork) && !reprint && !periodicalLike && !research

/-- Source: DRR 24/2024/A [corpo] art. 7 n.º 3 (vigor 1900-01-01). Excluded: works already published at submission; public-domain authors not listed in the call (RJAAC art. 11). -/
def editionExcluded (alreadyPublished publicDomain inCall : Bool) : Bool :=
  alreadyPublished || (publicDomain && !inCall)

/-! ## Art. 10 — application periods -/

/-- Source: DRR 24/2024/A [corpo] art. 10 n.º 6 (vigor 2026-08-20). Application period of 30 to 90 days, ending no later than 30 September (`lengthDays` counted by the caller). -/
def applicationPeriodOk (lengthDays : Nat) (endDate : Date) : Bool :=
  decide (30 ≤ lengthDays) && decide (lengthDays ≤ 90) && decide (endDate ≤ ⟨endDate.y, 9, 30⟩)

/-- Source: DRR 24/2024/A [corpo] art. 10 n.º 7 (vigor 2026-08-20). The second phase is only for singular supports of tiers e)–h) and ends by 31 March of the activity year. -/
def secondPhaseOk (singular : Bool) (t : Tier) (activityYear : Nat) (endDate : Date) : Bool :=
  singular && decide (tierRank t ≥ 4) && decide (endDate ≤ ⟨activityYear, 3, 31⟩)

/-! ## Art. 12 — appraisal commissions -/

structure Commission where
  externalVoting : Nat
  internalRapporteur : Nat   -- without vote
  alternates : Nat

/-- Source: DRR 24/2024/A [corpo] art. 12 n.º 1 (vigor 2026-08-20). Three external members, one non-voting internal rapporteur, two alternates. -/
def commissionCompositionOk (c : Commission) : Bool :=
  c.externalVoting == 3 && c.internalRapporteur == 1 && c.alternates == 2

theorem voting_members_odd (c : Commission) (h : commissionCompositionOk c = true) :
    c.externalVoting % 2 = 1 := by
  simp only [commissionCompositionOk, Bool.and_eq_true, beq_iff_eq] at h; omega

/-- Source: DRR 24/2024/A [corpo] art. 12 n.º 2 (vigor 2026-08-20). Above 100 applications in an area, a second commission (one for sustained, one for singular). -/
def commissionsRequired (applications : Nat) : Nat := if applications > 100 then 2 else 1

theorem commission_cliff : commissionsRequired 100 = 1 ∧ commissionsRequired 101 = 2 := by decide

/-- Source: DRR 24/2024/A [corpo] art. 12 n.º 5 (vigor 2026-08-20). Gratification only for members with no public-service employment bond and not employed by a public-law entity or public-sector company. -/
def gratificationEligible (publicServiceBond publicEntityEmployee : Bool) : Bool :=
  !publicServiceBond && !publicEntityEmployee

inductive Payer | serviceOfOrigin | cultureDepartment
  deriving DecidableEq, Repr

/-- Source: DRR 24/2024/A [corpo] art. 12 n.º 6 (vigor 2026-08-20). Travel and subsistence costs: the service of origin for regional-administration workers, otherwise the culture department. -/
def expensePayer (regionalAdminWorker : Bool) : Payer :=
  if regionalAdminWorker then .serviceOfOrigin else .cultureDepartment

/-! ## Art. 13 — procedure deadlines -/

def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool :=
  decide (t.weekday < 5) && !holiday t

/-- First business day strictly after `t` (searches 30 days). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Date :=
  go 30 (t.addDays 1)
where
  go : Nat → Date → Date
    | 0, d => d
    | f + 1, d => if isBusinessDay holiday d then d else go f (d.addDays 1)

def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addBusinessDays holiday (nextBusinessDay holiday t) k

/-- Source: DRR 24/2024/A [corpo] art. 13 n.º 1 (vigor 2026-08-20). The draft admissibility decision (with tiers) is published within 30 days of the end of the application period. -/
def draftDecisionDue (applicationEnd : Date) : Date := applicationEnd.addDays 30

/-- Source: DRR 24/2024/A [corpo] art. 13 n.º 2 (vigor 2026-08-20). Additional elements requested must be delivered within five working days, or the application is excluded. -/
def additionalElementsDue (holiday : Date → Bool) (request : Date) : Date :=
  addBusinessDays holiday request 5

def excludedForLateElements (holiday : Date → Bool) (request delivered : Date) : Bool :=
  decide (additionalElementsDue holiday request < delivered)

/-- Source: DRR 24/2024/A [corpo] art. 13 n.º 3 (vigor 2026-08-20). Final admissibility decision at most 15 days after delivery of the elements. -/
def finalAdmissibilityDue (delivery : Date) : Date := delivery.addDays 15

/-- Source: DRR 24/2024/A [corpo] art. 13 n.º 5 (vigor 2026-08-20). The commissions appraise admitted applications within 30 days of the publication of n.º 1. -/
def appraisalDue (draftPublished : Date) : Date := draftPublished.addDays 30

/-- Source: DRR 24/2024/A [corpo] art. 13 n.º 6 (vigor 2026-08-20). Homologation of the minutes by 31 May, or 31 July for second-phase applications (art. 10 n.º 7). -/
def homologationDeadline (year : Nat) (secondPhase : Bool) : Date :=
  if secondPhase then ⟨year, 7, 31⟩ else ⟨year, 5, 31⟩

/-- Worst case second phase in 2027 (ends 31 March): draft by 30 April, appraisal by 30 May,
well before the 31 July homologation deadline; for every end date in Jan..Mar 2027. -/
theorem second_phase_chain_fits :
    ∀ k < 90, appraisalDue (draftDecisionDue (Date.addDays ⟨2027, 1, 1⟩ k))
      ≤ homologationDeadline 2027 true := by
  decide +kernel

/-! ## Art. 15 — appraisal criteria -/

/-- Six subcriterion scores, each in thousandths of a point (max 20 points = 20 000). -/
structure Scores where
  s1 : Nat
  s2 : Nat
  s3 : Nat
  s4 : Nat
  s5 : Nat
  s6 : Nat

/-- Weights in percent, in the order a) i), a) ii), b) i), b) ii), c) i), c) ii). -/
structure Weights where
  w1 : Nat
  w2 : Nat
  w3 : Nat
  w4 : Nat
  w5 : Nat
  w6 : Nat

/-- Source: DRR 24/2024/A [corpo] art. 15 n.º 1 (vigor 2026-08-20). Weights for RJAAC art. 2 a) and c): 30, 30, 10, 10, 10, 10 %. -/
def weightsAC : Weights := ⟨30, 30, 10, 10, 10, 10⟩

/-- Source: DRR 24/2024/A [corpo] art. 15 n.º 2 (vigor 2026-08-20). Weights for RJAAC art. 2 d): 30, 10, 20, 20, 10, 10 %. -/
def weightsD : Weights := ⟨30, 10, 20, 20, 10, 10⟩

def Weights.total (w : Weights) : Nat := w.w1 + w.w2 + w.w3 + w.w4 + w.w5 + w.w6

theorem weightsAC_total : weightsAC.total = 100 := rfl
theorem weightsD_total : weightsD.total = 100 := rfl

/-- Source: DRR 24/2024/A [corpo] art. 15 n.º 3 (vigor 2026-08-20). Sum of scores × weights (thousandths of a point × percent). -/
def weightedSum (w : Weights) (s : Scores) : Nat :=
  s.s1 * w.w1 + s.s2 * w.w2 + s.s3 * w.w3 + s.s4 * w.w4 + s.s5 * w.w5 + s.s6 * w.w6

/-- Source: DRR 24/2024/A [corpo] art. 15 n.º 3 (vigor 2026-08-20). Final score in milli-percent: weighted sum divided by 20 (the top score per criterion). -/
def finalScore (w : Weights) (s : Scores) : Nat := weightedSum w s / 20

def Scores.valid (s : Scores) : Prop :=
  s.s1 ≤ 20000 ∧ s.s2 ≤ 20000 ∧ s.s3 ≤ 20000 ∧ s.s4 ≤ 20000 ∧ s.s5 ≤ 20000 ∧ s.s6 ≤ 20000

/-- The n.º 3 score stays within 0..100 % for both weight tables. -/
theorem finalScore_le_100 (s : Scores) (h : s.valid) :
    finalScore weightsAC s ≤ 100000 ∧ finalScore weightsD s ≤ 100000 := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := h
  simp only [finalScore, weightedSum, weightsAC, weightsD]
  constructor <;> omega

/-- Source: DRR 24/2024/A [corpo] art. 15 n.os 5–6 (vigor 2026-08-20). Eligible with ≥ 50 % of the n.º 3 score, or ≥ 75 % for the first tier (art. 3 n.º 2 a)); compared exactly on the weighted sum. -/
def eligibleScore (w : Weights) (s : Scores) (t : Tier) : Bool :=
  let thr : Nat := if t = .a then 75000 else 50000
  decide (weightedSum w s ≥ 20 * thr)

/-- Source: DRR 24/2024/A [corpo] art. 15 n.º 4 (vigor 2026-08-20). Score with the art. 14 n.os 4–5 majorations (fixed by despacho), on a 0..200 % scale; does not affect n.os 5–6. -/
def scoreWithMajoration (w : Weights) (s : Scores) (majoration : Nat) : Nat :=
  min (finalScore w s + majoration) 200000

/-- Uniform 15 points on every subcriterion (75 %) passes tier a); 14,999 points does not, while
it passes every other tier. -/
theorem tierA_threshold_cliff :
    eligibleScore weightsAC ⟨15000, 15000, 15000, 15000, 15000, 15000⟩ .a = true ∧
    eligibleScore weightsAC ⟨14999, 14999, 14999, 14999, 14999, 14999⟩ .a = false ∧
    eligibleScore weightsAC ⟨14999, 14999, 14999, 14999, 14999, 14999⟩ .b = true := by
  decide

/-! ## Art. 17 — payment -/

/-- (paid at contract signature and receipt, paid after conclusion and report approval), in units of 10⁻⁵ cent. -/
structure Plan where
  upfront : Int
  final : Int
  deriving DecidableEq, Repr

/-- Source: DRR 24/2024/A [corpo] art. 17 n.os 1–2 (vigor 2026-08-20). ≥ 5000 €: 60 % after signature, 40 % after conclusion and report approval; below 5000 €: one instalment after signature. -/
def paymentPlan (amount : Cents) : Plan :=
  if amount ≥ 500000 then ⟨scaled amount 60000, scaled amount 40000⟩
  else ⟨scaled amount 100000, 0⟩

theorem paymentPlan_total (x : Cents) :
    (paymentPlan x).upfront + (paymentPlan x).final = scaled x 100000 := by
  unfold paymentPlan scaled; split <;> simp <;> omega

/-- The up-front payment drops from 4999,99 € to 3000 € when the support reaches 5000 €. -/
theorem payment_cliff_at_5000 :
    (paymentPlan 499999).upfront = scaled 499999 100000 ∧
    (paymentPlan 500000).upfront = scaled 300000 100000 := by decide

/-- Second-phase tiers (art. 10 n.º 7): tier e) is split 60/40, tiers f)–h) are paid at once. -/
theorem second_phase_tiers_payment :
    (paymentPlan (tierAmount .e)).final ≠ 0 ∧
    ∀ t ∈ [Tier.f, .g, .h], (paymentPlan (tierAmount t)).final = 0 := by decide

/-- Source: DRR 24/2024/A [corpo] art. 17 n.º 3 (vigor 2026-08-20). Biennial sustained supports: each annuity paid "nos termos do n.º 1" on the annual value. `literal = true`: always 60/40; `false`: the annual value picks n.º 1 or n.º 2. -/
def biennialAnnuityPlan (literal : Bool) (annual : Cents) : Plan :=
  if literal then ⟨scaled annual 60000, scaled annual 40000⟩ else paymentPlan annual

theorem biennial_readings_differ (annual : Cents) (hpos : 0 < annual) :
    biennialAnnuityPlan true annual ≠ biennialAnnuityPlan false annual ↔ annual < 500000 := by
  unfold Cents at *
  unfold biennialAnnuityPlan paymentPlan scaled
  by_cases h : annual ≥ 500000
  · simp [h]
  · simp only [h, if_false, if_true, ne_eq, Plan.mk.injEq, Bool.false_eq_true]
    constructor
    · intro _; omega
    · intro _ hc; omega

/-- Source: DRR 24/2024/A [corpo] art. 17 n.º 1 b) (vigor 2026-08-20). The 40 % tranche: 30 days after the later of project conclusion and approval of the final report. -/
def secondTrancheDate (conclusion reportApproval : Date) : Date :=
  (if conclusion ≤ reportApproval then reportApproval else conclusion).addDays 30

/-- Source: DRR 24/2024/A [corpo] art. 17 n.º 4 (vigor 2026-08-20). The final report with expense receipts is due within 30 days of project conclusion. -/
def finalReportDue (conclusion : Date) : Date := conclusion.addDays 30

/-! ## Arts. 18, 20, 22 — grants -/

/-- Source: DRR 24/2024/A [corpo] art. 18 (vigor 1900-01-01). The despacho fixing the thematic areas of the grants is issued by 31 January of each year. -/
def grantAreasDespachoOnTime (year : Nat) (issued : Date) : Bool :=
  decide (issued ≤ ⟨year, 1, 31⟩)

/-- Source: DRR 24/2024/A [corpo] art. 20 n.º 2 a) (vigor 1900-01-01). Monthly grant: 65 % of the regional minimum wage if the course is outside the student's island of residence, 40 % if inside (units of 10⁻⁵ cent). -/
def monthlyGrant (rmmgRAA : Cents) (outsideIsland : Bool) : Int :=
  scaled rmmgRAA (if outsideIsland then 65000 else 40000)

theorem outside_island_more (r : Cents) (h : 0 < r) : monthlyGrant r false < monthlyGrant r true := by
  unfold Cents at *; simp only [monthlyGrant, scaled, if_true, if_false, Bool.false_eq_true]; omega

/-- Source: DRR 24/2024/A [corpo] art. 20 n.os 1, 3, 4 (vigor 1900-01-01). Paid in the first month of each semester for its months of attendance; Christmas, Carnival and Easter breaks count as attendance. -/
def semesterPayment (rmmgRAA : Cents) (outsideIsland : Bool) (monthsAttended breakMonths : Nat) : Int :=
  monthlyGrant rmmgRAA outsideIsland * ((monthsAttended + breakMonths : Nat) : Int)

inductive TravelReading | condition | cap

/-- Source: DRR 24/2024/A [corpo] art. 20 n.º 2 b) (vigor 1900-01-01). Up to two round trips per academic year at the cheapest fare, with receipts, tickets and boarding passes, "desde que não exceda" the subsídio social de mobilidade value. -/
def travelReimbursement (r : TravelReading) (tripsClaimed : Nat) (fare mobilityValue : Cents)
    (documented : Bool) : Cents :=
  let trips : Int := (min tripsClaimed 2 : Nat)
  if !documented then 0 else
  match r with
  | .condition => if fare ≤ mobilityValue then trips * fare else 0
  | .cap => trips * min fare mobilityValue

theorem travel_readings_differ (fare v : Cents) (hv : 0 < v) :
    travelReimbursement .condition 1 fare v true ≠ travelReimbursement .cap 1 fare v true ↔
      v < fare := by
  simp only [travelReimbursement]
  by_cases h : fare ≤ v
  · simp [h, Int.min_def]
  · unfold Cents at *; simp [h, Int.min_def]; omega

/-- Source: DRR 24/2024/A [corpo] art. 22 n.os 1–3 (vigor 1900-01-01). Restitution of everything received (passages included): on renunciation; on failure, unless justified (illness or other reason), repeated and completed, with at most two failed years. `rjaacFailureRestitution`: the RJAAC rule for unjustified failure (not in this batch). -/
def restitutionOwed (renounced failed justified repeatedAndPassed : Bool) (failedYears : Nat)
    (rjaacFailureRestitution : Bool) : Bool :=
  renounced ||
    (failed &&
      (if justified then !repeatedAndPassed || decide (failedYears > 2)
       else rjaacFailureRestitution))

theorem third_failed_year_restitution :
    restitutionOwed false true true true 2 true = false ∧
    restitutionOwed false true true true 3 false = true := by decide

/-- Source: DRR 24/2024/A [corpo] art. 22 n.º 6 (vigor 1900-01-01). For three years after the course, the grantee must apply to regional public competitions in the area and may not refuse hiring; otherwise restitution with default interest. -/
def postCourseBreach (yearsSinceCompletion : Nat) (competitionOpenInArea applied selected refused : Bool) : Bool :=
  decide (yearsSinceCompletion < 3) &&
    ((competitionOpenInArea && !applied) || (selected && refused))

end Law.Acts.DRR_24_2024_A.P007
