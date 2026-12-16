import Law.Common
import Law.Prazos.Counting

/-!
# DL 8/2017 — Sapadores florestais (forest firefighter teams), batch 007

## Articles formalized ([corpo])
4 (training: grade-one start, grade-two burn credential, chief training, 5-year qualification window,
5-year recycling, machine training), 5 (team of five, 120 working-day replacement, six-month alternative
for art. 9 d)–f) entities, suspension below three), 8 (intervention area 2 500–10 000 ha, contiguous,
no overlap; groups = sum; brigades may overlap), 15 (plan by 30 November, 30-day approval, reports by
15 July / 15 October / 31 January, 60-day opinion), 16 (public service: ≥ 2/3 of preventive silviculture
in the first semester, ≥ 50 % of the plan, area percentage, training counted as public service with the
15 % cap after five years), 19 (State support ceilings € 61 600 + € 11 200 / € 6 600 majorations, RMMG
revision), 21 (sanctions: loss of whole support, 0,5 % per missing report, proportional loss, staffing,
training and SISF sanctions), 22 (grounds for extinction and repayment on extinction).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percentage losses are kept exact in units of
  10⁻⁵ cent (`Law.scaled`); the act never says how to round.
* Days are `Date.toDays` numbers; "dias úteis" use `Law.Prazos.addC` over a calendar `Cal` (holidays are a
  parameter); months/years use `Law.Prazos.addMonths` (CC 279 c)); "dias seguidos" are plain additions.
* Art. 9 (read from the DB) lists the possible holders a)–f); e) "Autarquias locais e entidades
  intermunicipais" is split into the two kinds because art. 19 n.º 6 singles out the intermunicipal one.
* Art. 16 n.ºs 6–8: n.º 7 counts mandatory qualification training at 100 % with no cap, n.º 8 caps
  qualification training at 15 % of the public-service days once the team is five years old. Reading A
  (`trainingCountedA`): n.º 8 is a special rule that caps n.º 7 training in teams ≥ 5 years old; reading B
  (`trainingCountedB`): n.º 7 always applies and n.º 8 only governs other (non-mandatory) qualification
  training. `training_cliff_A` shows the cliff at year five under A, `training_readings_differ` the gap.
  "Após cinco anos" read as "team age ≥ 5 full years".
* Art. 19 n.º 8 (annual RMMG revision): the base RMMG is not stated; it is a parameter and the revised
  ceiling is `ceiling × rmmgNow / rmmgBase` (floor; rounding not stated).
* Art. 21 n.º 1 b) and c) are cumulative (sum of losses, capped at the whole support); a) absorbs them.
  "Na devida proporção" (n.ºs 3 and 5) read as missing (or non-compliant) members out of five per day.
* Art. 21 n.º 3 vs art. 5 n.º 3: an art. 9 d)–f) holder that opened recruitment has six months, but
  art. 21 n.º 3 starts the loss "a partir de 120 dias úteis". `replacement_window_gap` proves that, with
  weekends only, 120 working days always end before six months (≤ 168 vs ≥ 181 days), so the literal
  reading (`staffingLossLiteral`) sanctions a holder still within the art. 5 n.º 3 window, while the
  harmonised reading (`staffingLossHarmonised`) does not. Art. 21 n.º 3 sanctions only an "incumprimento
  ... nos termos definidos nos n.os 2 e 3 do artigo 5.º", which supports the harmonised reading: NOTE, not
  a finding.
* Judgment calls ("tecnicamente adequado", "interesse público", ICNF evaluations, "devidamente
  fundamentado") are Bool inputs.

## Notes (not findings)
* Art. 4 n.º 2 "Sem prejuízo do disposto no n.º 4 do artigo seguinte": art. 5 n.º 4 is "(Revogado.)" in the
  DB, so the saving clause is dangling; the rule (start after grade-one certification) is unaffected.
* Art. 15 n.º 3 "até de 30 de novembro" is a typo for "até 30 de novembro".
* Art. 22 n.º 1 d) is a truncated sentence ("não regularizando ... contratando os sapadores em falta");
  read as "do not regularise the art. 5 n.º 2 / n.º 3 situation by hiring the missing sapadores".
* Art. 21 n.º 3 speaks of "cessação do contrato de trabalho", art. 5 n.º 2 of "cessação da prestação de
  trabalho": same trigger assumed.
* Art. 19 n.ºs 6 and 7 apply to disjoint holder kinds (art. 9 e) intermunicipal vs a)–c)), so they never
  stack (`majorations_disjoint`, `max_support_le`).
* Art. 21 n.º 1: missing the plan loses 100 % of the support, missing all three reports only 1,5 %
  (`all_reports_missing`) — a policy choice.

## Left out
Art. 4 n.ºs 1, 5, 7 (qualification catalogue, ICNF competence, training plans), art. 8 n.ºs 1, 3, 6 and
art. 15 n.ºs 1, 2, 5 (procedure), art. 16 n.ºs 1, 9–12 (ICNF definition, preference, publication), art. 19
n.ºs 1–3, 9 (funding sources, form of award) and art. 22 n.º 2 (competence) are procedural and only
reflected as inputs where needed.
-/

namespace Law.Acts.DL_8_2017.P007

open Law Law.Prazos

/-! ## Holders (art. 9, read from the DB) -/

/-- Holder kinds of DL 8/2017 [corpo] art. 9 a)–f); e) split into local authority / intermunicipal. -/
inductive Holder
  | zif | producerOrg | baldios | coopPublic | autarquia | intermunicipal | state
  deriving DecidableEq, Repr

/-- Source: DL 8/2017 [corpo] art. 9 (vigor 1900-01-01). Holders in alíneas a)–c). -/
def Holder.inAC : Holder → Bool
  | .zif | .producerOrg | .baldios => true
  | _ => false

/-- Source: DL 8/2017 [corpo] art. 9 (vigor 1900-01-01). Holders in alíneas d)–f). -/
def Holder.inDF (h : Holder) : Bool := !h.inAC

/-! ## Art. 4 — Training -/

/-- Training state of one sapador. -/
structure Training where
  grade1 : Bool          -- certificação parcial de grau um do RFSF
  grade2 : Bool          -- certificação parcial de grau dois
  qualified : Bool       -- all UC/UFCD of the qualification completed with aproveitamento (n.ºs 1, 4)
  chiefTraining : Bool   -- complementary training in team management and leadership (n.º 6)
  machineTraining : Bool -- training adequate to the machine type, per IMT (n.º 10)

/-- Source: DL 8/2017 [corpo] art. 4 n.º 2 (vigor 2023-07-20). A sapador starts activity only after the
grade-one partial certification. -/
def mayStart (t : Training) : Bool := t.grade1

/-- Source: DL 8/2017 [corpo] art. 4 n.º 3 (vigor 2023-07-20). Grade-two certification allows the
credential as operacional de queima. -/
def burnCredentialEligible (t : Training) : Bool := t.grade2

/-- Source: DL 8/2017 [corpo] art. 4 n.º 6 (vigor 2023-07-20). A team chief needs, on top of the sapador
training ("ainda"), the complementary leadership training. -/
def mayBeChief (t : Training) : Bool := mayStart t && t.chiefTraining

/-- Source: DL 8/2017 [corpo] art. 4 n.º 10 (vigor 2023-07-20). A machine operator needs machine training. -/
def mayOperateMachine (t : Training) : Bool := mayStart t && t.machineTraining

/-- Source: DL 8/2017 [corpo] art. 4 n.º 8 (vigor 2023-07-20). Up to five years after hiring by the holder
to complete the qualification: last day of the window. -/
def qualificationDeadline (hire : Date) : Date := addMonths hire 60

/-- Source: DL 8/2017 [corpo] art. 4 n.º 8 (vigor 2023-07-20). In breach on day `today` iff the window has
ended and the sapador is not qualified. -/
def qualificationBreach (hire : Date) (today : Nat) (t : Training) : Bool :=
  decide ((qualificationDeadline hire).toDays < today) && !t.qualified

/-- Source: DL 8/2017 [corpo] art. 4 n.º 9 (vigor 2023-07-20). Qualified sapadores recycle every five
years: next recycling due five years after the qualification or the last recycling. -/
def nextRecycling (lastQualOrRecycle : Date) : Date := addMonths lastQualOrRecycle 60

/-! ## Art. 5 — Team -/

/-- Source: DL 8/2017 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A team has five sapadores, one of them chief. -/
def teamSize : Nat := 5

/-- Source: DL 8/2017 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Composition: five members, one chief among them. -/
def validComposition (members : Nat) (chiefIsMember : Bool) : Bool :=
  members == teamSize && chiefIsMember

/-- Source: DL 8/2017 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Hiring of a replacement within at most 120
working days from the cessation (day number): last day. -/
def replacementDeadline (C : Cal) (cessation : Nat) : Nat := addC C.biz cessation 120

/-- Source: DL 8/2017 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Holders of art. 9 d)–f) that cannot meet n.º 2
must prove the recruitment procedure was opened and conclude it within six months of the cessation. -/
def recruitmentDeadline (cessation : Date) : Date := addMonths cessation 6

/-- Source: DL 8/2017 [corpo] art. 5 n.ºs 2–3 (vigor 1900-01-01). Compliance with the replacement duty on day
`today`: hired by the n.º 2 deadline, or (d)–f) holder, procedure opened, and within / concluded by six months). -/
def replacementCompliant (C : Cal) (h : Holder) (cessation : Date) (procedureOpened : Bool)
    (hiredOn : Option Nat) (today : Nat) : Bool :=
  let d2 := replacementDeadline C cessation.toDays
  let d3 := (recruitmentDeadline cessation).toDays
  let byDay (lim : Nat) : Bool :=
    match hiredOn with
    | some x => decide (x ≤ lim)
    | none => decide (today ≤ lim)
  byDay d2 || (h.inDF && procedureOpened && byDay d3)

/-- Source: DL 8/2017 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Activity suspended by ICNF whenever fewer than
three sapadores are operating. -/
def suspended (operating : Nat) : Bool := decide (operating < 3)

/-! ## Art. 8 — Intervention area (hectares) -/

/-- Source: DL 8/2017 [corpo] art. 8 n.º 2 (vigor 2023-07-20). Team area: contiguous forest ≥ 2 500 ha, not
above 10 000 ha in total, no overlap with other teams' areas. -/
def teamAreaOk (hectares : Nat) (contiguous overlapsOtherTeam : Bool) : Bool :=
  contiguous && decide (2500 ≤ hectares) && decide (hectares ≤ 10000) && !overlapsOtherTeam

/-- Source: DL 8/2017 [corpo] art. 8 n.º 4 (vigor 2023-07-20). A group's area is the total of its teams' areas. -/
def groupArea (teamAreas : List Nat) : Nat := teamAreas.foldl (· + ·) 0

/-- Source: DL 8/2017 [corpo] art. 8 n.º 5 (vigor 2023-07-20). Brigades cover their CIM / metropolitan area and
may overlap team areas (so the overlap test of n.º 2 does not apply). -/
def brigadeAreaOk (coversCimArea : Bool) : Bool := coversCimArea

/-! ## Art. 15 — Plan and reports -/

/-- Source: DL 8/2017 [corpo] art. 15 n.º 3 (vigor 2020-07-23). The plan for year `y` is due by 30 November
of year `y − 1`. -/
def planDue (y : Nat) : Date := ⟨y - 1, 11, 30⟩

/-- Source: DL 8/2017 [corpo] art. 15 n.º 3 (vigor 2020-07-23). ICNF approves within thirty consecutive days
of the plan's insertion (day number). -/
def planApprovalDue (inserted : Nat) : Nat := inserted + 30

/-- Reports of art. 15 n.º 4. -/
inductive Report | firstSemester | thirdQuarter | annual
  deriving DecidableEq, Repr

/-- Source: DL 8/2017 [corpo] art. 15 n.º 4 a)–c) (vigor 2020-07-23). Due dates of the reports for year `y`:
15 July, 15 October of `y`, 31 January of `y + 1`. -/
def reportDue (y : Nat) : Report → Date
  | .firstSemester => ⟨y, 7, 15⟩
  | .thirdQuarter => ⟨y, 10, 15⟩
  | .annual => ⟨y + 1, 1, 31⟩

/-- Source: DL 8/2017 [corpo] art. 15 n.º 6 (vigor 2020-07-23). ICNF opinion on a report within 60
consecutive days of its presentation. -/
def opinionDue (presented : Nat) : Nat := presented + 60

/-! ## Art. 16 — Public service -/

/-- Source: DL 8/2017 [corpo] art. 16 n.º 2 (vigor 1900-01-01). At least two thirds of the preventive
silviculture activity is done in the first semester. -/
def firstSemesterOk (firstSemester total : Nat) : Bool := decide (2 * total ≤ 3 * firstSemester)

/-- Source: DL 8/2017 [corpo] art. 16 n.º 5 (vigor 1900-01-01). The plan contains at least 50 % preventive
silviculture. -/
def planShareOk (preventive total : Nat) : Bool := decide (total ≤ 2 * preventive)

/-- Source: DL 8/2017 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Silviculture public service counted as the
percentage (milli-percent, floor) of intervened area over the area planned. -/
def silvicultureExecution (done planned : Nat) : Rate :=
  if planned = 0 then 0 else (done * 100000 / planned : Nat)

/-- Source: DL 8/2017 [corpo] art. 16 n.ºs 6–8 (vigor 1900-01-01). Reading A: training days counted as
public service (in hundredths of a day): grade-one training 100 % (n.º 6); other mandatory qualification
training 100 % (n.º 7), but once the team is ≥ 5 years old capped at 15 % of the year's effective
public-service days (n.º 8). -/
def trainingCountedA (teamAge grade1Days otherDays serviceDays : Nat) : Nat :=
  100 * grade1Days +
    (if 5 ≤ teamAge then min (100 * otherDays) (15 * serviceDays) else 100 * otherDays)

/-- Source: DL 8/2017 [corpo] art. 16 n.ºs 6–8 (vigor 1900-01-01). Reading B: n.ºs 6–7 always count mandatory
training at 100 % uncapped; n.º 8 adds non-mandatory qualification training (`extraDays`) only for teams
≥ 5 years old, capped at 15 % of the public-service days. -/
def trainingCountedB (teamAge grade1Days otherDays extraDays serviceDays : Nat) : Nat :=
  100 * grade1Days + 100 * otherDays +
    (if 5 ≤ teamAge then min (100 * extraDays) (15 * serviceDays) else 0)

/-! ## Art. 19 — Support ceilings (cents) -/

/-- Source: DL 8/2017 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Maximum annual operating support: € 61 600. -/
def baseCeiling : Cents := 6160000

/-- Source: DL 8/2017 [corpo] art. 19 n.º 6 (vigor 1900-01-01). Majoration up to € 11 200 per team when the
holder is an intermunicipal entity with brigade(s) providing exclusively public service. -/
def majorationIntermunicipal (h : Holder) (brigadeExclusivePublic : Bool) : Cents :=
  if h = .intermunicipal ∧ brigadeExclusivePublic = true then 1120000 else 0

/-- Source: DL 8/2017 [corpo] art. 19 n.º 7 (vigor 1900-01-01). Majoration up to € 6 600 per team for art. 9
a)–c) holders when ICNF requests additional public service. -/
def majorationAC (h : Holder) (additionalRequested : Bool) : Cents :=
  if h.inAC = true ∧ additionalRequested = true then 660000 else 0

/-- Source: DL 8/2017 [corpo] art. 19 n.ºs 5–7 (vigor 1900-01-01). Maximum annual operating support per team
(base values, before the n.º 8 revision). -/
def maxSupport (h : Holder) (brigadeExclusivePublic additionalRequested : Bool) : Cents :=
  baseCeiling + majorationIntermunicipal h brigadeExclusivePublic + majorationAC h additionalRequested

/-- Source: DL 8/2017 [corpo] art. 19 n.º 8 (vigor 1900-01-01). Annual revision with the RMMG variation
(base and current RMMG are parameters; floor). -/
def revised (ceiling : Cents) (rmmgBase rmmgNow : Nat) : Cents :=
  if rmmgBase = 0 then ceiling else ceiling * rmmgNow / rmmgBase

/-- Source: DL 8/2017 [corpo] art. 19 n.ºs 2, 4 (vigor 1900-01-01). Operating support is conditional on public
service and on no overlap of funding sources. -/
def supportAdmissible (overlappingFunding providesPublicService : Bool) : Bool :=
  !overlappingFunding && providesPublicService

/-! ## Art. 21 — Sanctions -/

/-- Source: DL 8/2017 [corpo] art. 21 n.º 1 b) (vigor 1900-01-01) with art. 15 n.º 4. Reports not presented by
their art. 15 date (submission day numbers; `none` = not presented). -/
def missingReports (y : Nat) (sub : Report → Option Nat) : Nat :=
  [Report.firstSemester, .thirdQuarter, .annual].countP fun r =>
    match sub r with
    | some d => decide ((reportDue y r).toDays < d)
    | none => true

/-- Source: DL 8/2017 [corpo] art. 21 n.º 1 a)–c) (vigor 1900-01-01). Loss of annual support `s`, in units of
10⁻⁵ cent: whole support if the plan was not presented on time (a); else 0,5 % per missing report (b) plus
the non-executed share of planned public service (c, `executed` in milli-percent); capped at the support. -/
def lossScaled (s : Cents) (planOnTime : Bool) (missing : Nat) (executed : Rate) : Int :=
  if planOnTime then
    min (scaled s 100000) (scaled s (500 * missing) + scaled s (100000 - min executed 100000))
  else scaled s 100000

/-- Source: DL 8/2017 [corpo] art. 21 n.º 2 (vigor 1900-01-01). The holder may ask to complete the missing
silviculture works if executed in time and the report is presented by 31 January (of year `y + 1`). -/
def remedyAvailable (y : Nat) (worksInTime : Bool) (reportPresented : Nat) : Bool :=
  worksInTime && decide (reportPresented ≤ (Date.toDays ⟨y + 1, 1, 31⟩))

/-- Source: DL 8/2017 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Literal reading: proportional loss on day `d`
from 120 working days after the cessation while no new contract is presented. -/
def staffingLossLiteral (C : Cal) (cessation : Date) (contractOn : Option Nat) (d : Nat) : Bool :=
  decide (replacementDeadline C cessation.toDays < d) &&
    (match contractOn with | some x => decide (d < x) | none => true)

/-- Source: DL 8/2017 [corpo] art. 21 n.º 3 (vigor 1900-01-01) with art. 5 n.º 3. Harmonised reading: no loss
while an art. 9 d)–f) holder with an opened procedure is within the six-month window. -/
def staffingLossHarmonised (C : Cal) (h : Holder) (procedureOpened : Bool) (cessation : Date)
    (contractOn : Option Nat) (d : Nat) : Bool :=
  staffingLossLiteral C cessation contractOn d &&
    !(h.inDF && procedureOpened && decide (d ≤ (recruitmentDeadline cessation).toDays))

/-- Source: DL 8/2017 [corpo] art. 21 n.ºs 3, 5 (vigor 1900-01-01). "Na devida proporção": daily support lost,
scaled by five, for `k` missing / non-compliant members out of five. -/
def proportionalDailyLoss (daily : Cents) (k : Nat) : Cents := daily * (min k teamSize : Nat)

/-- Source: DL 8/2017 [corpo] art. 21 n.º 4 (vigor 1900-01-01) with art. 5 n.º 5. Support lost on each day with
fewer than three operating sapadores. -/
def suspensionLoss (operating : Nat) : Bool := suspended operating

/-- Source: DL 8/2017 [corpo] art. 21 n.º 6 (vigor 1900-01-01) with art. 18 i). Supports suspended until the
SISF is up to date. -/
def sisfSuspension (sisfUpToDate : Bool) : Bool := !sisfUpToDate

/-! ## Art. 22 — Extinction -/

/-- Inputs for the extinction grounds. -/
structure ExtinctionFacts where
  holderInitiative : Bool
  noticeDays : Nat               -- antecedence of the holder's communication
  yearsMissingDocs : Nat         -- years (consecutive or not) without plans/reports
  docsCuredInTime : Bool
  yearsNoPublicWorks : Nat
  worksCuredInTime : Bool
  staffingNotRegularised : Bool  -- art. 5 n.ºs 2–3 situation not regularised
  negativeEvaluation : Bool
  negativeControl : Bool
  activityOutsideArt3 : Bool
  suspendedSince : Option Date
  acceptanceSigned : Date
  operational : Bool
  today : Date

/-- Source: DL 8/2017 [corpo] art. 22 n.º 1 a)–i) (vigor 1900-01-01). ICNF may extinguish the team. -/
def extinctionPermitted (f : ExtinctionFacts) : Bool :=
  (f.holderInitiative && decide (30 ≤ f.noticeDays)) ||
  (decide (2 ≤ f.yearsMissingDocs) && !f.docsCuredInTime) ||
  (decide (1 ≤ f.yearsNoPublicWorks) && !f.worksCuredInTime) ||
  f.staffingNotRegularised || f.negativeEvaluation || f.negativeControl || f.activityOutsideArt3 ||
  (match f.suspendedSince with
    | some s => decide ((addMonths s 12).toDays < f.today.toDays)
    | none => false) ||
  (!f.operational && decide ((addMonths f.acceptanceSigned 12).toDays ≤ f.today.toDays))

/-- Source: DL 8/2017 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Repayment on extinction, in 10⁻⁵ cent: State
contribution to equipment minus depreciation (milli-percent), plus operating support received for the period
in default (goods lent in comodato are returned in kind). -/
def repaymentScaled (equipmentContribution : Cents) (depreciation : Rate) (supportInDefault : Cents) : Int :=
  scaled equipmentContribution (100000 - min depreciation 100000) + scaled supportInDefault 100000

/-! ## Theorems -/

/-- Art. 19 n.ºs 6–7: the two majorations never apply to the same team. -/
theorem majorations_disjoint (h : Holder) (b a : Bool) :
    majorationIntermunicipal h b = 0 ∨ majorationAC h a = 0 := by
  cases h <;> cases b <;> cases a <;> simp [majorationIntermunicipal, majorationAC, Holder.inAC]

/-- Art. 19 n.ºs 5–7: maximum base support is € 72 800, reached only by an intermunicipal holder; art. 9
d), f) and local authorities never exceed € 61 600. -/
theorem max_support_le (h : Holder) (b a : Bool) :
    maxSupport h b a ≤ 7280000 ∧
    (maxSupport h b a = 7280000 → h = .intermunicipal) ∧
    (h = .coopPublic ∨ h = .autarquia ∨ h = .state → maxSupport h b a = baseCeiling) := by
  cases h <;> cases b <;> cases a <;>
    simp [maxSupport, majorationIntermunicipal, majorationAC, Holder.inAC, baseCeiling]

/-- Art. 19 n.º 8: the revision keeps the ceilings' order (monotone in the ceiling). -/
theorem revised_mono (c c' : Cents) (b n : Nat) (h : c ≤ c') : revised c b n ≤ revised c' b n := by
  unfold revised
  split
  · exact h
  · next hb => exact Int.ediv_le_ediv (Int.natCast_pos.mpr (Nat.pos_of_ne_zero hb)) (Int.mul_le_mul_of_nonneg_right h (Int.natCast_nonneg _))

/-- Art. 21 n.º 1: all three reports missing with full execution costs exactly 1,5 % of the support, while
a missing plan costs 100 %. -/
theorem all_reports_missing (s : Cents) (hs : 0 ≤ s) :
    lossScaled s true 3 100000 = scaled s 1500 ∧ lossScaled s false 0 100000 = scaled s 100000 := by
  unfold lossScaled scaled
  simp only [Cents] at hs
  simp
  exact Int.min_eq_right (by omega)

/-- Art. 21 n.º 1: the loss never exceeds the support. -/
theorem loss_le_support (s : Cents) (p : Bool) (m : Nat) (e : Rate) :
    lossScaled s p m e ≤ scaled s 100000 := by
  unfold lossScaled; cases p <;> simp [Int.min_le_left]

/-- Art. 5 n.ºs 2–3 / art. 21 n.º 3: with weekends only (no holidays), 120 working days always end before six
months: at most 168 days vs at least 181. -/
theorem replacement_window_gap (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    addC bizW t.toDays 120 + 13 ≤ (recruitmentDeadline t).toDays := by
  have h1 := (bizW_bounds t.toDays 120 (by decide)).2
  have h2 := (six_months_span t hv hy).1
  unfold recruitmentDeadline
  omega

/-- Art. 21 n.º 3 readings differ: a d)–f) holder with an opened procedure and no contract yet is sanctioned
under the literal reading on the day after the 120-working-day deadline (weekends-only calendar) but not under
the harmonised one. -/
theorem staffing_readings_differ (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) (h : Holder)
    (hdf : h.inDF = true) (C : Cal) (hC : C.biz = bizW) :
    let d := replacementDeadline C t.toDays + 1
    staffingLossLiteral C t none d = true ∧ staffingLossHarmonised C h true t none d = false := by
  have hg := replacement_window_gap t hv hy
  simp only [staffingLossLiteral, staffingLossHarmonised, replacementDeadline, hC, hdf] at *
  constructor
  · simp
  · simp; omega

/-- Art. 16 n.º 8 under reading A: a cliff at year five — the same training counts less in a five-year-old
team whenever it exceeds 15 % of the public-service days. -/
theorem training_cliff_A (g o s : Nat) (h : 15 * s < 100 * o) :
    trainingCountedA 5 g o s < trainingCountedA 4 g o s := by
  unfold trainingCountedA; simp; omega

/-- Art. 16 n.ºs 7–8: the readings differ for mandatory training in a team ≥ 5 years old above the 15 % cap. -/
theorem training_readings_differ :
    trainingCountedA 5 0 20 100 = 1500 ∧ trainingCountedB 5 0 20 0 100 = 2000 := by decide

/-- Art. 16 n.ºs 2 and 5 are compatible: a plan entirely of preventive silviculture done 2/3 in the first
semester meets both. -/
theorem plan_rules_compatible (n : Nat) : firstSemesterOk (2 * n) (3 * n) = true ∧ planShareOk n n = true := by
  simp [firstSemesterOk, planShareOk]; omega

/-- Art. 8 n.º 2: the admissible team area is exactly the band [2 500, 10 000] ha (for a contiguous,
non-overlapping area). -/
theorem area_band (h : Nat) : teamAreaOk h true false = true ↔ 2500 ≤ h ∧ h ≤ 10000 := by
  simp [teamAreaOk]

/-- Art. 21 n.º 2 matches art. 15 n.º 4 c): the remedy deadline is the annual report's due date. -/
theorem remedy_matches_annual (y : Nat) (r : Nat) :
    remedyAvailable y true r = decide (r ≤ (reportDue y .annual).toDays) := by
  simp [remedyAvailable, reportDue]

/-- Art. 22 n.º 1 a): a holder's own extinction needs at least 30 days' notice (other grounds absent). -/
theorem initiative_needs_notice (f : ExtinctionFacts) (hn : f.noticeDays < 30)
    (h2 : f.yearsMissingDocs < 2) (h3 : f.yearsNoPublicWorks = 0) (hd : f.staffingNotRegularised = false)
    (he : f.negativeEvaluation = false) (hc : f.negativeControl = false) (hg : f.activityOutsideArt3 = false)
    (hs : f.suspendedSince = none) (ho : f.operational = true) : extinctionPermitted f = false := by
  simp [extinctionPermitted, hd, he, hc, hg, hs, ho]
  omega

end Law.Acts.DL_8_2017.P007
