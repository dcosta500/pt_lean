import Law.Common

/-!
# Varios batch 1983 — miscellaneous national and regional articles

Text of every article read from `data/dre.sqlite3` (`tools/batches.py show Varios_1983`).

## Articles formalized
* `DR 20/2001 [corpo] art. 6`: transition of IDICT inspection staff to the new inspection careers
  (`transitionIDICT`), and n.º 2 escalão placement (equal or nearest higher index) with time counted
  only from the transition for the c)/e) cases (`placementIDICT`).
* `DR 3/2016 [corpo] art. 2`: eligibility for the subsídio de educação especial (`seeEligible`).
* `DR 3/2016 [corpo] art. 5`: first month of payment (`seeStartMonth`) and the request deadline
  for establishment attendance with the justified-late exception (`seeRequestAdmissible`).
* `DRR 7/1984/A [corpo] art. 5`: windows for the annual balance (31 Mar–30 Apr) and the provisional
  budget (by 30 Jun) (`balancoOnTime`, `orcamentoOnTime`).
* `DRR 7/1984/A [corpo] art. 10`: one-year conversion period (`conversionDeadline`); the start of the
  period is not stated in the article and is a parameter.
* `DRR 13/1993/M [decreto] art. 9, 15`: who may convene extraordinary sessions of the consultative and
  scientific commissions (`extraordinarySession9`, `extraordinarySession15`).
* `DRR 13/1993/M [decreto] art. 22-A`: three chefe de departamento posts and the transition rule
  (`chefeDeptPosts`, `chefeDeptTransition`).
* `DRR 13/1993/M [decreto] art. 28`: entry into force the day after publication (1993-05-25 from the DB
  header) (`entryIntoForce13_93`).
* `DRR 25/2011/A [anexo] art. 42`: composition sizes and majority with casting vote
  (`councilSize`, `councilDecides`, `councilMeetsEnough`).
* `DRR 25/2011/A [anexo] art. 52 g), q)`: plan due during November of the preceding year; annual report
  by 31 March of the following year (`planOnTime`, `reportOnTime`). The other alíneas are competences
  with nothing to compute.
* `DRR 25/2011/A [anexo] art. 68`: integration conditional on passing a course of ≥ 6 months held
  during the probationary period (`integrationAllowed`).
* `DRR 25/2011/A [anexo] art. 71`: inspection bars (kinship, functions < 3 years ago or in
  accumulation), the 2-year post-inspection ban and the authorisation for other activities.
* `DRR 24/2020/A [corpo] art. 2, 2-A`: pre-boarding RT-PCR test within 72 h; inter-island flights from
  São Miguel/Terceira, with the 6th-day retest contact for stays of ≥ 7 days.
* `Lei 34/1983 [corpo] art. 1, 4, 5`: incidence, annual due date rule (acquired by 30 September) and the
  escudo rates for motorcycles, aircraft and pleasure boats.
* `Lei 40/1996 [corpo] art. 6`: 20/15-day opinion deadline, extension/reduction, 5-day floor.
* `Lei 22/1999 [decreto] art. 4, 7, 8`: number of electoral agents to recruit, registration deadline,
  12-day notification deadline, and the substitution cascade on election day.

## Modelling choices
* Money: Lei 34/1983 amounts are in escudos (`Nat`), not converted.
* Ages, months, kilograms, cm³, HP and tonnage are `Nat`. Tonnage is in thousandths of a tonne, so
  "por tonelada ou fracção" is a ceiling division by 1000; "por cada 10 H.P. ou fracção" is a ceiling
  division by 10 on whole HP.
* Boats (art. 5 e)): both lines of each bracket (per tonne and per 10 HP) are read as cumulative, and the
  bracket rate applies to the whole tonnage (not marginally).
* DR 20/2001 art. 6: c) and e) are read as special cases of d) and f) (a principal specialist technical
  inspector who meets c) goes to inspector principal; otherwise d)). The annexed table is not in the DB
  text, but the alíneas carry the full rule.
* "Dois terços" (art. 15) and "um mínimo de dois terços" (art. 9) are both read as "at least two thirds".
* DRR 24/2020/A art. 2-A n.º 2: the "6.º dia, a contar da data de realização do teste" is counted with
  the test day excluded (test day + 6). The 72 hours are modelled in hours.
* Judgment calls are `Bool` inputs (formação adequada, justified late request, authorisation, etc.).

## Theorems
* `placementIDICT_ge`, `chefeDept_ge`: placement never lowers the index.
* `see_age_cliff`: 24-year-olds can qualify, 25-year-olds never.
* `seeStart_not_before_request`, `see_late_justified_ok`: n.º 3 makes the n.º 2 deadline non-preclusive.
* `balanco_early_noncompliant`: a balance presented before 31 March is literally out of the window.
* `session9_eq_session15`: under the "at least" reading arts. 9 and 15 coincide.
* `council_no_tie_full`: with all 3 members voting the casting vote is never needed.
* `integration_impossible_short_probation`: if the probation period is shorter than 6 months, no one
  can satisfy n.º 2.
* `inspect_bar_longer_than_post_ban`: the pre-inspection bar (3 years) is longer than the
  post-inspection ban (2 years) — an asymmetry, noted, not a finding.
* `retest_after_arrival`: the 6th-day retest contact always falls at least 3 days after departure.
* `aircraft_readings_differ`: the two readings of the aircraft brackets differ exactly at 1800, 2500
  and 4200 kg (see Notes).
* `boat_cliff_5t`: whole-tonnage bracket rates give a jump at 5 t.
* `annualTax_cliff`: acquisition on 30 Sep owes the whole year's tax, on 1 Oct nothing.
* `prazo40_floor`: every admissible deadline under Lei 40/1996 art. 6 is ≥ 5 days.
* `agents_triple`: the recruitment target is a multiple of 3 and of the members per table.
* `subst_wait_60`: no substitution under n.º 1 before 60 minutes.

## Findings
None.

## Notes (not findings)
* `aircraft_readings_differ`: withdrawn as a finding. The aircraft brackets of Lei 34/1983 art. 5 d)
  share their end points («De 1400 até 1800 - 100000$00», «De 1800 até 2500 - 150000$00»), so an
  aircraft of exactly 1800, 2500 or 4200 kg can be read into two of them. The tax no longer exists:
  by the DB note to the act, on DL 214/1991, «É eliminado o imposto especial criado pela presente
  Lei». The DB still prints the act as in force. DL 214/1991 is not in the DB and was not read.
* Lei 34/1983 art. 5 d) starts "De 1400" while art. 1 c) taxes only aircraft "de peso superior a
  1400 kg": the 1400 kg point is simply not taxed (harmless).
* DRR 13/1993/M art. 28 also carries the annexes; Anexo II is "(ver documento original)"; Anexo I is a
  verbal boundary description with nothing to compute.
* DRR 25/2011/A art. 42: both councils have 3 members (n.º 1: director, coordinator, one worker;
  n.º 2: director and two workers).
* Lei 22/1999 art. 4 n.º 2 does not fix the members per table; it is a parameter.

## Left out
* DRR 25/2011/A art. 15 and 51 (triaged, organisational).
-/

namespace Law.Acts.Varios.P1983
open Law

/-! ## Shared helper: escalão placement at equal or nearest higher index -/

/-- First index in `indices` (ascending escalão indices of the new category) that is `≥ cur`. -/
def equalOrNextAbove (indices : List Nat) (cur : Nat) : Option Nat :=
  indices.find? (fun i => decide (cur ≤ i))

theorem equalOrNextAbove_ge (indices : List Nat) (cur i : Nat)
    (h : equalOrNextAbove indices cur = some i) : cur ≤ i := by
  unfold equalOrNextAbove at h
  have := List.find?_some h
  simpa using this

/-! ## DR 20/2001 art. 6 -/

inductive OldCat
  | inspSupPrincipal | inspSuperior | inspPrincipal | inspector
  | inspPrincipalEquiparado   -- n.º 1 b): equiparados a inspectores, DL 219/93 art. 50 n.º 1 d)
  | itEspPrincipal | itEspecialista | itPrincipal
  | iAdjPrincipal | iAdjunto
  deriving DecidableEq, Repr

inductive NewCat
  -- carreira de inspector superior do trabalho
  | supPrincipal | superior | principal | inspector
  -- carreira de inspector técnico do trabalho
  | tecEspPrincipal | tecEspecialista | tecPrincipal
  -- carreira de inspector-adjunto do trabalho
  | adjEspPrincipal | adjEspecialista
  deriving DecidableEq, Repr

structure IDICTOfficial where
  cat : OldCat
  /-- Holds a curso superior that does not confer a licenciatura. -/
  cursoSuperiorNaoLic : Bool
  /-- "Formação adequada" under DR 3/2000 (judgment). -/
  formacaoAdequada : Bool
  yearsInCategory : Nat
  classifiedBom : Bool

/-- Outcome of the transition: new category, whether the post is "a extinguir quando vagar",
and whether it is a c)/e) case (subject to n.º 2). -/
structure Transition where
  newCat : NewCat
  toExtinguish : Bool
  specialCase : Bool
  deriving DecidableEq, Repr

/-- Source: DR 20/2001 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Transition of IDICT inspection staff (alíneas a)–f), c)/e) as special cases of d)/f)). -/
def transitionIDICT (o : IDICTOfficial) : Transition :=
  match o.cat with
  | .inspSupPrincipal => ⟨.supPrincipal, false, false⟩
  | .inspSuperior => ⟨.superior, false, false⟩
  | .inspPrincipal => ⟨.principal, false, false⟩
  | .inspector => ⟨.inspector, false, false⟩
  | .inspPrincipalEquiparado => ⟨.inspector, true, false⟩
  | .itEspPrincipal =>
      if o.cursoSuperiorNaoLic && o.formacaoAdequada then ⟨.principal, false, true⟩
      else ⟨.tecEspPrincipal, false, false⟩
  | .itEspecialista => ⟨.tecEspecialista, false, false⟩
  | .itPrincipal => ⟨.tecPrincipal, false, false⟩
  | .iAdjPrincipal =>
      if 3 ≤ o.yearsInCategory && o.classifiedBom && (o.cursoSuperiorNaoLic || o.formacaoAdequada)
      then ⟨.tecPrincipal, false, true⟩
      else ⟨.adjEspPrincipal, false, false⟩
  | .iAdjunto => ⟨.adjEspecialista, false, false⟩

/-- Source: DR 20/2001 [corpo] art. 6 n.º 2 (vigor 1900-01-01). For c)/e) transitions: escalão with equal or nearest higher index; time in the new category counts only from the transition (`false` = prior time does not count). -/
def placementIDICT (newIndices : List Nat) (curIndex : Nat) : Option Nat × Bool :=
  (equalOrNextAbove newIndices curIndex, false)

theorem placementIDICT_ge (l : List Nat) (c i : Nat) (h : (placementIDICT l c).1 = some i) :
    c ≤ i := equalOrNextAbove_ge l c i h

/-! ## DR 3/2016 art. 2 and 5 -/

structure SEEApplicant where
  age : Nat
  /-- "comprovada redução permanente de capacidade física, motora, orgânica, sensorial ou intelectual". -/
  permanentReduction : Bool
  /-- n.º 1 a)–d), each "por motivo dessa deficiência". -/
  sitA : Bool
  sitB : Bool
  sitC : Bool
  sitD : Bool
  /-- Needs individual support by a specialised technician. -/
  needsIndividualSupport : Bool
  /-- n.º 2/3: confirmation (SNIPI and/or school) that the support is not guaranteed by them. -/
  confirmedNotGuaranteed : Bool

/-- Source: DR 3/2016 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Eligibility: age ≤ 24, permanent disability, one of a)–d), and (n.º 2–3) confirmation that individual support is not otherwise guaranteed. -/
def seeEligible (a : SEEApplicant) : Bool :=
  decide (a.age ≤ 24) && a.permanentReduction && (a.sitA || a.sitB || a.sitC || a.sitD) &&
    (!a.needsIndividualSupport || a.confirmedNotGuaranteed)

theorem see_age_cliff (a : SEEApplicant) :
    (a.age = 25 → seeEligible a = false) ∧
    (seeEligible ⟨24, true, true, false, false, false, false, false⟩ = true) := by
  constructor
  · intro h; simp [seeEligible, h]
  · simp [seeEligible]

/-- Source: DR 3/2016 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Months as absolute indices (y*12+m): payment starts with the month attendance/support begins, but not before the month of the request. -/
def seeStartMonth (startMonth requestMonth : Nat) : Nat := max startMonth requestMonth

theorem seeStart_not_before_request (s r : Nat) : r ≤ seeStartMonth s r ∧ s ≤ seeStartMonth s r := by
  unfold seeStartMonth; omega

/-- The date one month before `t` (day clamped to the month's length). -/
def oneMonthBefore (t : Date) : Date :=
  let (y, m) := if t.m ≤ 1 then (t.y - 1, 12) else (t.y, t.m - 1)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DR 3/2016 [corpo] art. 5 n.º 2 (vigor 1900-01-01). For establishment attendance the request is due one month before the school year starts; n.º 3: a later request is admissible if justified (late diagnosis, vacancy, other objective circumstance). -/
def seeRequestAdmissible (forEstablishment : Bool) (request schoolYearStart : Date)
    (justified : Bool) : Bool :=
  !forEstablishment || decide (request ≤ oneMonthBefore schoolYearStart) || justified

theorem see_late_justified_ok (r s : Date) : seeRequestAdmissible true r s true = true := by
  simp [seeRequestAdmissible]

/-! ## DRR 7/1984/A art. 5 and 10 -/

/-- Source: DRR 7/1984/A [corpo] art. 5 b) (vigor 1900-01-01). The annual balance is presented between 31 March and 30 April (of year `y`). -/
def balancoOnTime (y : Nat) (d : Date) : Bool := decide (⟨y, 3, 31⟩ ≤ d) && decide (d ≤ ⟨y, 4, 30⟩)

/-- Source: DRR 7/1984/A [corpo] art. 5 c) (vigor 1900-01-01). The provisional budget is presented by 30 June. Quarterly balance sheets (a)) and documents on request (d)) carry no date. -/
def orcamentoOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ ⟨y, 6, 30⟩)

theorem balanco_early_noncompliant (y : Nat) : balancoOnTime y ⟨y, 3, 30⟩ = false := by
  have h : ¬ ((⟨y, 3, 31⟩ : Date) ≤ ⟨y, 3, 30⟩) := by
    show ¬ (Date.key _ ≤ Date.key _); simp only [Date.key]; omega
  simp [balancoOnTime, h]

/-- Source: DRR 7/1984/A [corpo] art. 10 (vigor 1900-01-01). The social services of Angra do Heroísmo and Horta have one year (from `start`, not stated in the article) to convert into associations; corresponding day of the next year, clamped. -/
def conversionDeadline (start : Date) : Date :=
  ⟨start.y + 1, start.m, min start.d (Date.daysInMonth (start.y + 1) start.m)⟩

/-! ## DRR 13/1993/M art. 9, 15, 22-A, 28 -/

structure SessionRequest where
  govRegional : Bool
  secretarioRegional : Bool
  directorPNM : Bool
  requestingMembers : Nat
  totalMembers : Nat

/-- Source: DRR 13/1993/M [decreto] art. 9 (vigor 1900-01-01). Consultative commission: extraordinary session on request of the Government, the Regional Secretary, the PNM director, or at least two thirds of its members. -/
def extraordinarySession9 (r : SessionRequest) : Bool :=
  r.govRegional || r.secretarioRegional || r.directorPNM ||
    decide (2 * r.totalMembers ≤ 3 * r.requestingMembers)

/-- Source: DRR 13/1993/M [decreto] art. 15 (vigor 1900-01-01). Scientific commission: same convening rule, "dois terços dos seus membros" read as at least two thirds. -/
def extraordinarySession15 (r : SessionRequest) : Bool :=
  r.govRegional || r.secretarioRegional || r.directorPNM ||
    decide (2 * r.totalMembers ≤ 3 * r.requestingMembers)

theorem session9_eq_session15 (r : SessionRequest) :
    extraordinarySession9 r = extraordinarySession15 r := rfl

/-- Source: DRR 13/1993/M [decreto] art. 22-A n.º 1 (vigor 1999-12-01). Three chefe de departamento posts, to be extinguished when vacated. -/
def chefeDeptPosts : Nat := 3

structure ChefeDeptResult where
  newIndex : Option Nat
  /-- n.º 4: time in the origin escalão counts for progression. -/
  priorTimeCounts : Bool
  deriving Repr

/-- Source: DRR 13/1993/M [decreto] art. 22-A n.º 3 (vigor 1999-12-01). Transition of chefes de repartição to equal or immediately higher index; n.º 4 prior escalão time counts when the impulse is ≤ 10 points; n.º 6 the option for the técnica superior career excludes the transition. -/
def chefeDeptTransition (optsTecSuperior : Bool) (newIndices : List Nat) (cur : Nat) :
    Option ChefeDeptResult :=
  if optsTecSuperior then none
  else
    let ni := equalOrNextAbove newIndices cur
    some ⟨ni, match ni with | some i => decide (i - cur ≤ 10) | none => false⟩

theorem chefeDept_ge (l : List Nat) (c : Nat) (r : ChefeDeptResult) (i : Nat)
    (h : chefeDeptTransition false l c = some r) (hi : r.newIndex = some i) : c ≤ i := by
  simp [chefeDeptTransition] at h
  subst h
  exact equalOrNextAbove_ge l c i hi

/-- Source: DRR 13/1993/M [decreto] art. 28 (vigor 1900-01-01). Entry into force the day after publication (DR n.º 121/1993 of 1993-05-25). -/
def entryIntoForce13_93 : Date := Date.addDays ⟨1993, 5, 25⟩ 1

example : entryIntoForce13_93 = ⟨1993, 5, 26⟩ := by decide

/-! ## DRR 25/2011/A art. 42, 52, 68, 71 -/

inductive SDIsland | saoMiguel | faial | terceira
  deriving DecidableEq, Repr

/-- Source: DRR 25/2011/A [anexo] art. 42 n.º 1 (vigor 1900-01-01). Council size: São Miguel = director + coordinator + 1 worker; n.º 2 Faial/Terceira = director + 2 workers. -/
def councilSize : SDIsland → Nat
  | .saoMiguel => 1 + 1 + 1
  | .faial | .terceira => 1 + 2

/-- Source: DRR 25/2011/A [anexo] art. 42 n.º 4 (vigor 1900-01-01). Majority of votes; on a tie the president's vote decides. -/
def councilDecides (yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (no < yes) || (decide (yes = no) && presidentYes)

/-- Source: DRR 25/2011/A [anexo] art. 42 n.º 3 (vigor 1900-01-01). At least one meeting in each month. -/
def councilMeetsEnough (meetingsInMonth : Nat) : Bool := decide (1 ≤ meetingsInMonth)

/-- With every member voting (3 votes) a tie is impossible: the casting vote is idle. -/
theorem council_no_tie_full (i : SDIsland) (yes no : Nat) (h : yes + no = councilSize i) (p : Bool) :
    councilDecides yes no p = decide (no < yes) := by
  cases i <;> simp [councilSize] at h <;> simp [councilDecides] <;> intro h1 <;> omega

/-- Source: DRR 25/2011/A [anexo] art. 52 g) (vigor 1900-01-01). The annual activity plan for year `y` is presented during November of year `y-1`. -/
def planOnTime (y : Nat) (d : Date) : Bool := decide (d.y + 1 = y) && decide (d.m = 11)

/-- Source: DRR 25/2011/A [anexo] art. 52 q) (vigor 1900-01-01). The annual activity report for year `y` is presented by 31 March of year `y+1`. -/
def reportOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ ⟨y + 1, 3, 31⟩)

/-- Source: DRR 25/2011/A [anexo] art. 68 n.º 2 (vigor 1900-01-01). Integration requires passing a specific course of at least six months held during the probationary period. -/
def integrationAllowed (passed : Bool) (courseMonths probationMonths : Nat) : Bool :=
  passed && decide (6 ≤ courseMonths) && decide (courseMonths ≤ probationMonths)

theorem integration_impossible_short_probation (p : Bool) (c pm : Nat) (h : pm < 6) :
    integrationAllowed p c pm = false := by
  simp [integrationAllowed]; intro _ _; omega

inductive Kin | none | recta (deg : Nat) | collateral (deg : Nat)
  deriving DecidableEq, Repr

/-- Source: DRR 25/2011/A [anexo] art. 71 n.º 2 (vigor 1900-01-01). Inspection/disciplinary action barred when it targets kin in the direct line (any degree) or collateral line up to the 3rd degree. -/
def kinBars : Kin → Bool
  | .none => false
  | .recta _ => true
  | .collateral d => decide (d ≤ 3)

/-- Source: DRR 25/2011/A [anexo] art. 71 n.º 3 (vigor 1900-01-01). Also barred where the inspector worked less than three years ago (months since leaving; `none` = never worked there) or works in accumulation. -/
def inspectionBarred (k : Kin) (monthsSinceWorkedThere : Option Nat) (accumulating : Bool) : Bool :=
  kinBars k || (match monthsSinceWorkedThere with | some m => decide (m < 36) | none => false) ||
    accumulating

/-- Source: DRR 25/2011/A [anexo] art. 71 n.º 5 (vigor 1900-01-01). May take a post at an inspected entity only two years after ceasing the inspection, unless returning to the activity held at appointment. -/
def postInspectionAllowed (inspectedThere returning : Bool) (monthsSinceCessation : Nat) : Bool :=
  !inspectedThere || returning || decide (24 ≤ monthsSinceCessation)

/-- Source: DRR 25/2011/A [anexo] art. 71 n.º 6 (vigor 1900-01-01). Other paid public functions or private activities only with an authorising order of the Regional Secretary given on prior opinion of the regional inspector (n.º 7: revocable). -/
def otherActivityAllowed (authorised priorOpinion revoked : Bool) : Bool :=
  authorised && priorOpinion && !revoked

/-- Asymmetry: 30 months after leaving an entity one still may not inspect it, but 30 months after
inspecting it one may work there. -/
theorem inspect_bar_longer_than_post_ban :
    inspectionBarred .none (some 30) false = true ∧ postInspectionAllowed true false 30 = true := by
  decide

/-! ## DRR 24/2020/A art. 2 and 2-A -/

/-- Source: DRR 24/2020/A [corpo] art. 2 n.º 1 (vigor 1900-01-01). Passengers flying to the Azores from active-transmission zones must show a negative RT-PCR test (n.º 2) taken within 72 h before departure, with the n.º 3 identifications. -/
def boardingAllowed (fromTransmissionZone rtPcr negative docComplete : Bool)
    (hoursBeforeDeparture : Nat) : Bool :=
  !fromTransmissionZone || (rtPcr && negative && docComplete && decide (hoursBeforeDeparture ≤ 72))

/-- Source: DRR 24/2020/A [corpo] art. 2-A n.º 1 (vigor 2020-11-28). Inter-island departures from São Miguel/Terceira require a negative RT-PCR within 72 h. -/
def interIslandBoardingAllowed (fromSMGorTER rtPcr negative docComplete : Bool)
    (hoursBeforeDeparture : Nat) : Bool :=
  !fromSMGorTER || (rtPcr && negative && docComplete && decide (hoursBeforeDeparture ≤ 72))

/-- Source: DRR 24/2020/A [corpo] art. 2-A n.º 2 (vigor 2020-11-28). For stays of 7 or more days, the passenger contacts the health authority on the 6th day counted from the test (day numbers; test day excluded). -/
def retestContactDay (testDay stayDays : Nat) : Option Nat :=
  if 7 ≤ stayDays then some (testDay + 6) else none

/-- Since the test is at most 72 h (3 days) before departure, the retest contact is at least 3 days
after the departure day. -/
theorem retest_after_arrival (testDay depDay stay d : Nat) (h72 : depDay ≤ testDay + 3)
    (h : retestContactDay testDay stay = some d) : depDay + 3 ≤ d := by
  unfold retestContactDay at h
  split at h
  · cases h; omega
  · cases h

/-! ## Lei 34/1983 art. 1, 4, 5 -/

inductive Good
  | motorcycle (cc ageYears : Nat)
  | aircraft (kg ageYears : Nat)
  /-- `tonMilli`: gross tonnage in thousandths of a tonne; `hp` whole horsepower. -/
  | boat (tonMilli hp ageYears : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 34/1983 [corpo] art. 1 (vigor 1990-07-02). Incidence: motorcycles > 500 cm³ under 5 years; aircraft > 1400 kg at take-off under 15 years; pleasure boats > 2 t under 10 years. -/
def taxable : Good → Bool
  | .motorcycle cc a => decide (500 < cc) && decide (a < 5)
  | .aircraft kg a => decide (1400 < kg) && decide (a < 15)
  | .boat t _ a => decide (2000 < t) && decide (a < 10)

/-- Source: Lei 34/1983 [corpo] art. 4 (vigor 1900-01-01). The tax is due in full for year `y` if the good was acquired by 30 September of that year. -/
def dueForYear (y : Nat) (acquired : Date) : Bool := decide (acquired ≤ ⟨y, 9, 30⟩)

/-- Source: Lei 34/1983 [corpo] art. 5 d) (vigor 1990-07-02). Aircraft rate, reading "até Y" as inclusive (a boundary weight takes the lower bracket). -/
def aircraftRateUpper (kg : Nat) : Nat :=
  if kg ≤ 1800 then 100000 else if kg ≤ 2500 then 150000 else if kg ≤ 4200 then 200000
  else if kg ≤ 5700 then 300000 else 500000

/-- Source: Lei 34/1983 [corpo] art. 5 d) (vigor 1990-07-02). Aircraft rate, reading "de X" as inclusive (a boundary weight takes the upper bracket; 5700 stays in the 4200–5700 bracket since the last one is "superior a 5700"). -/
def aircraftRateLower (kg : Nat) : Nat :=
  if kg < 1800 then 100000 else if kg < 2500 then 150000 else if kg < 4200 then 200000
  else if kg ≤ 5700 then 300000 else 500000

/-- Not a finding (see the header notes): the tax was abolished. The two readings of the brackets
differ only at the shared end points. -/
theorem aircraft_readings_differ (kg : Nat) :
    aircraftRateUpper kg ≠ aircraftRateLower kg ↔ (kg = 1800 ∨ kg = 2500 ∨ kg = 4200) := by
  unfold aircraftRateUpper aircraftRateLower
  repeat' split
  all_goals omega

def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: Lei 34/1983 [corpo] art. 5 e) (vigor 1990-07-02). Pleasure boats: per tonne-or-fraction plus per 10 HP-or-fraction, at the rates of the tonnage bracket (> 2–5, > 5–10, > 10–20, > 20–50, > 50 t). -/
def boatTax (tonMilli hp : Nat) : Nat :=
  let (perT, per10hp) :=
    if tonMilli ≤ 5000 then (600, 300) else if tonMilli ≤ 10000 then (800, 400)
    else if tonMilli ≤ 20000 then (1000, 500) else if tonMilli ≤ 50000 then (1200, 600)
    else (1400, 700)
  perT * ceilDiv tonMilli 1000 + per10hp * ceilDiv hp 10

/-- Source: Lei 34/1983 [corpo] art. 5 c) (vigor 1990-07-02). Annual tax in escudos for a taxable good (motorcycles 15000$00; aircraft under the "até inclusive" reading). -/
def annualTax (g : Good) : Nat :=
  if taxable g then
    match g with
    | .motorcycle _ _ => 15000
    | .aircraft kg _ => aircraftRateUpper kg
    | .boat t hp _ => boatTax t hp
  else 0

theorem boat_cliff_5t : boatTax 5000 0 = 3000 ∧ boatTax 5001 0 = 4800 := by decide

theorem annualTax_cliff (y : Nat) :
    dueForYear y ⟨y, 9, 30⟩ = true ∧ dueForYear y ⟨y, 10, 1⟩ = false := by
  have h1 : ((⟨y, 9, 30⟩ : Date) ≤ ⟨y, 9, 30⟩) := by
    show Date.key _ ≤ Date.key _; simp only [Date.key]; omega
  have h2 : ¬ ((⟨y, 10, 1⟩ : Date) ≤ ⟨y, 9, 30⟩) := by
    show ¬ (Date.key _ ≤ Date.key _); simp only [Date.key]; omega
  simp [dueForYear, h1, h2]

/-! ## Lei 40/1996 art. 6 -/

inductive RegionalOrgan | assembleia | governo
  deriving DecidableEq, Repr

inductive Adjust
  | none
  /-- n.º 2: extended for complexity. -/
  | extended (days : Nat)
  /-- n.º 2: reduced for declared, reasoned urgency. -/
  | reduced (days : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 40/1996 [corpo] art. 6 n.º 1 (vigor 2021-01-23). Default opinion deadline: 20 days (Legislative Assembly) or 15 days (regional government). -/
def defaultPrazo : RegionalOrgan → Nat
  | .assembleia => 20
  | .governo => 15

/-- Source: Lei 40/1996 [corpo] art. 6 n.º 2 (vigor 2021-01-23). Applicable deadline, if admissible: extension must lengthen it, reduction must shorten it and never below five days. -/
def prazo40 (o : RegionalOrgan) : Adjust → Option Nat
  | .none => some (defaultPrazo o)
  | .extended d => if defaultPrazo o < d then some d else none
  | .reduced d => if 5 ≤ d ∧ d < defaultPrazo o then some d else none

theorem prazo40_floor (o : RegionalOrgan) (a : Adjust) (d : Nat) (h : prazo40 o a = some d) :
    5 ≤ d := by
  cases o <;> cases a <;> simp [prazo40, defaultPrazo] at h <;> omega

/-! ## Lei 22/1999 art. 4, 7, 8 -/

/-- Source: Lei 22/1999 [decreto] art. 4 n.º 2 (vigor 2021-06-05). Agents to recruit per municipality: three times the number of tables operating in its parishes times the members per table. -/
def agentsToRecruit (tablesPerParish : List Nat) (membersPerTable : Nat) : Nat :=
  3 * tablesPerParish.sum * membersPerTable

theorem agents_triple (l : List Nat) (m : Nat) :
    3 ∣ agentsToRecruit l m ∧ m ∣ agentsToRecruit l m := by
  unfold agentsToRecruit
  exact ⟨⟨l.sum * m, by rw [Nat.mul_assoc]⟩, ⟨3 * l.sum, by rw [Nat.mul_comm]⟩⟩

/-- Source: Lei 22/1999 [decreto] art. 4 n.º 3 (vigor 2021-06-05). Registration at the câmara/junta until the 15th day after the notice; on the electronic platform at any time. -/
def registrationTimely (onPlatform : Bool) (notice reg : Date) : Bool :=
  onPlatform || decide (reg.toDays ≤ notice.toDays + 15)

/-- Source: Lei 22/1999 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Designated agents are notified by the mayor at least 12 days before the vote. -/
def notifiedInTime (notice election : Date) : Bool := decide (notice.toDays + 12 ≤ election.toDays)

inductive Designator | presidenteJunta | presidenteMesa
  deriving DecidableEq, Repr

inductive Pool | bolsa | electorsParishOrMunicipality
  deriving DecidableEq, Repr

/-- Source: Lei 22/1999 [decreto] art. 8 n.º 1 (vigor 2021-06-05). Substitution cascade: n.º 1 table not constituted 60 minutes after opening time → junta president from the bolsa; n.º 2 constituted table missing a member → table president from the bolsa; n.º 3 no bolsa agent available → junta president from parish/municipal electors, with agreement of a majority of the remaining members and representatives present. -/
def substitution (constituted : Bool) (minutesAfterOpening : Nat) (bolsaAvailable : Bool)
    (agreeing present : Nat) : Option (Designator × Pool) :=
  if !constituted && minutesAfterOpening < 60 then none
  else if bolsaAvailable then
    some (if constituted then (.presidenteMesa, .bolsa) else (.presidenteJunta, .bolsa))
  else if present < 2 * agreeing then some (.presidenteJunta, .electorsParishOrMunicipality)
  else none

theorem subst_wait_60 (m : Nat) (b : Bool) (a p : Nat) (h : m < 60) :
    substitution false m b a p = none := by
  simp [substitution, h]

end Law.Acts.Varios.P1983
