import Law.Common
import Law.Prazos.Counting

/-!
# DL 146/2006 (environmental noise: strategic noise maps and action plans), batch 007

## Articles formalized
art. 3 (definitions with thresholds: aglomeração > 100 000 inhabitants and ≥ 2500 inh./km²; major airport > 50 000
movements excluding light-aircraft training; major railway > 30 000 trains/year; major road > 3 million
vehicles/year; valor limite; zonas tranquilas ≤ 55 dB(A) Lden and ≤ 45 dB(A) Ln), 8-A (approval procedure of
strategic noise maps: 15 / 20 / 15 days, one single request for improvement), 8-B (same for action plans: 25 / 25 / 25
days), 9 (map rounds: 2006, 2011 and the five-yearly cycle from the 2026 maps, with deadlines and APA approval), 10
(action-plan rounds: 2006, 2011 and the five-yearly cycle from 2024), 11 (reassessment at least every five years from
the listed dates; significant change makes alteration necessary; submission through arts. 8-A / 8-B), 12 (appraisal
fees: 7500 € / 5000 € flat; 750 € / 500 € per 10 km or fraction capped at 10 000 € / 7000 € for road and rail;
yearly CPI update), 14 (public consultation of action plans: at least 30 days, announced, before approval), 15 (data
to the European Commission: five-yearly cycles, lists 45 days before, fixed and cyclic reporting dates, justification
of updates).

Triaged: none.

## Modelling choices and readings
* Days in arts. 8-A / 8-B are counted under the CPA regime (`Law.Prazos.cpaEnd`, business days): an administrative
  procedure before APA. The "worst case" chains each party's full period, with instantaneous (electronic, n.º 5)
  communication; the APA first period runs from payment of the fee (n.º 2 "Após o pagamento").
* Art. 8-A / 8-B n.º 4 "emite decisão": the decision after the single improvement round is approval if the elements
  are now conforming, refusal otherwise; failure to resubmit within n.º 3 is read as refusal (the text is silent).
* Art. 3 a) density "≥ 2500 hab./km²" with area in m²: `pop · 10⁶ ≥ 2500 · area` ⇔ `400 · pop ≥ area`.
  Noise levels are in tenths of dB(A).
* Art. 12 n.º 2 is lex specialis for road and rail (the per-km fee replaces the flat fee of n.º 1). Length is in
  metres; "por cada 10 km ou fração" is `⌈m / 10 000⌉`. The n.º 3 CPI update applies to every amount (unit and cap
  alike); the statute gives no rounding, we truncate to the cent at each yearly step.
* Art. 11 n.º 1 dates: for art. 10 n.os 2 and 5 (which give a submission and an approval date) the submission date.
* "cinco em cinco anos" cycles keep day and month and add 5k years.

## Findings
* `revision_approver_readings_differ`, `revision_fee_readings_differ`: art. 11 n.º 3 makes "as entidades referidas no
  n.º 1 do artigo 4.º" (municipalities included, art. 4 n.º 1 a)) submit the reassessment and alteration of maps and
  plans to APA "conforme estabelecido nos artigos 8.º-A e 8.º-B", whose n.º 2 has APA approve after payment of the
  appraisal fee. Art. 4 n.º 1 a) and n.º 2 give approval and alteration of aglomeração maps and plans to the
  municipality (assembleia municipal). Read literally, an altered aglomeração map is approved by APA (and pays the
  fee); under art. 4 by the assembleia municipal. Depends on reading the reference to arts. 8-A /
  8-B as importing the whole procedure (approval included), not just the act of submission. Read as
  importing only the act of submission, with arts. 8-A / 8-B applying to the entities of «alínea b)
  do n.º 1 do artigo 4.º» («submetem à APA»), there is no conflict: the approval of aglomeração maps
  stays with the assembleia municipal (art. 4 n.º 2: «as respectivas aprovação e alteração competem
  à assembleia municipal»).

## Notes (not findings)
* Art. 11 n.º 1 cites art. 9 n.º 8, which is revoked (`art11_cites_revoked`), and does not cite art. 9 n.º 10; the
  latter has its own five-yearly cycle, so nothing is lost.
* Art. 9 n.º 5 (2011 round) omits major airports; art. 11 n.º 1 (five years from art. 9 n.º 2) still covers them.
  The 2011 thresholds coincide with the art. 3 definitions (`round2011_equals_definition`).
* Art. 15 n.º 5 e) dates the first report of the maps of art. 9 n.os 9–10 (year 2026) at 30 Dec 2022, before those
  maps are due (`n5e_first_before_maps`); from 2027 on the cycle follows the maps (`report_after_maps`), and the plan
  summaries of f) follow the plans (`summary_after_plans`).
* Art. 15 n.os 1–2 (IA, old thresholds, cycles from 2005 / 2008) are not revoked and overlap n.º 3 (cycle from 2020);
  the two cycles never fall in the same year (`n2_n3_disjoint_years`).
* Arts. 9, 10, 12, 15 still name the IA (now APA). Art. 10 n.º 8 (who executes the measures) is organisational.
* Fit of the procedures in the windows: maps of infrastructures (31 Mar → 30 Jun 2027) and plans (18 Mar → 18 Jul
  2024) fit in the worst case if the fee is paid on the submission day (`map_2027_fits`, `plan_2024_fits`); the plan
  window is tight: a fee paid on 1 April 2024 (two weeks late) already lets the worst case pass 18 July
  (`plan_2024_late_fee_misses`). Not a finding: delay is the entity's.

## Left out
The content requirements of maps and plans (arts. 7, 8, annexes, portaria of art. 5); collaboration with neighbouring
States (9 n.º 7, 10 n.º 7) and the contents of the consultation announcement beyond Boolean inputs.
-/

namespace Law.Acts.DL_146_2006.P007

open Law Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Source: DL 146/2006 [decreto] art. 3 a) (vigor 2022-12-10). Aglomeração: municipality with more than 100 000
residents and density ≥ 2500 inhabitants/km² (area in m²), per the most recent census. -/
def isAglomeracao (population areaM2 : Nat) : Bool :=
  decide (population > 100000) && decide (areaM2 ≤ 400 * population)

/-- Source: DL 146/2006 [decreto] art. 3 d) (vigor 2022-12-10). Major airport: civil airport identified by INAC with
more than 50 000 movements (landings + take-offs) a year, not counting movements exclusively for training in light
aircraft. -/
def isGrandeAeroporto (identifiedByINAC : Bool) (landings takeoffs lightTraining : Nat) : Bool :=
  identifiedByINAC && decide (landings + takeoffs - lightTraining > 50000)

/-- Source: DL 146/2006 [decreto] art. 3 e) (vigor 2022-12-10). Major railway: section(s) identified by IMT with
more than 30 000 train passages a year. -/
def isGrandeFerrovia (identifiedByIMT : Bool) (trains : Nat) : Bool :=
  identifiedByIMT && decide (trains > 30000)

/-- Source: DL 146/2006 [decreto] art. 3 f) (vigor 2022-12-10). Major road: section(s) identified by IMT with more
than three million vehicle passages a year. -/
def isGrandeEstrada (identifiedByIMT : Bool) (vehicles : Nat) : Bool :=
  identifiedByIMT && decide (vehicles > 3000000)

/-- Source: DL 146/2006 [decreto] art. 3 s) (vigor 2022-12-10). Valor limite: exceeding it (in Lden or in Ln,
tenths of dB(A)) triggers noise-reduction measures by the competent entities. -/
def reductionMeasuresDue (lden ln limDen limN : Nat) : Bool :=
  decide (lden > limDen) || decide (ln > limN)

/-- Source: DL 146/2006 [decreto] art. 3 t) (vigor 2022-12-10). Zona tranquila de uma aglomeração: delimited by the
câmara municipal and exposed (all sources) to Lden ≤ 55 dB(A) and Ln ≤ 45 dB(A) (tenths of dB(A)). -/
def isZonaTranquilaAglomeracao (delimitedByCamara : Bool) (lden ln : Nat) : Bool :=
  delimitedByCamara && decide (lden ≤ 550) && decide (ln ≤ 450)

/-- Source: DL 146/2006 [decreto] art. 3 u) (vigor 2022-12-10). Zona tranquila em campo aberto: delimited by the
câmara municipal and not disturbed by traffic, industry, commerce, services or recreation noise. -/
def isZonaTranquilaCampoAberto (delimitedByCamara disturbed : Bool) : Bool :=
  delimitedByCamara && !disturbed

/-- A quiet zone of an aglomeração never triggers measures against limit values at or above 55 / 45 dB(A). -/
theorem tranquila_below_limits (d : Bool) (lden ln limDen limN : Nat)
    (h : isZonaTranquilaAglomeracao d lden ln = true) (h1 : 550 ≤ limDen) (h2 : 450 ≤ limN) :
    reductionMeasuresDue lden ln limDen limN = false := by
  simp [isZonaTranquilaAglomeracao] at h
  simp [reductionMeasuresDue]; omega

/-! ## Arts. 8-A and 8-B — approval procedure -/

inductive Instr | map | plan
  deriving DecidableEq, Repr

/-- Periods (days) of the approval procedure: APA first pronouncement, entity's improvement, APA decision. -/
structure ProcDays where
  apa1 : Nat
  entity : Nat
  apa2 : Nat

/-- Source: DL 146/2006 [decreto] art. 8-A n.º 2, n.º 3, n.º 4 (vigor 2022-12-10). Maps: 15, 20, 15 days.
Source: DL 146/2006 [decreto] art. 8-B n.º 2, n.º 3, n.º 4 (vigor 2022-12-10). Plans: 25, 25, 25 days. -/
def procDays : Instr → ProcDays
  | .map => ⟨15, 20, 15⟩
  | .plan => ⟨25, 25, 25⟩

inductive Outcome | approved | improvementRequested | refused
  deriving DecidableEq, Repr

/-- Source: DL 146/2006 [decreto] art. 8-A n.º 2 a)-b) (vigor 2022-12-10); art. 8-B n.º 2 a)-b) (vigor 2022-12-10).
First pronouncement: approval if conforming, otherwise one request for improvement. -/
def firstPronouncement (conform : Bool) : Outcome :=
  if conform then .approved else .improvementRequested

/-- Source: DL 146/2006 [decreto] art. 8-A n.º 3, n.º 4 (vigor 2022-12-10); art. 8-B n.º 3, n.º 4 (vigor 2022-12-10).
Whole procedure: after the single improvement round APA decides (approval iff conforming; no resubmission within the
period is read as refusal). There is no second request ("por uma única vez"). -/
def procedure (conform1 resubmittedInTime conform2 : Bool) : Outcome :=
  match firstPronouncement conform1 with
  | .approved => .approved
  | _ => if resubmittedInTime && conform2 then .approved else .refused

/-- "por uma única vez": the procedure never ends with a pending second request. -/
theorem procedure_single_request (a b c : Bool) : procedure a b c ≠ .improvementRequested := by
  cases a <;> cases b <;> cases c <;> decide

/-- Source: DL 146/2006 [decreto] art. 8-A n.º 2 (vigor 2022-12-10); art. 8-B n.º 2 (vigor 2022-12-10). APA's
deadline for the first pronouncement, from payment of the appraisal fee (CPA counting). -/
def apaFirstDeadline (C : Cal) (i : Instr) (feePaid : Nat) : Nat := cpaEnd C false feePaid (procDays i).apa1

/-- Source: DL 146/2006 [decreto] art. 8-A n.º 3 (vigor 2022-12-10); art. 8-B n.º 3 (vigor 2022-12-10). Entity's
deadline to send the requested elements, from the request. -/
def entityDeadline (C : Cal) (i : Instr) (request : Nat) : Nat := cpaEnd C false request (procDays i).entity

/-- Source: DL 146/2006 [decreto] art. 8-A n.º 4 (vigor 2022-12-10); art. 8-B n.º 4 (vigor 2022-12-10). APA's
decision deadline, from receipt of the elements. -/
def apaFinalDeadline (C : Cal) (i : Instr) (receipt : Nat) : Nat := cpaEnd C false receipt (procDays i).apa2

/-- Latest end of the procedure when every party uses its full period. -/
def worstCaseEnd (C : Cal) (i : Instr) (feePaid : Nat) : Nat :=
  apaFinalDeadline C i (entityDeadline C i (apaFirstDeadline C i feePaid))

/-- Maps of infrastructures sent on 31 March 2027 with the fee paid that day: the worst case ends by 30 June 2027,
the approval deadline of art. 9 n.º 11. -/
theorem map_2027_fits :
    worstCaseEnd pt .map (Date.toDays ⟨2027, 3, 31⟩) ≤ Date.toDays ⟨2027, 6, 30⟩ := by decide +kernel

/-- Plans of infrastructures sent on 18 March 2024, fee paid that day: worst case ends by 18 July 2024 (art. 10
n.º 11). -/
theorem plan_2024_fits :
    worstCaseEnd pt .plan (Date.toDays ⟨2024, 3, 18⟩) ≤ Date.toDays ⟨2024, 7, 18⟩ := by decide +kernel

/-- Fee paid on 31 March 2024: still fits; paid on 1 April 2024: the plan worst case passes 18 July 2024. -/
theorem plan_2024_late_fee_misses :
    worstCaseEnd pt .plan (Date.toDays ⟨2024, 3, 31⟩) ≤ Date.toDays ⟨2024, 7, 18⟩ ∧
    Date.toDays ⟨2024, 7, 18⟩ < worstCaseEnd pt .plan (Date.toDays ⟨2024, 4, 1⟩) := by decide +kernel

/-! ## Art. 9 — strategic noise maps -/

/-- Five-yearly cycle: same day and month, `5k` years later. -/
def cyc (t : Date) (k : Nat) : Date := ⟨t.y + 5 * k, t.m, t.d⟩

/-- Kind of major transport infrastructure. -/
inductive Src | road | rail | air
  deriving DecidableEq, Repr

/-- Source: DL 146/2006 [decreto] art. 9 n.º 2 (vigor 2023-04-06). 2006 round scope for infrastructures. -/
def inRound2006 : Src → Nat → Bool
  | .road, v => decide (v > 6000000)
  | .rail, t => decide (t > 60000)
  | .air, _ => true

/-- Source: DL 146/2006 [decreto] art. 9 n.º 5 (vigor 2023-04-06). 2011 round scope for infrastructures. -/
def inRound2011 : Src → Nat → Bool
  | .road, v => decide (v > 3000000)
  | .rail, t => decide (t > 30000)
  | .air, _ => false

/-- Source: DL 146/2006 [decreto] art. 9 n.º 1, n.º 4 (vigor 2023-04-06). Aglomeração rounds: > 250 000 inhabitants
(2006), > 100 000 (2011). -/
def aglomInRound (year population : Nat) : Bool :=
  if year = 2006 then decide (population > 250000) else decide (population > 100000)

/-- The 2011 road/rail thresholds coincide with the definitions of art. 3 e)-f). -/
theorem round2011_equals_definition (n : Nat) :
    inRound2011 .road n = isGrandeEstrada true n ∧ inRound2011 .rail n = isGrandeFerrovia true n := by
  simp [inRound2011, isGrandeEstrada, isGrandeFerrovia]

/-- The 2006 round is a subset of the 2011 round for road and rail. -/
theorem round2006_sub_2011 (s : Src) (n : Nat) (hs : s ≠ .air) (h : inRound2006 s n = true) :
    inRound2011 s n = true := by
  cases s <;> simp_all [inRound2006, inRound2011] <;> omega

/-- Source: DL 146/2006 [decreto] art. 9 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 6 (vigor 2023-04-06). Historic
deadlines: (submission, approval by IA if any). -/
def histMapDeadlines : List (Date × Option Date) :=
  [ (⟨2007, 3, 31⟩, none),                  -- n.º 1 aglomerações > 250 000
    (⟨2007, 3, 31⟩, some ⟨2007, 6, 30⟩),    -- n.ºs 2-3 infrastructures
    (⟨2012, 3, 31⟩, none),                  -- n.º 4 aglomerações > 100 000
    (⟨2012, 2, 28⟩, some ⟨2012, 6, 30⟩) ]   -- n.ºs 5-6 infrastructures

/-- Source: DL 146/2006 [decreto] art. 9 n.º 9 (vigor 2023-04-06). Maps of every aglomeração for calendar year
2026 + 5k: elaborated, approved (by the municipality) and sent to APA by 30 June of the following year. -/
def mapAglomDeadline (k : Nat) : Date := cyc ⟨2027, 6, 30⟩ k

/-- Source: DL 146/2006 [decreto] art. 9 n.º 10 (vigor 2023-04-06). Maps of every major infrastructure for 2026 + 5k:
sent to APA by 31 March of the following year. -/
def mapInfraSubmit (k : Nat) : Date := cyc ⟨2027, 3, 31⟩ k

/-- Source: DL 146/2006 [decreto] art. 9 n.º 11 (vigor 2023-04-06). APA approves them by 30 June of that year. -/
def mapInfraApproval (k : Nat) : Date := cyc ⟨2027, 6, 30⟩ k

/-- Reference calendar year of cycle `k`. Source: DL 146/2006 [decreto] art. 9 n.º 9, n.º 10 (vigor 2023-04-06). -/
def mapRefYear (k : Nat) : Nat := 2026 + 5 * k

theorem map_submit_before_approval (k : Nat) : mapInfraSubmit k < mapInfraApproval k := by
  show Date.key _ < Date.key _; simp [mapInfraSubmit, mapInfraApproval, cyc, Date.key]

theorem historic_submit_before_approval :
    ∀ p ∈ histMapDeadlines, ∀ a, p.2 = some a → p.1 < a := by decide

/-! ## Art. 10 — action plans -/

/-- Source: DL 146/2006 [decreto] art. 10 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 6 (vigor 2022-12-10). Historic plan
deadlines (submission, approval by IA if any); scopes as the map rounds of art. 9 (n.º 1 a)-b), n.º 4 a)-b)). -/
def histPlanDeadlines : List (Date × Option Date) :=
  [ (⟨2008, 2, 28⟩, some ⟨2008, 7, 18⟩),    -- n.º 2 infrastructures 2006
    (⟨2008, 3, 31⟩, none),                  -- n.º 3 aglomerações > 250 000
    (⟨2013, 2, 28⟩, some ⟨2013, 7, 18⟩),    -- n.º 5 infrastructures 2011
    (⟨2013, 3, 31⟩, none) ]                 -- n.º 6 aglomerações > 100 000

theorem historic_plan_submit_before_approval :
    ∀ p ∈ histPlanDeadlines, ∀ a, p.2 = some a → p.1 < a := by decide

/-- Source: DL 146/2006 [decreto] art. 10 n.º 9 (vigor 2022-12-10). Plans for every aglomeração: elaborated,
approved and sent to APA by 18 July 2024 + 5k. -/
def planAglomDeadline (k : Nat) : Date := cyc ⟨2024, 7, 18⟩ k

/-- Source: DL 146/2006 [decreto] art. 10 n.º 10 (vigor 2022-12-10). Plans for every major infrastructure sent to
APA by 18 March 2024 + 5k. -/
def planInfraSubmit (k : Nat) : Date := cyc ⟨2024, 3, 18⟩ k

/-- Source: DL 146/2006 [decreto] art. 10 n.º 11 (vigor 2022-12-10). APA approves them by 18 July 2024 + 5k. -/
def planInfraApproval (k : Nat) : Date := cyc ⟨2024, 7, 18⟩ k

theorem plan_submit_before_approval (k : Nat) : planInfraSubmit k < planInfraApproval k := by
  show Date.key _ < Date.key _; simp [planInfraSubmit, planInfraApproval, cyc, Date.key]

/-- From the second plan cycle on, each plan deadline comes after the map deadlines of the cycle before
(plans of 2029 + 5j follow maps of 2026 + 5j due in 2027 + 5j). -/
theorem plans_follow_maps (j : Nat) :
    mapAglomDeadline j < planAglomDeadline (j + 1) ∧ mapInfraApproval j < planInfraSubmit (j + 1) := by
  constructor <;> show Date.key _ < Date.key _ <;>
    simp [mapAglomDeadline, planAglomDeadline, mapInfraApproval, planInfraSubmit, cyc, Date.key] <;> omega

/-! ## Art. 11 — reassessment -/

/-- Source: DL 146/2006 [decreto] art. 11 n.º 1 (vigor 2022-12-10). The dates from which the five-year reassessment
runs: art. 9 n.os 2, 4, 5, 8, 9 and art. 10 n.os 2, 5, 6, 9, 10 (`none` for art. 9 n.º 8, revoked). -/
def art11Bases : List (Option Date) :=
  [ some ⟨2007, 3, 31⟩, some ⟨2012, 3, 31⟩, some ⟨2012, 2, 28⟩, none, some (mapAglomDeadline 0),
    some ⟨2008, 2, 28⟩, some ⟨2013, 2, 28⟩, some ⟨2013, 3, 31⟩, some (planAglomDeadline 0),
    some (planInfraSubmit 0) ]

/-- Source: DL 146/2006 [decreto] art. 11 n.º 1 (vigor 2022-12-10). Latest date of the next reassessment ("pelo menos
de cinco em cinco anos"). -/
def reassessBy (base : Date) : Date := cyc base 1

/-- Source: DL 146/2006 [decreto] art. 11 n.º 1, n.º 2 (vigor 2022-12-10). Alteration is necessary whenever there is
a significant change in sound sources or urban expansion affecting ambient noise (n.º 2), or otherwise found
necessary (n.º 1 "se necessário", judgment input). -/
def alterationNecessary (significantChange otherNeed : Bool) : Bool := significantChange || otherNeed

/-- Art. 11 n.º 1 cites one revoked number, which yields no base date. -/
theorem art11_cites_revoked : (art11Bases.filter Option.isNone).length = 1 := by decide

inductive Entity | municipality | infraManager
  deriving DecidableEq, Repr

inductive Approver | assembleiaMunicipal | apa
  deriving DecidableEq, Repr

/-- Source: DL 146/2006 [decreto] art. 4 n.º 1 a), b), c) i), n.º 2 (vigor 1900-01-01). Approval of maps, plans and
their alterations: the assembleia municipal for aglomerações, the IA (now APA) for transport infrastructures. -/
def approverArt4 : Entity → Approver
  | .municipality => .assembleiaMunicipal
  | .infraManager => .apa

/-- Source: DL 146/2006 [decreto] art. 11 n.º 3 (vigor 2022-12-10). Literal reading: every entity of art. 4 n.º 1
submits the reassessment / alteration to APA "conforme estabelecido nos artigos 8.º-A e 8.º-B", whose n.º 2 a) has
APA approve. -/
def approverArt11Literal : Entity → Approver := fun _ => .apa

/-- The literal reading of art. 11 n.º 3 (APA) and the reading of art. 4 n.º 2 (assembleia
municipal) give a different approver for an altered aglomeração map or plan. The difference exists
only if the reference to arts. 8.º-A and 8.º-B brings the whole procedure, approval included. -/
theorem revision_approver_readings_differ :
    approverArt11Literal .municipality ≠ approverArt4 .municipality := by decide

/-! ## Art. 12 — appraisal fees -/

/-- Source: DL 146/2006 [decreto] art. 12 n.º 1 a)-b) (vigor 1900-01-01). Flat fees (cents): maps 7500 €, plans
5000 €. -/
def flatFee : Instr → Nat
  | .map => 750000
  | .plan => 500000

/-- Source: DL 146/2006 [decreto] art. 12 n.º 2 a)-b) (vigor 1900-01-01). Road/rail: per 10 km or fraction (cents)
750 € / 500 €, capped at 10 000 € / 7000 €. -/
def linearUnit : Instr → Nat
  | .map => 75000
  | .plan => 50000

/-- Source: DL 146/2006 [decreto] art. 12 n.º 2 a)-b) (vigor 1900-01-01). Caps of the per-km fee (cents). -/
def linearCap : Instr → Nat
  | .map => 1000000
  | .plan => 700000

/-- "por cada 10 km ou fração", length in metres. -/
def fractions10km (m : Nat) : Nat := (m + 9999) / 10000

/-- Source: DL 146/2006 [decreto] art. 12 n.º 1, n.º 2 (vigor 1900-01-01). Fee (cents, before update) for appraising
a map or plan of an aglomeração or airport (flat) or of a road / rail section of `lengthM` metres. -/
def baseFee (i : Instr) (s : Option Src) (lengthM : Nat) : Nat :=
  match s with
  | some .road | some .rail => min (linearUnit i * fractions10km lengthM) (linearCap i)
  | _ => flatFee i

/-- Source: DL 146/2006 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Yearly automatic update by the previous year's
CPI excluding housing (milli-percent), applied from January; truncated to the cent at each step. -/
def updateFee (base : Cents) (cpis : List Rate) : Cents :=
  cpis.foldl (fun x r => x + x * r / 100000) base

/-- Road/rail map fee exceeds the flat map fee exactly for sections longer than 100 km. -/
theorem map_linear_gt_flat (m : Nat) :
    flatFee .map < baseFee .map (some .road) m ↔ 100000 < m := by
  simp only [baseFee, flatFee, linearUnit, linearCap, fractions10km]; omega

/-- Both linear fees reach their caps exactly for sections longer than 130 km (the map cap truncates 10 500 € to 10 000 € from 131 km). -/
theorem caps_bind (m : Nat) :
    (baseFee .map (some .rail) m = linearCap .map ↔ 130000 < m) ∧
    (baseFee .plan (some .rail) m = linearCap .plan ↔ 130000 < m) := by
  simp only [baseFee, linearUnit, linearCap, fractions10km]; omega

/-- Linear fees are monotone in the length. -/
theorem linear_mono (i : Instr) (s : Src) (hs : s ≠ .air) {m m' : Nat} (h : m ≤ m') :
    baseFee i (some s) m ≤ baseFee i (some s) m' := by
  have hf : fractions10km m ≤ fractions10km m' := Nat.div_le_div_right (by omega)
  cases s <;> cases i <;> simp_all [baseFee, linearUnit, linearCap] <;> omega

/-- Literal art. 11 n.º 3 reading: a municipality's altered aglomeração map pays the 7500 € appraisal fee
(art. 8-A n.º 2 "Após o pagamento da taxa de apreciação"); under art. 4 it pays nothing to APA. -/
def revisionFee (literal : Bool) (e : Entity) : Nat :=
  if literal || e = .infraManager then flatFee .map else 0

/-- The literal reading of art. 11 n.º 3 charges a municipality the appraisal fee for an altered
aglomeração map; the reading of art. 4 does not. The difference exists only if the reference to
arts. 8.º-A and 8.º-B brings the whole procedure, fee included. -/
theorem revision_fee_readings_differ : revisionFee true .municipality ≠ revisionFee false .municipality := by decide

/-! ## Art. 14 — public consultation -/

/-- Source: DL 146/2006 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Minimum length of the public consultation. -/
def minConsultaDays : Nat := 30

structure Consulta where
  announcedInMedia : Bool   -- n.º 2: anúncio with calendar, places and form of participation
  projectAndSummaryAvailable : Bool  -- n.º 3
  start : Nat
  stop : Nat
  approval : Nat

/-- Source: DL 146/2006 [decreto] art. 14 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). A consultation is regular if
announced in the media, the project and its summary are available, it lasts at least 30 days (length chosen by the
entity), and the plan is approved after it ends (final version after the period). -/
def consultaRegular (c : Consulta) : Bool :=
  c.announcedInMedia && c.projectAndSummaryAvailable &&
    decide (c.start + minConsultaDays ≤ c.stop) && decide (c.stop < c.approval)

theorem consulta_approval_late (c : Consulta) (h : consultaRegular c = true) :
    c.start + 30 < c.approval := by
  simp [consultaRegular, minConsultaDays] at h; omega

/-! ## Art. 15 — data to the European Commission -/

/-- Source: DL 146/2006 [decreto] art. 15 n.º 1 (vigor 2023-04-06). IA reporting: six months after entry into force
(`k = 0`), then every five years counted from 30 June 2005. -/
def n1Deadline (entryIntoForce : Date) : Nat → Date
  | 0 => addMonths entryIntoForce 6
  | k + 1 => cyc ⟨2005, 6, 30⟩ (k + 1)

/-- Source: DL 146/2006 [decreto] art. 15 n.º 2 (vigor 2023-04-06). 31 December 2008, then every five years. -/
def n2Deadline (k : Nat) : Date := cyc ⟨2008, 12, 31⟩ k

/-- Source: DL 146/2006 [decreto] art. 15 n.º 3 (vigor 2023-04-06). APA: every five years from 30 June 2020. -/
def n3Deadline (k : Nat) : Date := cyc ⟨2020, 6, 30⟩ (k + 1)

/-- Source: DL 146/2006 [decreto] art. 15 n.º 4 (vigor 2023-04-06). INAC / IMT lists of major infrastructures to APA
up to 45 days before the n.º 3 date. -/
def n4ListsDeadline (k : Nat) : Date := Date.ofDays ((n3Deadline k).toDays - 45)

theorem n4_2025 : n4ListsDeadline 0 = ⟨2025, 5, 16⟩ := by decide +kernel

/-- Source: DL 146/2006 [decreto] art. 15 n.º 5 a)-d) (vigor 2023-04-06). Fixed reporting dates of the old rounds. -/
def n5Fixed : List Date := [⟨2007, 12, 30⟩, ⟨2009, 1, 18⟩, ⟨2012, 12, 30⟩, ⟨2014, 1, 18⟩]

/-- Source: DL 146/2006 [decreto] art. 15 n.º 5 e) (vigor 2023-04-06). Map information: 30 December 2022, then every
five years. -/
def n5eDeadline (k : Nat) : Date := cyc ⟨2022, 12, 30⟩ k

/-- Source: DL 146/2006 [decreto] art. 15 n.º 5 f) (vigor 2023-04-06). Plan summaries: 18 January 2025, then every five
years. -/
def n5fDeadline (k : Nat) : Date := cyc ⟨2025, 1, 18⟩ k

/-- Source: DL 146/2006 [decreto] art. 15 n.º 6 (vigor 2023-04-06). An update of repository data must state its
reasons and the differences from the initial information. -/
def updateRegular (hasReasons hasDifferences : Bool) : Bool := hasReasons && hasDifferences

/-- The fixed old-round reports come after the corresponding map / plan deadlines of arts. 9 and 10. -/
theorem fixed_reports_after_rounds :
    (⟨2007, 6, 30⟩ : Date) < ⟨2007, 12, 30⟩ ∧ (⟨2008, 7, 18⟩ : Date) < ⟨2009, 1, 18⟩ ∧
    (⟨2012, 6, 30⟩ : Date) < ⟨2012, 12, 30⟩ ∧ (⟨2013, 7, 18⟩ : Date) < ⟨2014, 1, 18⟩ := by decide

/-- The first e) date precedes the maps it refers to (art. 9 n.os 9-10, due 2027). -/
theorem n5e_first_before_maps : n5eDeadline 0 < mapInfraSubmit 0 := by decide

/-- From 2027 on, each e) report follows the map deadlines of the same year. -/
theorem report_after_maps (j : Nat) :
    mapAglomDeadline j < n5eDeadline (j + 1) ∧ mapInfraApproval j < n5eDeadline (j + 1) := by
  constructor <;> show Date.key _ < Date.key _ <;>
    simp [mapAglomDeadline, mapInfraApproval, n5eDeadline, cyc, Date.key] <;> omega

/-- Each f) summary report follows the plan deadlines of the previous July. -/
theorem summary_after_plans (j : Nat) :
    planAglomDeadline j < n5fDeadline j ∧ planInfraApproval j < n5fDeadline j := by
  constructor <;> show Date.key _ < Date.key _ <;>
    simp [planAglomDeadline, planInfraApproval, n5fDeadline, cyc, Date.key] <;> omega

/-- The n.º 2 and n.º 3 cycles never fall in the same year. -/
theorem n2_n3_disjoint_years (j k : Nat) : (n2Deadline j).y ≠ (n3Deadline k).y := by
  simp [n2Deadline, n3Deadline, cyc]; omega

end Law.Acts.DL_146_2006.P007
