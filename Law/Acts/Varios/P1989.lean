import Law.Common

/-!
# Varios batch 1989 — mobility subsidy, storm-damage support, Madeira/Azores regional acts

## Validity
DLR 19/2010/M art. 22 a) revoked art. 20 of DLR 18/2005/M, from 2010-08-20 (art. 23), «na parte
relativa ao pessoal da carreira de inspecção de alto nível». The DB prints the article as in
force, with a note on this. Art. 20 deals only with the inspection career, which art. 16 places in
that «corpo especial». Art. 19 n.º 1 of DLR 19/2010/M keeps the competitions for access to a
category that were pending on that date «válidos até ao provimento das vagas pelos candidatos
seleccionados». Outside them, for that article this module formalizes the text before the
revocation.

## Articles formalized (text read from `data/dre.sqlite3`)
* `Portaria 138/2025 [decreto] art. 4` (vigor 2026-01-07): social mobility subsidy `Vi = X − copay`
  with the eligible cost `X` capped per route/passenger (n.º 1), the ticket-fee cap 35 € OW / 70 € RT
  for agency purchases (n.º 2–3), the 50 % reduction of copay and cap for a one-way trip (n.º 4) and
  the option of combining two one-way legs within 12 months under the round-trip values (n.º 5).
* `Portaria 86-A/2026 [corpo] art. 5` (vigor 1900-01-01): non-repayable grant, loss minus insurance
  and other support, at most 10 000 € (n.º 2–3), provisional grant and later repayment (n.º 5),
  revision for false declarations (n.º 6), no over-compensation (n.º 7).
* `Portaria 86-A/2026 [corpo] art. 8`: global allocation 50 000 000 € as hard spending ceiling.
* `Portaria 86-A/2026 [corpo] art. 9` (vigor 2026-07-16): application within 60 working days of
  publication (2026-02-20, from the DB header) (n.º 1), or until 2026-09-15 for the art. 4 n.º 2
  interventions, which also need the municipal opinion (n.º 2, 4); decision within 15 working days
  of the confirmation of losses for duly instructed files (n.º 6).
* `DLR 3/1998/M [corpo] art. 6, 7`: CREFP extraordinary meetings (president or ≥ 1/3 of members),
  8 working days notice, quorum (majority + president or representative), substitution of the
  al. cc) members only for permanent or > 6 months impossibility, chair; regulation within 90 days
  of the members' taking office.
* `DLR 18/2005/M [decreto] art. 14, 19, 20, 21, 22, 24, 25`: 60-day reply deadline after an IRF
  report; recruitment/promotion requirements of the managers and of the three careers; one-year
  probation and ranking order; impediments and which ones may be authorised.
* `DLR 42/2006/A [corpo] art. 15` (vigor 2021-12-16): RIAC front-office supplement 10/15/20 % of the
  career base from 2022/2023/2024, only while conditions last and functions are effectively
  exercised; `art. 20`: asset list within 120 days of entry into force.
* `DLR 24/2010/A [corpo] art. 10`: cessation of subsidised credit and three-year bar.
* `DLR 1/2015/A [corpo] art. 2, 8, 10, 20, 24-A, 30, 34` (Azores 2015 budget): 6 % cativação and its
  release, loan ceiling 79 143 000 € (19 143 000 € refinancing), active operations 4 000 000 €,
  expenditure-authorisation ladder, guarantee reduced to 2 % (contract windows), contractual tax
  benefit thresholds by island/sector, regional pension complement +2 % = 743 €.
* `DLR 26/2019/A [corpo] art. 41`: organic adaptation within 90 days of publication (2019-11-22,
  from the DB header).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Halved euro amounts are exact in cents.
* Portaria 138/2025: "com X ≤ 600 euros" is read as a cap on the eligible cost (`X := min cost cap`);
  a negative `X − copay` gives no subsidy (floored at 0; the text gives no negative subsidy).
  The ticket fee (n.º 3) is added only for agency purchases; "residentes equiparados" are grouped
  with residents, as in the alíneas. The Porto Santo cap (500 €) exists only on the Madeira–mainland
  routes (al. c, d). The 12 months of n.º 5 are counted to the same calendar day of the next year.
* Portaria 86-A/2026 art. 9: working days exclude Saturdays, Sundays and a holiday predicate given
  as a parameter (the holiday calendar is not in the article). `addWorkingDays` uses bounded search
  (fuel `7·n + 400` days), ample for any realistic holiday set.
* Day deadlines (DLR 3/1998/M art. 7, DLR 18/2005/M art. 14, DLR 42/2006/A art. 20, DLR 26/2019/A
  art. 41) are calendar days counted from the day after the trigger (`Date.addDays`).
* Classification grades are an ordered scale insuficiente < regular < bom < muitoBom; "classificação
  de Bom/Muito bom" is read as "at least" that grade. Judgments ("reconhecida competência",
  "qualidades de chefia", "aptidão", "razões excecionais", "relevância estratégica") are `Bool` inputs.
* DLR 18/2005/M art. 24 n.º 2 "graduação para ingresso no estágio" is modelled as a score where
  higher is better (only the lexicographic priority matters).
* DLR 1/2015/A art. 30: when several thresholds apply the lowest (most favourable) one is used;
  n.º 4 only removes the n.º 3 Terceira threshold.

## Theorems
* Mobility: `subsidy_le_max`, `maxSubsidy_table`, `student_ge_resident`, `oneWay_max_is_half`,
  `combine_can_gain`, `combine_can_lose` (n.º 5 combination helps when one leg exceeds the one-way
  cap, hurts when one leg is below the half copay — the beneficiary chooses, `pairSubsidy`).
* Storm grant: `grant_le_max`, `no_overcompensation`, `repayment_le_insurance_increase`,
  `budget_fits_5000_max`, `budget_exceeded_5001_max`; `n1_deadline_weekdays_only`.
* CREFP: `no_quorum_without_president`. IRF: `minYears_inspection`, `minYears_tecnica`,
  `minYears_tecnicoProfissional`, `director_readings_differ`, `management_never_authorisable`,
  `ranking_stage_dominates`.
* RIAC: `supplementRate_mono`. Budget 2015: `feei_max`, `authority_ladder`, `jan1_2012_gap`,
  `terceira_relocation_cliff`, `pension_743_not_exact_2pct`. `art41_deadline`.

## Notes (not findings)
* DLR 3/1998/M art. 6 n.º 1 writes "CREPF" for "CREFP" (drafting slip).
* DLR 18/2005/M art. 19 n.º 1 b) "este com, pelo menos, seis anos ... e com classificação de Muito bom":
  literally the requirements attach only to the principal category; a broader reading applies them
  to every candidate (`director_readings_differ`). Interpretive, not claimed as a finding.
* DLR 1/2015/A art. 24-A: n.º 1 covers contracts "após 1 de janeiro de 2012", n.º 3 those "em data
  anterior a 1 de janeiro de 2012": a contract dated 2012-01-01 (a Sunday) falls in neither
  (`jan1_2012_gap`) — a drafting slip with no practical effect.
* DLR 1/2015/A art. 34: 743 € is not exactly 2 % above any whole-cent amount
  (`pension_743_not_exact_2pct`), so the fixed figure embodies rounding; the article fixes 743 €.
* DLR 1/2015/A art. 30 n.º 4 only neutralises n.º 3 for relocations: a project relocated to Corvo
  keeps the 400 000 € threshold while one relocated to Terceira goes to 2 000 000 €
  (`terceira_relocation_cliff`) — a policy choice of the text.
* DLR 24/2010/A art. 10 "no prazo de três anos" is read as a three-year bar after the declaration.
* Portaria 86-A/2026 art. 9 n.º 1: with the weekday-only calendar the 60 working days end on
  2026-05-15; real holidays push it later. The n.º 2 date (2026-09-15) was set by the amendment in
  force 2026-07-16.

## Left out
Art. 9 n.º 3, 5, 7 (documents, publicity, transmission to IFAP), art. 19 n.º 2, art. 25 n.º 1 (general
regime), DLR 42/2006/A art. 15 n.º 1, 5 — organisational, no decidable content.

## Findings
None.
-/

namespace Law.Acts.Varios.P1989

open Law

/-! ## Portaria 138/2025 art. 4 — subsídio social de mobilidade -/

inductive Route | azoresMainland | madeiraMainland | madeiraAzores
  deriving DecidableEq, Repr

/-- `resident` covers "residentes e residentes equiparados". -/
inductive Passenger | resident | student
  deriving DecidableEq, Repr

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 1 (vigor 2026-01-07). Amount borne by the
beneficiary for a round trip: 119/89 € Azores, 79/59 € Madeira and inter-regional. -/
def copayRT : Route → Passenger → Cents
  | .azoresMainland, .resident => 11900
  | .azoresMainland, .student => 8900
  | .madeiraMainland, .resident => 7900
  | .madeiraMainland, .student => 5900
  | .madeiraAzores, .resident => 7900
  | .madeiraAzores, .student => 5900

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 1 (vigor 2026-01-07). Maximum eligible cost:
600 € Azores and inter-regional; 400 € Madeira, 500 € when origin/destination is Porto Santo. -/
def capRT : Route → Bool → Cents
  | .azoresMainland, _ => 60000
  | .madeiraMainland, portoSanto => if portoSanto then 50000 else 40000
  | .madeiraAzores, _ => 60000

structure Trip where
  route : Route
  pax : Passenger
  portoSanto : Bool
  oneWay : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 4 (vigor 2026-01-07). One-way only: copay and
maximum eligible value reduced by 50 %. -/
def copay (t : Trip) : Cents := if t.oneWay then copayRT t.route t.pax / 2 else copayRT t.route t.pax

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 4 (vigor 2026-01-07). Cap halved for one-way. -/
def cap (t : Trip) : Cents :=
  if t.oneWay then capRT t.route t.portoSanto / 2 else capRT t.route t.portoSanto

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 2 (vigor 2026-01-07). Maximum eligible ticket
issuing fee: 35 € one-way, 70 € round trip. -/
def feeCap (oneWay : Bool) : Cents := if oneWay then 3500 else 7000

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 3 (vigor 2026-01-07). Eligible cost X: carrier
price plus (agency purchases only) the fee up to its cap, the total not exceeding the n.º 1 cap. -/
def eligibleCost (t : Trip) (fare fee : Cents) (viaAgency : Bool) : Cents :=
  min (fare + (if viaAgency then min fee (feeCap t.oneWay) else 0)) (cap t)

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 1 (vigor 2026-01-07). `Vi = X − copay`,
floored at 0. -/
def subsidy (t : Trip) (fare fee : Cents) (viaAgency : Bool) : Cents :=
  max 0 (eligibleCost t fare fee viaAgency - copay t)

/-- Maximum subsidy for a trip type. -/
def maxSubsidy (t : Trip) : Cents := cap t - copay t

theorem subsidy_le_max (t : Trip) (fare fee : Cents) (a : Bool) :
    subsidy t fare fee a ≤ max 0 (maxSubsidy t) := by
  unfold subsidy maxSubsidy eligibleCost Cents at *
  cases a <;> simp only [Bool.false_eq_true, if_false, if_true] <;> omega

def allTrips : List Trip := Id.run do
  let mut l := []
  for r in [Route.azoresMainland, .madeiraMainland, .madeiraAzores] do
    for p in [Passenger.resident, .student] do
      for ps in [false, true] do
        for ow in [false, true] do
          l := ⟨r, p, ps, ow⟩ :: l
  return l

theorem allTrips_complete (t : Trip) : t ∈ allTrips := by
  cases t with
  | mk r p ps ow => cases r <;> cases p <;> cases ps <;> cases ow <;> decide

/-- Round-trip maximum subsidies: 481/511 € Azores, 321/341 € Madeira (421/441 € Porto Santo),
521/541 € between the regions. -/
theorem maxSubsidy_table :
    maxSubsidy ⟨.azoresMainland, .resident, false, false⟩ = 48100 ∧
    maxSubsidy ⟨.azoresMainland, .student, false, false⟩ = 51100 ∧
    maxSubsidy ⟨.madeiraMainland, .resident, false, false⟩ = 32100 ∧
    maxSubsidy ⟨.madeiraMainland, .resident, true, false⟩ = 42100 ∧
    maxSubsidy ⟨.madeiraMainland, .student, true, false⟩ = 44100 ∧
    maxSubsidy ⟨.madeiraAzores, .resident, false, false⟩ = 52100 ∧
    maxSubsidy ⟨.madeiraAzores, .student, false, false⟩ = 54100 := by decide

/-- Students never receive less than residents on the same trip and cost. -/
theorem student_ge_resident (r : Route) (ps ow : Bool) (fare fee : Cents) (a : Bool) :
    subsidy ⟨r, .resident, ps, ow⟩ fare fee a ≤ subsidy ⟨r, .student, ps, ow⟩ fare fee a := by
  cases r <;> cases ow <;> cases a <;>
    simp only [subsidy, eligibleCost, copay, cap, copayRT, capRT, Cents, Bool.false_eq_true,
      if_false, if_true] <;> omega

/-- n.º 4: the one-way maximum subsidy is exactly half the round-trip one, for every trip type. -/
theorem oneWay_max_is_half (r : Route) (p : Passenger) (ps : Bool) :
    2 * maxSubsidy ⟨r, p, ps, true⟩ = maxSubsidy ⟨r, p, ps, false⟩ := by
  cases r <;> cases p <;> cases ps <;> decide

/-- Source: Portaria 138/2025 [decreto] art. 4 n.º 5 (vigor 2026-01-07). Two one-way legs between
the same regions may be combined under the round-trip values if the return is within 12 months of
the outbound flight and the sum exceeds the round-trip copay. -/
def combinable (t : Trip) (out ret : Date) (a b : Cents) : Bool :=
  decide (ret ≤ (⟨out.y + 1, out.m, out.d⟩ : Date)) && decide (a + b > copayRT t.route t.pax)

/-- Subsidy of the combined pair under the round-trip values (fees ignored). -/
def combinedSubsidy (t : Trip) (a b : Cents) : Cents :=
  subsidy { t with oneWay := false } (a + b) 0 false

/-- Two separate one-way subsidies. -/
def separateSubsidy (t : Trip) (a b : Cents) : Cents :=
  subsidy { t with oneWay := true } a 0 false + subsidy { t with oneWay := true } b 0 false

/-- n.º 5 is an option ("pode combinar"): the beneficiary takes the better of the two. -/
def pairSubsidy (t : Trip) (out ret : Date) (a b : Cents) : Cents :=
  if combinable t out ret a b then max (combinedSubsidy t a b) (separateSubsidy t a b)
  else separateSubsidy t a b

def azRes : Trip := ⟨.azoresMainland, .resident, false, false⟩

/-- Legs of 400 € and 200 €: combining gives 481 € instead of 381 €. -/
theorem combine_can_gain : combinedSubsidy azRes 40000 20000 = 48100 ∧
    separateSubsidy azRes 40000 20000 = 38100 := by decide

/-- Legs of 50 € and 250 €: combining gives 181 € instead of 190,50 €. -/
theorem combine_can_lose : combinedSubsidy azRes 5000 25000 = 18100 ∧
    separateSubsidy azRes 5000 25000 = 19050 := by decide

/-! ## Portaria 86-A/2026 art. 5, 8, 9 -/

/-- Source: Portaria 86-A/2026 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Maximum per beneficiary. -/
def maxGrant : Cents := 1000000

/-- Source: Portaria 86-A/2026 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Grant = established loss
minus insurance indemnities (received or due) and other support, capped by n.º 2. -/
def grant (loss insurance other : Cents) : Cents :=
  min maxGrant (max 0 (loss - insurance - other))

theorem grant_le_max (l i o : Cents) : grant l i o ≤ maxGrant := by
  unfold grant maxGrant Cents at *; omega

/-- Source: Portaria 86-A/2026 [corpo] art. 5 n.º 7 (vigor 1900-01-01). Grant plus insurance never
exceeds the loss (unless the insurance alone already does, when the grant is 0). -/
theorem no_overcompensation (l i o : Cents) (ho : 0 ≤ o) :
    grant l i o + i ≤ max l i := by
  unfold grant maxGrant Cents at *; omega

/-- Source: Portaria 86-A/2026 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Provisional grant later
adjusted: amount to repay once the definitive indemnity is known (also n.º 6, with true values). -/
def repayment (granted loss finalInsurance other : Cents) : Cents :=
  max 0 (granted - grant loss finalInsurance other)

/-- The repayment never exceeds the increase of the indemnity over the one assumed. -/
theorem repayment_le_insurance_increase (l i i' o : Cents) (h : i ≤ i') :
    repayment (grant l i o) l i' o ≤ i' - i := by
  unfold repayment grant maxGrant Cents at *; omega

/-- Source: Portaria 86-A/2026 [corpo] art. 8 (vigor 1900-01-01). Global allocation 50 000 000 €,
the maximum expenditure. -/
def globalAllocation : Cents := 5000000000

def withinAllocation (grants : List Cents) : Bool := decide (grants.sum ≤ globalAllocation)

theorem budget_fits_5000_max : withinAllocation (List.replicate 5000 maxGrant) = true := by
  decide +kernel

theorem budget_exceeded_5001_max : withinAllocation (List.replicate 5001 maxGrant) = false := by
  decide +kernel

/-- Working day: Monday–Friday and not a holiday (`hol` is a parameter). -/
def isWorkingDay (hol : Date → Bool) (d : Date) : Bool := Date.weekday d < 5 && !hol d

def addWorkingDaysAux (hol : Date → Bool) : Nat → Nat → Nat → Nat
  | 0, day, _ => day
  | _ + 1, day, 0 => day
  | fuel + 1, day, k + 1 =>
      if isWorkingDay hol (Date.ofDays (day + 1)) then addWorkingDaysAux hol fuel (day + 1) k
      else addWorkingDaysAux hol fuel (day + 1) (k + 1)

/-- The `n`-th working day after `start`. -/
def addWorkingDays (hol : Date → Bool) (start : Date) (n : Nat) : Date :=
  Date.ofDays (addWorkingDaysAux hol (7 * n + 400) start.toDays n)

/-- Publication of Portaria 86-A/2026 (DR n.º 36/2026, Suplemento, 2026-02-20, DB header). -/
def publication86A : Date := ⟨2026, 2, 20⟩

/-- Source: Portaria 86-A/2026 [corpo] art. 9 n.º 2 (vigor 2026-07-16). Deadline for the art. 4
n.º 2 interventions. -/
def deadlineN2 : Date := ⟨2026, 9, 15⟩

/-- Source: Portaria 86-A/2026 [corpo] art. 9 n.º 1 (vigor 2026-07-16). General application within
60 working days of publication; n.º 2 and n.º 4: art. 4 n.º 2 interventions until 2026-09-15 and
with the mandatory municipal opinion. -/
def applicationAdmissible (hol : Date → Bool) (submitted : Date) (isArt4n2 municipalOpinion : Bool) :
    Bool :=
  if isArt4n2 then decide (submitted ≤ deadlineN2) && municipalOpinion
  else decide (submitted ≤ addWorkingDays hol publication86A 60)

/-- Source: Portaria 86-A/2026 [corpo] art. 9 n.º 6 (vigor 2026-07-16). The CCDR decides duly
instructed files within 15 working days after confirming the losses. -/
def decisionDeadline (hol : Date → Bool) (lossesConfirmed : Date) (dulyInstructed : Bool) :
    Option Date :=
  if dulyInstructed then some (addWorkingDays hol lossesConfirmed 15) else none

theorem n1_deadline_weekdays_only :
    addWorkingDays (fun _ => false) publication86A 60 = ⟨2026, 5, 15⟩ ∧
    addWorkingDays (fun _ => false) publication86A 60 < deadlineN2 := by
  decide +kernel

/-! ## DLR 3/1998/M art. 6, 7 — CREFP -/

/-- Source: DLR 3/1998/M [corpo] art. 6 n.º 1 (vigor 2017-08-02). Extraordinary meeting: by the
president's initiative or requested by at least one third of the members; notice ≥ 8 working days. -/
def extraordinaryValid (byPresident : Bool) (requesters members noticeWorkingDays : Nat) : Bool :=
  (byPresident || decide (3 * requesters ≥ members)) && decide (noticeWorkingDays ≥ 8)

/-- Source: DLR 3/1998/M [corpo] art. 6 n.º 2 (vigor 2017-08-02). Quorum: majority of members and the
president or his representative present. -/
def quorum (present members : Nat) (presidentOrRep : Bool) : Bool :=
  decide (2 * present > members) && presidentOrRep

theorem no_quorum_without_president (p m : Nat) : quorum p m false = false := by
  simp [quorum]

/-- Source: DLR 3/1998/M [corpo] art. 6 n.º 4 (vigor 2017-08-02). Members other than al. cc) may be
substituted on absence with prior notice; n.º 5: al. cc) members only on permanent impossibility or
temporary impossibility longer than six months. -/
def substitutionAllowed (isCC permanent : Bool) (monthsImpeded : Nat) (priorNotice : Bool) : Bool :=
  if isCC then permanent || decide (monthsImpeded > 6) else priorNotice

/-- Source: DLR 3/1998/M [corpo] art. 6 n.º 6 (vigor 2017-08-02). The regional government member for
education and vocational training chairs the plenary when present. -/
def plenaryChairIsMember (memberPresent : Bool) : Bool := memberPresent

/-- Source: DLR 3/1998/M [corpo] art. 7 (vigor 1900-01-01). Internal regulation approved within 90
days of the members taking office. -/
def regulationDeadline (posse : Date) : Date := posse.addDays 90

/-! ## DLR 18/2005/M — Inspeção Regional de Finanças -/

/-- Source: DLR 18/2005/M [decreto] art. 14 n.º 2 (vigor 1900-01-01). Audited entities report the
measures taken within 60 days of receiving the report (n.º 3: also private sector, as adapted). -/
def replyDeadline (receipt : Date) : Date := receipt.addDays 60

inductive Grade | insuficiente | regular | bom | muitoBom
  deriving DecidableEq, Repr

def Grade.rank : Grade → Nat
  | .insuficiente => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3

def atLeast (g min : Grade) : Bool := decide (min.rank ≤ g.rank)

inductive InspCat | estagiario | inspector | principal | superior | superiorPrincipal
  deriving DecidableEq, Repr

def InspCat.rank : InspCat → Nat
  | .estagiario => 0 | .inspector => 1 | .principal => 2 | .superior => 3 | .superiorPrincipal => 4

/-- Source: DLR 18/2005/M [decreto] art. 19 n.º 1 a) (vigor 1900-01-01). Regional inspector: graduate
with suitable degree and recognised competence (judgment input). -/
def eligibleRegionalInspector (graduate competence : Bool) : Bool := graduate && competence

/-- Source: DLR 18/2005/M [decreto] art. 19 n.º 1 b) (vigor 1900-01-01). Inspector-director, literal
reading: category ≥ principal; the principal ("este") needs ≥ 6 years and Muito bom. -/
def eligibleDirectorLiteral (c : InspCat) (years : Nat) (g : Grade) : Bool :=
  decide (InspCat.principal.rank ≤ c.rank) &&
    (c != .principal || (decide (years ≥ 6) && atLeast g .muitoBom))

/-- Broad reading: every candidate needs ≥ 6 years and Muito bom. -/
def eligibleDirectorBroad (c : InspCat) (years : Nat) (g : Grade) : Bool :=
  decide (InspCat.principal.rank ≤ c.rank) && decide (years ≥ 6) && atLeast g .muitoBom

theorem director_readings_differ :
    eligibleDirectorLiteral .superior 2 .bom = true ∧
    eligibleDirectorBroad .superior 2 .bom = false := by decide

/-- A promotion requirement: source category, minimum years in it, minimum grade. -/
structure Req (C : Type) where
  src : C
  years : Nat
  grade : Grade

def meets {C : Type} [DecidableEq C] (r : Req C) (c : C) (years : Nat) (g : Grade) : Bool :=
  decide (c = r.src) && decide (years ≥ r.years) && atLeast g r.grade

/-- Source: DLR 18/2005/M [decreto] art. 20 n.º 1 a)–c) (vigor 1900-01-01). Inspection career:
superior principal ← superior 5 y Muito bom; superior ← principal 4 y Bom; principal ← inspector
3 y ≥ Bom. -/
def inspReq : InspCat → Option (Req InspCat)
  | .superiorPrincipal => some ⟨.superior, 5, .muitoBom⟩
  | .superior => some ⟨.principal, 4, .bom⟩
  | .principal => some ⟨.inspector, 3, .bom⟩
  | _ => none

/-- Source: DLR 18/2005/M [decreto] art. 20 n.º 1 c), d) and n.º 2 (vigor 1900-01-01). Inspector ←
trainee who completed the one-year traineeship with success; trainee ← graduate selected by test. -/
def traineeshipYears : Nat := 1

def eligibleInspector (c : InspCat) (stageYears : Nat) (passed : Bool) : Bool :=
  decide (c = .estagiario) && decide (stageYears ≥ traineeshipYears) && passed

def eligibleTrainee (graduate passedSelection : Bool) : Bool := graduate && passedSelection

/-- Source: DLR 18/2005/M [decreto] art. 20 n.º 3 (vigor 1900-01-01). Candidates with course average
≥ 16 or "Bom com distinção" may be exempted from the written tests (assessed by interview only). -/
def mayBeExemptFromWritten (average : Nat) (bomComDistincao : Bool) : Bool :=
  decide (average ≥ 16) || bomComDistincao

def reqYears {C : Type} : Option (Req C) → Nat
  | some r => r.years
  | none => 0

/-- Minimum years from trainee entry to superior principal: 1 + 3 + 4 + 5 = 13. -/
theorem minYears_inspection :
    traineeshipYears + reqYears (inspReq .principal) + reqYears (inspReq .superior)
      + reqYears (inspReq .superiorPrincipal) = 13 := by decide

inductive TecCat | segunda | primeira | principal | especialista | coordenador
  deriving DecidableEq, Repr

/-- Source: DLR 18/2005/M [decreto] art. 21 a)–d) (vigor 1900-01-01). Técnico de finanças career:
coordinator ← especialista 3 y, grade above Bom (and leadership, `tecLeadershipNeeded`); especialista
← principal 3 y Muito bom; principal ← 1.ª classe 3 y Muito bom; 1.ª ← 2.ª classe 3 y ≥ Bom. -/
def tecReq : TecCat → Option (Req TecCat)
  | .coordenador => some ⟨.especialista, 3, .muitoBom⟩
  | .especialista => some ⟨.principal, 3, .muitoBom⟩
  | .principal => some ⟨.primeira, 3, .muitoBom⟩
  | .primeira => some ⟨.segunda, 3, .bom⟩
  | .segunda => none

def tecLeadershipNeeded (c : TecCat) : Bool := c == .coordenador

/-- Source: DLR 18/2005/M [decreto] art. 21 e) (vigor 1900-01-01). 2.ª classe: higher education
without licenciatura, traineeship passed with ≥ Bom (14 valores). -/
def eligibleTecSegunda (higherEdNonLicenciatura : Bool) (stageScore : Nat) : Bool :=
  higherEdNonLicenciatura && decide (stageScore ≥ 14)

theorem minYears_tecnica :
    reqYears (tecReq .primeira) + reqYears (tecReq .principal) + reqYears (tecReq .especialista)
      + reqYears (tecReq .coordenador) = 12 := by decide

inductive SecCat | estagiario | segunda | primeira | principal | especialista | coordenador
  deriving DecidableEq, Repr

/-- Source: DLR 18/2005/M [decreto] art. 22 a)–d) (vigor 1900-01-01). Secretário de finanças career:
coordinator ← especialista 3 y Muito bom (and leadership); especialista ← principal, principal ←
1.ª, 1.ª ← 2.ª, each 3 y ≥ Bom. -/
def secReq : SecCat → Option (Req SecCat)
  | .coordenador => some ⟨.especialista, 3, .muitoBom⟩
  | .especialista => some ⟨.principal, 3, .bom⟩
  | .principal => some ⟨.primeira, 3, .bom⟩
  | .primeira => some ⟨.segunda, 3, .bom⟩
  | _ => none

/-- Source: DLR 18/2005/M [decreto] art. 22 e), f) (vigor 1900-01-01). 2.ª classe ← trainee passing
the one-year traineeship; trainee ← secondary education (curso complementar) and written tests. -/
def secTraineeshipYears : Nat := 1

def eligibleSecTrainee (secondaryComplete passedWritten : Bool) : Bool :=
  secondaryComplete && passedWritten

theorem minYears_tecnicoProfissional :
    secTraineeshipYears + reqYears (secReq .primeira) + reqYears (secReq .principal)
      + reqYears (secReq .especialista) + reqYears (secReq .coordenador) = 13 := by decide

/-- Source: DLR 18/2005/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). Appointment as secretário
coordinator or entry without traineeship is provisional for one year, then definitive if apt,
otherwise return to the previous situation. Result: `some true` definitive, `some false` return,
`none` still provisional (or not provisional at all: `true`). -/
def provisionalOutcome (secCoordinator entryWithoutStage : Bool) (monthsServed : Nat) (apt : Bool) :
    Option Bool :=
  if secCoordinator || entryWithoutStage then
    if monthsServed ≥ 12 then some apt else none
  else some true

structure StageCandidate where
  stageFinal : Nat
  entryGraduation : Nat

/-- Source: DLR 18/2005/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Entry after traineeship:
ranked by final traineeship classification, then by graduation for entry into the traineeship. -/
def ranksBefore (a b : StageCandidate) : Bool :=
  decide (a.stageFinal > b.stageFinal) ||
    (decide (a.stageFinal = b.stageFinal) && decide (a.entryGraduation > b.entryGraduation))

theorem ranking_stage_dominates (a b : StageCandidate) (h : a.stageFinal > b.stageFinal) :
    ranksBefore a b = true ∧ ranksBefore b a = false := by
  simp [ranksBefore]; omega

inductive Kin | direct (degree : Nat) | collateral (degree : Nat)

inductive Activity
  | inspectKin (k : Kin)
  | management
  | relatedEntity (yearsSinceAction : Nat)
  | otherExternal
  | publicParticipation

/-- Source: DLR 18/2005/M [decreto] art. 25 n.º 3 (vigor 1900-01-01). Authorisation (al. c, d only)
requires: no harm to prestige, no weakening of authority, no risk to impartiality; n.º 4: revocable on
breach of its conditions. -/
def authorisationValid (prestige authority impartiality conditionsKept : Bool) : Bool :=
  prestige && authority && impartiality && conditionsKept

/-- Source: DLR 18/2005/M [decreto] art. 25 n.º 2 (vigor 1900-01-01). Forbidden to IRF managers and
inspectors: a) inspecting kin in direct line or collateral up to the 3rd degree; b) management in
commerce, industry or services; c) external activity for entities inspected in the last three years;
d) any other external activity except public participation — c) and d) authorisable (n.º 3). -/
def forbidden (a : Activity) (authorised : Bool) : Bool :=
  match a with
  | .inspectKin (.direct _) => true
  | .inspectKin (.collateral d) => decide (d ≤ 3)
  | .management => true
  | .relatedEntity y => decide (y < 3) && !authorised
  | .otherExternal => !authorised
  | .publicParticipation => false

theorem management_never_authorisable (auth : Bool) : forbidden .management auth = true := rfl

/-! ## DLR 42/2006/A art. 15, 20 — RIAC -/

/-- Source: DLR 42/2006/A [corpo] art. 15 n.º 3 (vigor 2021-12-16). Supplement rate: 10 % of the
career base from 2022-01-01, 15 % from 2023-01-01, 20 % from 2024-01-01. -/
def supplementRate (d : Date) : Rate :=
  if (⟨2024, 1, 1⟩ : Date) ≤ d then 20000
  else if (⟨2023, 1, 1⟩ : Date) ≤ d then 15000
  else if (⟨2022, 1, 1⟩ : Date) ≤ d then 10000
  else 0

/-- Source: DLR 42/2006/A [corpo] art. 15 n.º 2, 4 (vigor 2021-12-16). Due to assistentes técnicos
on public front-office service, only while the conditions persist and functions are effectively
exercised; in units of 10⁻⁵ cent. -/
def supplement (d : Date) (careerBase : Cents)
    (assistenteTecnico frontOffice conditionsPersist effective : Bool) : Int :=
  if assistenteTecnico && frontOffice && conditionsPersist && effective then
    scaled careerBase (supplementRate d)
  else 0

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

theorem supplementRate_mono (d e : Date) (h : d ≤ e) : supplementRate d ≤ supplementRate e := by
  unfold supplementRate Rate
  rw [date_le_iff] at h
  simp only [date_le_iff, Date.key] at *
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Source: DLR 42/2006/A [corpo] art. 20 (vigor 1900-01-01). Asset list approved within 120 days of
the entry into force (date as parameter). -/
def assetListDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

/-! ## DLR 24/2010/A art. 10 -/

/-- Source: DLR 24/2010/A [corpo] art. 10 (vigor 1900-01-01). Firms with proven false service
providers lose the subsidised credit and cannot benefit again for three years from the declaration. -/
def mayBenefitAgain (declaration : Date) (now : Date) : Bool :=
  decide ((⟨declaration.y + 3, declaration.m, declaration.d⟩ : Date) ≤ now)

def keepsBenefit (falseProviders : Bool) : Bool := !falseProviders

/-! ## DLR 1/2015/A — Azores budget 2015 -/

/-- Source: DLR 1/2015/A [corpo] art. 2 n.º 1 (vigor 1900-01-01). 6 % of the appropriations for goods
and services are captive (10⁻⁵ cent). -/
def captive (goodsServices : Cents) : Int := scaled goodsServices 6000

/-- Source: DLR 1/2015/A [corpo] art. 2 n.º 2 (vigor 1900-01-01). Release only for exceptional
reasons and with the finance member's authorisation. -/
def releaseAllowed (exceptional authorised : Bool) : Bool := exceptional && authorised

/-- Source: DLR 1/2015/A [corpo] art. 8 (vigor 2015-06-04). Loans up to 79 143 000 €, of which
19 143 000 € refinancing; the rest for EU-cofinanced (FEEI) projects. -/
def loanCap : Cents := 7914300000
def refinancingPart : Cents := 1914300000

def loansAuthorised (refin feei : Cents) : Bool :=
  decide (0 ≤ refin ∧ 0 ≤ feei ∧ refin ≤ refinancingPart ∧ feei ≤ loanCap - refinancingPart)

theorem feei_max : loansAuthorised 0 6000000000 = true ∧ loansAuthorised 0 6000000001 = false := by
  decide

/-- Source: DLR 1/2015/A [corpo] art. 10 (vigor 1900-01-01). Active operations up to 4 000 000 €. -/
def activeOpsAuthorised (amount : Cents) : Bool := decide (amount ≤ 400000000)

inductive Authority
  | directorOrAA | aafOrgan | secretary | president | council
  deriving DecidableEq, Repr

/-- Source: DLR 1/2015/A [corpo] art. 20 n.º 1 (vigor 1900-01-01). Expenditure limits: 100 000 €
directors and AA services, 200 000 € AAF bodies, 1 000 000 € vice-president/secretaries/
undersecretaries, 4 000 000 € president, no limit Council. -/
def authLimit : Authority → Option Cents
  | .directorOrAA => some 10000000
  | .aafOrgan => some 20000000
  | .secretary => some 100000000
  | .president => some 400000000
  | .council => none

def competent (a : Authority) (amount : Cents) : Bool :=
  match authLimit a with
  | some l => decide (amount ≤ l)
  | none => true

/-- Each rung of the ladder is competent for everything the lower one is. -/
theorem authority_ladder (x : Int) :
    (competent .directorOrAA x → competent .aafOrgan x) ∧
    (competent .aafOrgan x → competent .secretary x) ∧
    (competent .secretary x → competent .president x) ∧ competent .council x := by
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_, rfl⟩ <;>
    simp only [competent, authLimit, decide_eq_true_eq] at * <;> exact Int.le_trans h (by decide)

/-- Source: DLR 1/2015/A [corpo] art. 24-A n.º 1, 2, 4 (vigor 2015-03-27). Contracts (and
subcontracts) concluded after 2012-01-01 and up to 2016-12-31: guarantee 2 % of the price and
reinforcement per partial payment at most 2 %. `none` = this article does not apply. -/
def reducedGuaranteeRate (contract : Date) : Option Rate :=
  if (⟨2012, 1, 1⟩ : Date) < contract ∧ contract ≤ (⟨2016, 12, 31⟩ : Date) then some 2000 else none

/-- Source: DLR 1/2015/A [corpo] art. 24-A n.º 3 (vigor 2015-03-27). Contracts before 2012-01-01:
reduction to 2 % on request, after provisional acceptance or start of warranty, if no circumstance
allows (or will foreseeably allow) execution of the guarantee. -/
def oldContractReducible (contract : Date) (requested acceptedOrWarranty executionRisk : Bool) : Bool :=
  decide (contract < (⟨2012, 1, 1⟩ : Date)) && requested && acceptedOrWarranty && !executionRisk

theorem jan1_2012_gap (r a e : Bool) :
    reducedGuaranteeRate ⟨2012, 1, 1⟩ = none ∧ oldContractReducible ⟨2012, 1, 1⟩ r a e = false := by
  cases r <;> cases a <;> cases e <;> decide

inductive Island
  | corvo | flores | faial | pico | saoJorge | graciosa | santaMaria | terceira | saoMiguel
  deriving DecidableEq, Repr

def smallIsland : Island → Bool
  | .terceira | .saoMiguel => false
  | _ => true

structure Project where
  island : Island
  biotechAquaculture : Bool
  rdShare : Rate
  createsJobs : Bool
  relocatedFromOtherIsland : Bool

/-- Source: DLR 1/2015/A [corpo] art. 30 n.º 1–4 (vigor 2015-10-27). Investment threshold (value must
be strictly above): 2 000 000 €; 400 000 € on the seven smaller islands; 200 000 € marine biotech/
aquaculture with R&D ≥ 10 %; 1 000 000 € on Terceira with job creation, except relocations from
another island. The lowest applicable threshold is used. -/
def threshold (p : Project) : Cents :=
  let t1 : Cents := 200000000
  let t2a : Cents := if smallIsland p.island then 40000000 else t1
  let t2b : Cents := if p.biotechAquaculture && decide (p.rdShare ≥ 10000) then 20000000 else t1
  let t3 : Cents :=
    if p.island == .terceira && p.createsJobs && !p.relocatedFromOtherIsland then 100000000 else t1
  min (min t2a t2b) t3

def relevantForContractualBenefit (p : Project) (value : Cents) (strategic : Bool) : Bool :=
  decide (value > threshold p) && strategic

/-- n.º 4: the same Terceira job-creating project goes from 1 M€ to 2 M€ when relocated, while a
relocation to Corvo keeps 400 000 €. -/
theorem terceira_relocation_cliff :
    threshold ⟨.terceira, false, 0, true, false⟩ = 100000000 ∧
    threshold ⟨.terceira, false, 0, true, true⟩ = 200000000 ∧
    threshold ⟨.corvo, false, 0, true, true⟩ = 40000000 := by decide

/-- Source: DLR 1/2015/A [corpo] art. 34 (vigor 1900-01-01). Regional pension complement raised by 2 %,
annual 1.st-band amount fixed at 743 €. -/
def pensionComplementFirstBand : Cents := 74300

theorem pension_743_not_exact_2pct (x : Cents) : x * 102 ≠ pensionComplementFirstBand * 100 := by
  unfold pensionComplementFirstBand Cents at *; omega

/-! ## DLR 26/2019/A art. 41 -/

/-- Publication of DLR 26/2019/A (DR n.º 225/2019, 2019-11-22, DB header). -/
def publication26_2019 : Date := ⟨2019, 11, 22⟩

/-- Source: DLR 26/2019/A [corpo] art. 41 (vigor 1900-01-01). Organic adaptation of the SRPCBA by
regional regulatory decree within 90 days of publication. -/
def art41Deadline : Date := publication26_2019.addDays 90

theorem art41_deadline : art41Deadline = ⟨2020, 2, 20⟩ := by decide +kernel

end Law.Acts.Varios.P1989
