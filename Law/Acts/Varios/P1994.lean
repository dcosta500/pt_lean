import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1994: DL 58/2015, DL 58/2016, DL 60/2018, DL 95/2019, DL 81/2019, DL 27/2020, DL 57/2020,
# DL 91/2021, DL 36/2022, DL 48-B/2024

## Articles formalized
* DL 58/2015 arts. 5 (entry depends on the one-year course; portaria within 60 days), 7 (three-year stay,
  indemnity), 9 (automatic transition, 30-day opposition), 10 (repositioning, 52 € rule).
* DL 58/2016 arts. 3 (who has priority service), 13 (entry into force 120 days after publication).
* DL 60/2018 arts. 4 n.º 2 f) and n.º 3 (10 working-day consultation; call plans by 1 October; call periodicity),
  5 (payment flexibility for projects up to 240 000 €).
* DL 95/2019 arts. 2 (scope per specialty), 3 (rehabilitation operation; ≥ 50 % residential), 17 (60 days to
  regulate), 21 (entry into force 120 days after publication).
* DL 81/2019 arts. 9 (CID valid six years, earlier lapse), 14 (120 days to regulate).
* DL 27/2020 art. 4 (2020 CCDR election in October, five-year mandate; commissions end at new holders' posse).
* DL 57/2020 art. 2 (calendar of the XXXVI–XXXVIII magistrates' courses; early appointment; ranking rule n.º 10).
* DL 91/2021 arts. 7 (60 days from death), 8 (15 + 15 days, extinction on homologation), 11 (staff rights).
* DL 36/2022 arts. 3 (extraordinary price revision: 3 % / 20 % test, 20-day tacit acceptance, factor 1,1 / 1,04),
  4 (extension of the works period, tacit acceptance), 8 (in force until 2023-12-31).
* DL 48-B/2024 arts. 3 (four tranches 599 + 598 + 598 + 598 days), 4 (credit to the escalão, 365-day stay,
  25 % proportion for shorter suspended time, DL 74/2023 deduction).

## Modelling choices and readings
* Periods in "dias" are calendar days (`Date.addDays`); periods in years use `Law.Prazos.addMonths`.
  Publication dates come from the act headers shown by `show` (DL 58/2016 2016-08-29, DL 95/2019 2019-07-18,
  DL 81/2019 2019-06-17, DL 36/2022 2022-05-20). Entry-into-force dates of DL 58/2015 and of the acts cited in
  DL 95/2019 art. 2 (DL 220/2008, DL 40/90, DL 129/2002, DL 163/2006) are parameters.
* DL 58/2015 art. 10: the new career's positions are a list of base pays (cents) in ascending order; "nível
  imediatamente seguinte" is the first position strictly above the current pay. N.º 2 bumps once only, so the
  increase can still be below 52 € after the bump (`one_bump_may_stay_below_52`): a reading note.
* DL 58/2016 art. 3: "criança até aos dois anos de idade" read as under 24 months; the reading "up to the end of
  the age of two" (under 36 months) differs exactly for 24–35 months (`child_readings_differ`). The functional
  limitation in n.º 2 a) and the "evidente alteração" in b) are judgment inputs.
* DL 60/2018 art. 4 n.º 3: "bianualmente" read as every two years (the literal Portuguese sense is twice a
  year); recorded as a reading, not a finding.
* DL 91/2021 art. 11 n.º 6: "até final do prazo previsto no artigo 8.º" read as the homologation deadline of
  art. 8 n.º 2 (the last of the two 15-day periods). On time, extinction happens at most 90 days after the death
  (`extinction_within_90`).
* DL 36/2022 art. 3: weights and rates in milli-percent; the compensation factor in per-mille (1,1 = 1100).
  Requests after 2023-12-31 fall outside the regime (art. 8 n.º 2).
* DL 48-B/2024 art. 4 n.º 5: "proporção de 25 %" read as 25 % of the docente's suspended time per tranche, with
  cumulative rounding up; for 2393 days this reproduces exactly the art. 3 n.º 1 tranches
  (`proportional_reproduces_schedule`), and in general the tranches sum to the suspended time
  (`proportional_sum`). Art. 4 n.ºs 2–4: credited time is banked in the next escalão, but each progression needs 365
  days of actual stay, so a single crediting date moves a docente by at most one escalão (`one_step_per_credit`);
  "escalões seguintes" are reached on later dates. The 2393 days of art. 4 n.º 5 equal the sum of the art. 3
  tranches (`schedule_total`).

## Findings
None.

## Notes
* DL 57/2020 art. 2 n.º 11 fixes the judicial stage only for the XXXVII and XXXVIII courses; the XXXVI judicial
  stage is not set in this article. Every stage starts after the corresponding 2.º ciclo ends
  (`stages_after_second_cycle`).
* DL 95/2019 art. 17 deadline (2019-09-16) precedes the act's entry into force (2019-11-15) (`regs_before_eif`).

## Left out
* DL 58/2016 art. 3 n.º 3 (police presence, procedure); DL 60/2018 art. 4 n.ºs 1, 2 a)–e), g) and art. 5 a)–c)
  (programmatic measures without a decidable condition); DL 57/2020 art. 2 n.º 6 (reference to Lei 2/2008).
-/

namespace Law.Acts.Varios.P1994

open Law
open Law.Prazos (addMonths)

/-! ## DL 58/2015 — técnico superior especialista em orçamento e finanças públicas -/

/-- Source: DL 58/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Entry into the career depends on passing the
specific course, which runs during the probation period. -/
def ingressAllowed (passedCourse courseDuringProbation : Bool) : Bool :=
  passedCourse && courseDuringProbation

/-- Source: DL 58/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The course lasts one year (in months) and has
a theoretical and a practical phase. -/
def courseMonths : Nat := 12

/-- Source: DL 58/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). End of the one-year course. -/
def courseEnd (start : Date) : Date := addMonths start courseMonths

/-- Source: DL 58/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The portaria regulating the course is due within
60 days after the decree-law's entry into force. -/
def coursePortariaDeadline (eif : Date) : Date := eif.addDays 60

/-- Source: DL 58/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). End of the three-year compulsory stay, counted
from the end of the course with approval. -/
def stayEnd (courseApproved : Date) : Date := addMonths courseApproved 36

/-- Source: DL 58/2015 [decreto] art. 7 n.ºs 1-2 (vigor 1900-01-01). Indemnity owed when a worker recruited by
concurso leaves the Entidades before the three-year stay ends: the training costs imputable to the worker. -/
def stayIndemnity (recruitedByConcurso : Bool) (courseApproved leave : Date) (trainingCost : Cents) : Cents :=
  if recruitedByConcurso && decide (leave < stayEnd courseApproved) then trainingCost else 0

/-- Workers who entered by transition (art. 9), not by concurso, never owe the art. 7 indemnity. -/
theorem transitioned_owe_nothing (a l : Date) (c : Cents) : stayIndemnity false a l c = 0 := rfl

/-- Source: DL 58/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Last day to oppose the transition: 30 days
following the entry into force. -/
def oppositionDeadline (eif : Date) : Date := eif.addDays 30

/-- Source: DL 58/2015 [decreto] art. 9 n.ºs 1-3 (vigor 1900-01-01). A general técnico superior in the Entidades'
staff map at the entry into force transitions automatically, unless they opposed by a request to the head of the
Entidade within the 30 days. -/
def transitions (eif : Date) (generalTecnicoSuperior inStaffMap : Bool)
    (opposition : Option Date) (addressedToHead : Bool) : Bool :=
  let opposed := match opposition with
    | some d => addressedToHead && decide (eif < d) && decide (d ≤ oppositionDeadline eif)
    | none => false
  generalTecnicoSuperior && inStaffMap && !opposed

/-- A late opposition does not stop the transition. -/
theorem late_opposition_ineffective (eif d : Date) (h : oppositionDeadline eif < d) :
    transitions eif true true (some d) true = true := by
  simp only [transitions]
  have : ¬ (d ≤ oppositionDeadline eif) := fun h' => absurd h (Nat.not_lt.mpr h')
  simp [this]

/-- Source: DL 58/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Minimum increase (cents) below which the
worker moves one more position. -/
def minIncrease : Cents := 5200

/-- Source: DL 58/2015 [decreto] art. 10 n.ºs 1-2 (vigor 1900-01-01). Index of the new position: first level
strictly above the current pay; if the increase is below 52 € and a next position exists, that next one. -/
def reposition (levels : List Cents) (cur : Cents) : Option Nat :=
  match levels.findIdx? (fun l => decide (l > cur)) with
  | none => none
  | some i =>
    if levels.getD i 0 - cur < minIncrease && i + 1 < levels.length then some (i + 1) else some i

/-- N.º 2 bumps once only: the increase can stay below 52 € after the bump. -/
theorem one_bump_may_stay_below_52 :
    reposition [100000, 102000, 104000] 99000 = some 1 ∧ (102000 : Int) - 99000 < minIncrease := by
  decide

/-! ## DL 58/2016 — atendimento prioritário -/

/-- Facts about a person at a face-to-face service desk. -/
structure Person where
  /-- Incapacity degree (percent) recognised in an Atestado Multiúsos (0 if none). -/
  incapacityPct : Nat
  /-- Functional limitation as described in n.º 2 a) (judgment). -/
  functionalLimitation : Bool
  age : Nat
  /-- Evident alteration or limitation of physical or mental functions (judgment, n.º 2 b)). -/
  evidentLimitation : Bool
  pregnant : Bool
  /-- Age in months of an accompanying child carried in arms, if any. -/
  childMonths : Option Nat

/-- Source: DL 58/2016 [corpo] art. 3 n.º 2 a) (vigor 1900-01-01). Person with disability: limitation and ≥ 60 %
incapacity in an Atestado Multiúsos. -/
def disabled (p : Person) : Bool := p.functionalLimitation && decide (p.incapacityPct ≥ 60)

/-- Source: DL 58/2016 [corpo] art. 3 n.º 2 b) (vigor 1900-01-01). Elderly person: 65 or older with evident
limitation. -/
def elderly (p : Person) : Bool := decide (p.age ≥ 65) && p.evidentLimitation

/-- Source: DL 58/2016 [corpo] art. 3 n.º 2 c) (vigor 1900-01-01). Accompanied by a child "até aos dois anos",
read as under 24 months. -/
def withInfant (p : Person) : Bool :=
  match p.childMonths with
  | some m => decide (m < 24)
  | none => false

/-- Alternative reading of n.º 2 c): up to the end of the child's third year of life (under 36 months). -/
def withInfantWide (p : Person) : Bool :=
  match p.childMonths with
  | some m => decide (m < 36)
  | none => false

/-- Source: DL 58/2016 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Priority over the other people in face-to-face
service, for any public or private person. -/
def hasPriority (faceToFace : Bool) (p : Person) : Bool :=
  faceToFace && (disabled p || elderly p || p.pregnant || withInfant p)

/-- Age alone never gives priority: a 90-year-old with no evident limitation (and no other ground) has none. -/
theorem age_alone_not_enough (p : Person) (h1 : p.evidentLimitation = false) (h2 : disabled p = false)
    (h3 : p.pregnant = false) (h4 : withInfant p = false) : hasPriority true p = false := by
  simp [hasPriority, elderly, h1, h2, h3, h4]

/-- The two readings of "até aos dois anos" differ exactly for children of 24 to 35 months. -/
theorem child_readings_differ (m : Nat) (p : Person) (h : p.childMonths = some m) :
    withInfant p ≠ withInfantWide p ↔ 24 ≤ m ∧ m < 36 := by
  simp only [withInfant, withInfantWide, h]
  by_cases a : m < 24 <;> by_cases b : m < 36 <;> simp [a, b] <;> omega

/-- Source: DL 58/2016 [corpo] art. 13 (vigor 1900-01-01). Entry into force 120 days after publication
(published 2016-08-29). -/
def dl58_2016_eif : Date := Date.addDays ⟨2016, 8, 29⟩ 120

theorem dl58_2016_eif_date : dl58_2016_eif = ⟨2016, 12, 27⟩ := by decide

/-! ## DL 60/2018 — science funding simplification -/

/-- Source: DL 60/2018 [corpo] art. 4 n.º 2 f) (vigor 1900-01-01). Public consultation replaces prior hearing
only when the number of interested parties makes the hearing impracticable, and lasts at most 10 working days. -/
def consultationAllowed (hearingImpracticable : Bool) (workingDays : Nat) : Bool :=
  hearingImpracticable && decide (workingDays ≤ 10)

/-- Calls listed in DL 60/2018 art. 4 n.º 3. -/
inductive Call
  | advancedTraining | individualEmployment | institutionalEmployment | rdProjects
  | rdUnits | colabs | intlCapacity | networks
  deriving DecidableEq, Repr

/-- Source: DL 60/2018 [corpo] art. 4 n.º 3 a)-h) (vigor 1900-01-01). Period of each call in years
(`none` = permanently open; "bianualmente" read as every two years). -/
def callPeriodYears : Call → Option Nat
  | .advancedTraining => some 1
  | .individualEmployment => some 1
  | .institutionalEmployment => some 2
  | .rdProjects => some 2
  | .rdUnits => some 4
  | .colabs => none
  | .intlCapacity => none
  | .networks => none

/-- Source: DL 60/2018 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The plan for the years after `y` must be published
on the funder's website by 1 October of `y`. -/
def planPublishedInTime (y : Nat) (published : Date) : Bool := decide (published ≤ ⟨y, 10, 1⟩)

/-- Source: DL 60/2018 [corpo] art. 5 (vigor 1900-01-01). The payment flexibility measures cover R&D projects up to
240 000 € (cents, inclusive). -/
def paymentFlexibilityApplies (projectAmount : Cents) : Bool := decide (projectAmount ≤ 24000000)

/-! ## DL 95/2019 — rehabilitation of residential buildings -/

/-- Project specialties in DL 95/2019 art. 2 n.º 1. -/
inductive Specialty | functional | fire | thermal | acoustic | accessibility | telecom
  deriving DecidableEq, Repr

/-- Entry-into-force dates of the acts cited in art. 2 n.º 1 b)-e) (parameters, not read here). -/
structure CitedEif where
  dl220_2008 : Date
  dl40_90 : Date
  dl129_2002 : Date
  dl163_2006 : Date

/-- Source: DL 95/2019 [corpo] art. 3 b) (vigor 1900-01-01). Total or predominantly residential: at least 50 % of
the area for housing and complementary uses. -/
def predominantlyResidential (housingArea totalArea : Nat) : Bool := decide (2 * housingArea ≥ totalArea)

/-- Kinds of urbanistic operation (RJUE). -/
inductive Works | alteration | reconstructionOrExtension | other
  deriving DecidableEq, Repr

/-- Source: DL 95/2019 [corpo] art. 3 a) (vigor 1900-01-01). Rehabilitation operation: alteration works, or
reconstruction/extension works conditioned by pre-existing circumstances that prevent compliance. -/
def rehabOperation (w : Works) (constrainedByPreexisting : Bool) : Bool :=
  match w with
  | .alteration => true
  | .reconstructionOrExtension => constrainedByPreexisting
  | .other => false

/-- Source: DL 95/2019 [corpo] art. 2 n.º 1 a)-f) (vigor 1900-01-01). Whether the decree-law's regime applies to a
rehabilitation operation for a given specialty: licence up to 1977-01-01 (a, f) or prior control before the cited
act's entry into force (b-e; for e also the art. 23 DL 163/2006 transitional cases). -/
def scopeApplies (c : CitedEif) (rehab residential : Bool) (licence priorControl : Date)
    (art23Transitional : Bool) : Specialty → Bool
  | .functional => rehab && residential && decide (licence ≤ ⟨1977, 1, 1⟩)
  | .telecom => rehab && residential && decide (licence ≤ ⟨1977, 1, 1⟩)
  | .fire => rehab && residential && decide (priorControl < c.dl220_2008)
  | .thermal => rehab && residential && decide (priorControl < c.dl40_90)
  | .acoustic => rehab && residential && decide (priorControl < c.dl129_2002)
  | .accessibility => rehab && residential && (decide (priorControl < c.dl163_2006) || art23Transitional)

/-- Source: DL 95/2019 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Seismic vulnerability analysis applies to every
rehabilitation operation whatever the construction date. -/
def seismicApplies (rehab : Bool) (_constructionDate : Date) : Bool := rehab

/-- Source: DL 95/2019 [corpo] art. 17 n.ºs 1-2 (vigor 1900-01-01). Regulations (and the LNEC method) due within 60
days of publication (2019-07-18). -/
def dl95_2019_regsDeadline : Date := Date.addDays ⟨2019, 7, 18⟩ 60

/-- Source: DL 95/2019 [corpo] art. 21 (vigor 1900-01-01). Entry into force 120 days after publication. -/
def dl95_2019_eif : Date := Date.addDays ⟨2019, 7, 18⟩ 120

theorem regs_before_eif :
    dl95_2019_regsDeadline = ⟨2019, 9, 16⟩ ∧ dl95_2019_eif = ⟨2019, 11, 15⟩ ∧
    dl95_2019_regsDeadline < dl95_2019_eif := by decide

/-! ## DL 81/2019 — CID -/

/-- Source: DL 81/2019 [decreto] art. 9 (vigor 1900-01-01). A CID is valid for six years from issue, but lapses
earlier when the holder's functions in Portugal cease or a requirement for its grant stops holding. -/
def cidValid (issued today : Date) (functionsCeased : Option Date) (requirementsHold : Bool) : Bool :=
  decide (today < addMonths issued 72) && requirementsHold &&
    (match functionsCeased with
     | some c => decide (today < c)
     | none => true)

/-- Source: DL 81/2019 [decreto] art. 14 (vigor 2023-10-29). The regulating portaria is due within 120 days of
publication (2019-06-17). -/
def dl81_2019_portariaDeadline : Date := Date.addDays ⟨2019, 6, 17⟩ 120

/-! ## DL 27/2020 — CCDR elections 2020 -/

/-- Source: DL 27/2020 [corpo] art. 4 n.º 1 (vigor 2020-08-18). The 2020 election takes place in October 2020. -/
def election2020DateOk (d : Date) : Bool := d.y == 2020 && d.m == 10

/-- Source: DL 27/2020 [corpo] art. 4 n.º 1 (vigor 2020-08-18). Mandate of five years from the start of office. -/
def mandateEnd2020 (start : Date) : Date := addMonths start 60

/-- Source: DL 27/2020 [corpo] art. 4 n.º 2 (vigor 2020-08-18). The serving presidents' and vice-presidents'
commissions end on the new holders' taking of office. -/
def commissionActive (newHoldersPosse today : Date) : Bool := decide (today < newHoldersPosse)

/-! ## DL 57/2020 — magistrates' courses XXXVI–XXXVIII -/

/-- A closed date interval. -/
structure Span where
  start : Date
  stop : Date
  deriving DecidableEq, Repr

/-- Source: DL 57/2020 [corpo] art. 2 n.ºs 1-3 (vigor 2021-12-16). 2.º ciclo of the theoretical-practical phase,
Ministério Público track, for courses 36, 37, 38. -/
def secondCycleMP : Nat → Option Span
  | 36 => some ⟨⟨2021, 9, 1⟩, ⟨2022, 4, 8⟩⟩
  | 37 => some ⟨⟨2022, 4, 26⟩, ⟨2022, 12, 31⟩⟩
  | 38 => some ⟨⟨2023, 1, 9⟩, ⟨2023, 7, 15⟩⟩
  | _ => none

/-- Source: DL 57/2020 [corpo] art. 2 n.ºs 1-3 (vigor 2021-12-16). 2.º ciclo, judicial track. -/
def secondCycleJud : Nat → Option Span
  | 36 => some ⟨⟨2021, 9, 1⟩, ⟨2022, 7, 15⟩⟩
  | 37 => some ⟨⟨2022, 4, 26⟩, ⟨2023, 3, 31⟩⟩
  | 38 => some ⟨⟨2023, 1, 9⟩, ⟨2023, 12, 31⟩⟩
  | _ => none

/-- Source: DL 57/2020 [corpo] art. 2 n.ºs 1-3 (vigor 2021-12-16). 1.º ciclo (common to both tracks). -/
def firstCycle : Nat → Option Span
  | 36 => some ⟨⟨2020, 12, 2⟩, ⟨2021, 7, 15⟩⟩
  | 37 => some ⟨⟨2021, 9, 15⟩, ⟨2022, 4, 8⟩⟩
  | 38 => some ⟨⟨2022, 4, 19⟩, ⟨2022, 12, 21⟩⟩
  | _ => none

/-- Source: DL 57/2020 [corpo] art. 2 n.º 4 a)-c) (vigor 2021-12-16). Entry stage, Ministério Público. -/
def stageMP : Nat → Option Span
  | 36 => some ⟨⟨2022, 4, 19⟩, ⟨2022, 10, 30⟩⟩
  | 37 => some ⟨⟨2023, 1, 4⟩, ⟨2023, 7, 15⟩⟩
  | 38 => some ⟨⟨2023, 9, 1⟩, ⟨2024, 3, 1⟩⟩
  | _ => none

/-- Source: DL 57/2020 [corpo] art. 2 n.º 11 a)-b) (vigor 2021-12-16). Entry stage, judicial (only 37 and 38). -/
def stageJud : Nat → Option Span
  | 37 => some ⟨⟨2023, 4, 11⟩, ⟨2024, 3, 22⟩⟩
  | 38 => some ⟨⟨2024, 1, 8⟩, ⟨2024, 12, 31⟩⟩
  | _ => none

/-- `a` ends strictly before `b` starts, and the earlier cycle ends before the later starts. -/
def ordered (a b : Option Span) : Bool :=
  match a, b with
  | some x, some y => decide (x.stop < y.start)
  | _, _ => true

/-- Every cycle and stage follows the previous one, for both tracks and all three courses. -/
theorem stages_after_second_cycle :
    ∀ n ∈ [36, 37, 38], ordered (firstCycle n) (secondCycleMP n) = true ∧
      ordered (firstCycle n) (secondCycleJud n) = true ∧
      ordered (secondCycleMP n) (stageMP n) = true ∧ ordered (secondCycleJud n) (stageJud n) = true := by
  decide

/-- Source: DL 57/2020 [corpo] art. 2 n.º 5 (vigor 2021-12-16). Date from which the CEJ director may propose
early appointment: end of the first four months of the 2.º ciclo. -/
def earlyProposalFrom (secondCycle : Span) : Date := addMonths secondCycle.start 4

/-- Source: DL 57/2020 [corpo] art. 2 n.º 8 (vigor 2021-12-16). Stage of an early-appointed MP auditor: from the
appointment date to the course's n.º 4 end date. -/
def earlyStage (course : Nat) (appointed : Date) : Option Span :=
  (stageMP course).map fun s => ⟨appointed, s.stop⟩

/-- An auditor in the final ranking. -/
structure Auditor where
  earlyList : Bool
  grade : Nat

/-- Source: DL 57/2020 [corpo] art. 2 n.ºs 7, 9-10 (vigor 2021-12-16). Final ranking order: auditors in the n.º 7
list come first regardless of grade; within each list, higher grade first. -/
def ranksAbove (a b : Auditor) : Bool :=
  (a.earlyList && !b.earlyList) || (a.earlyList == b.earlyList && decide (a.grade > b.grade))

theorem early_list_beats_higher_grade (g h : Nat) :
    ranksAbove ⟨true, g⟩ ⟨false, h⟩ = true := by simp [ranksAbove]


/-! ## DL 91/2021 — Gabinetes of former Presidents (dates as day numbers, `Date.toDays`) -/

/-- Source: DL 91/2021 [corpo] art. 7 n.ºs 1, 3 (vigor 1900-01-01). The SGPR's extinction acts (inventory,
liquidation, destination of assets) must be concluded within 60 days of the former President's death. -/
def extinctionActsDeadline (death : Nat) : Nat := death + 60

/-- Source: DL 91/2021 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Proposal to the Conselho Administrativo within 15
days of the conclusion of the art. 7 procedure. -/
def proposalDeadline (concluded : Nat) : Nat := concluded + 15

/-- Source: DL 91/2021 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Homologation within 15 days of the proposal; the
Gabinete is extinct on homologation. -/
def homologationDeadline (proposed : Nat) : Nat := proposed + 15

/-- Source: DL 91/2021 [corpo] art. 11 n.ºs 2-3 (vigor 1900-01-01). Years counted towards the 15-year requirement:
service in the Gabinete plus earlier Presidency service when followed without interruption by the appointment. -/
def countedYears (gabineteYears earlierPRYears : Nat) (uninterrupted : Bool) : Nat :=
  gabineteYears + (if uninterrupted then earlierPRYears else 0)

/-- Source: DL 91/2021 [corpo] art. 11 n.ºs 2-4 (vigor 1900-01-01). Right to a post in the SGPR (after concurso):
at least 15 counted years at the death and no employment link prior to the appointment. -/
def hasPostRight (gabineteYears earlierPRYears : Nat) (uninterrupted priorLink : Bool) : Bool :=
  decide (countedYears gabineteYears earlierPRYears uninterrupted ≥ 15) && !priorLink

/-- Source: DL 91/2021 [corpo] art. 11 n.º 6 (vigor 1900-01-01). The concurso opens within 15 days of the death. -/
def concursoOpenDeadline (death : Nat) : Nat := death + 15

/-- Source: DL 91/2021 [corpo] art. 11 n.ºs 1, 5, 7 (vigor 1900-01-01). A Gabinete member keeps working (in the
SGPR) only with the post right and a candidacy without declaring non-opposition; otherwise functions cease on the
extinction date. -/
def keepsEmployment (right applied declaredNonOpposition : Bool) : Bool :=
  right && applied && !declaredNonOpposition

/-- On time, the Gabinete is extinct at most 90 days after the death, and the concurso (art. 11 n.º 6) must open
before the art. 7 acts are due. -/
theorem extinction_within_90 (death : Nat) :
    homologationDeadline (proposalDeadline (extinctionActsDeadline death)) = death + 90 ∧
    concursoOpenDeadline death < extinctionActsDeadline death := by
  simp only [homologationDeadline, proposalDeadline, extinctionActsDeadline, concursoOpenDeadline]
  exact ⟨trivial, by omega⟩

/-- Earlier Presidency service counts only when uninterrupted: 10 + 6 years qualifies, but not with a gap. -/
theorem interruption_matters : hasPostRight 10 6 true false = true ∧ hasPostRight 10 6 false false = false := by
  decide

/-! ## DL 36/2022 — extraordinary price revision in public works -/

/-- Source: DL 36/2022 [corpo] art. 3 n.º 1 a)-b) (vigor 2023-07-01). A material, labour type or equipment
qualifies if it is at least 3 % of the contract price and its year-on-year cost change is at least 20 %
(milli-percent). -/
def revisionEligible (weight yoy : Rate) : Bool := decide (weight ≥ 3000) && decide (yoy ≥ 20000)

/-- Source: DL 36/2022 [corpo] art. 8 n.ºs 1-2 (vigor 2023-07-01). Last day of the regime and of admissible
requests. -/
def regimeEnd : Date := ⟨2023, 12, 31⟩

/-- Source: DL 36/2022 [corpo] art. 8 n.º 1 (vigor 2023-07-01). In force from the day after publication
(2022-05-20) until 2023-12-31. -/
def dl36_2022_inForce (d : Date) : Bool := decide ((⟨2022, 5, 21⟩ : Date) ≤ d) && decide (d ≤ regimeEnd)

/-- Source: DL 36/2022 [corpo] art. 3 n.ºs 1, 2 a) (vigor 2023-07-01). A request is admissible if the item qualifies,
it is made by the provisional reception of the works and (art. 8 n.º 2) by 2023-12-31. -/
def requestAdmissible (weight yoy : Rate) (req provisionalReception : Date) : Bool :=
  revisionEligible weight yoy && decide (req ≤ provisionalReception) && decide (req ≤ regimeEnd)

/-- Source: DL 36/2022 [corpo] art. 3 n.º 3 b) (vigor 2023-07-01). Compensation factor on Ct (per mille): 1,1 for
requests up to 2023-06-30, 1,04 from 2023-07-01. -/
def compensationFactor (req : Date) : Nat := if req ≤ ⟨2023, 6, 30⟩ then 1100 else 1040

/-- Source: DL 36/2022 [corpo] art. 3 n.º 3 b) (vigor 2023-07-01). Updated coefficient Ct × factor (in thousandths
of the Ct unit). -/
def adjustedCt (ct : Nat) (req : Date) : Nat := ct * compensationFactor req

/-- Source: DL 36/2022 [corpo] art. 3 n.º 3 (vigor 2023-07-01). The owner must reply within 20 days of receipt,
otherwise the proposed method is tacitly accepted. -/
def ownerReplyDeadline (receipt : Date) : Date := receipt.addDays 20

/-- The owner's answer under art. 3 n.º 3. -/
inductive Reply | accept | counter | contractFormula | costGuarantee
  deriving DecidableEq, Repr

/-- The revision method finally applied. -/
inductive Method | contractorProposal | ownerCounter | contractFormula (factor : Nat) | costGuarantee
  deriving DecidableEq, Repr

/-- Source: DL 36/2022 [corpo] art. 3 n.ºs 3-4 (vigor 2023-07-01). Method applied: silence or a late reply means
tacit acceptance; failing agreement, the owner's counterproposal, or else its b) / c) choice, applies. -/
def revisionMethod (req receipt : Date) (reply : Option (Date × Reply)) (agreed : Option Method) : Method :=
  match agreed with
  | some m => m
  | none =>
    match reply with
    | none => .contractorProposal
    | some (d, r) =>
      if ownerReplyDeadline receipt < d then .contractorProposal
      else match r with
        | .accept => .contractorProposal
        | .counter => .ownerCounter
        | .contractFormula => .contractFormula (compensationFactor req)
        | .costGuarantee => .costGuarantee

/-- The factor drops from 1,1 to 1,04 overnight on 2023-07-01. -/
theorem factor_cliff : compensationFactor ⟨2023, 6, 30⟩ = 1100 ∧ compensationFactor ⟨2023, 7, 1⟩ = 1040 := by
  decide

/-- A request with the 1,04 factor falls after 2023-06-30 and by 2023-12-31; later requests are inadmissible. -/
theorem low_factor_window (w y : Rate) (req rec : Date) (h : requestAdmissible w y req rec = true)
    (hf : compensationFactor req = 1040) : (⟨2023, 6, 30⟩ : Date) < req ∧ req ≤ regimeEnd := by
  simp only [requestAdmissible, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [compensationFactor] at hf
  split at hf
  · simp at hf
  · rename_i hn
    refine ⟨?_, h.2⟩
    exact Nat.lt_of_not_le hn

/-- Source: DL 36/2022 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Extension of the execution period when materials
cannot be obtained for reasons not imputable to the contractor: the owner decides within 20 days of receipt;
silence means acceptance. No penalty and no extra payment either way. -/
def extensionGranted (materialsUnavailable notImputable : Bool) (receipt : Date)
    (decision : Option (Date × Bool)) : Bool :=
  materialsUnavailable && notImputable &&
    (match decision with
     | none => true
     | some (d, b) => if receipt.addDays 20 < d then true else b)

theorem silence_grants_extension (r : Date) : extensionGranted true true r none = true := rfl

/-! ## DL 48-B/2024 — recovery of teachers' frozen service time -/

/-- Source: DL 48-B/2024 [corpo] art. 3 n.º 1 a)-d) (vigor 1900-01-01). Recovery tranches (date, days). -/
def schedule : List (Date × Nat) :=
  [(⟨2024, 9, 1⟩, 599), (⟨2025, 7, 1⟩, 598), (⟨2026, 7, 1⟩, 598), (⟨2027, 7, 1⟩, 598)]

/-- Source: DL 48-B/2024 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Full suspended time (days). -/
def fullSuspended : Nat := 2393

/-- The four tranches of art. 3 add up to the 2393 days of art. 4 n.º 5. -/
theorem schedule_total : (schedule.map Prod.snd).foldl (· + ·) 0 = fullSuspended := by decide

/-- Source: DL 48-B/2024 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Tranche `k` (0..3) of a docente with less than
2393 days: 25 % of the time to recover, cumulative rounding up. -/
def proportionalTranche (s k : Nat) : Nat := (s * (k + 1) + 3) / 4 - (s * k + 3) / 4

theorem proportional_sum (s : Nat) :
    proportionalTranche s 0 + proportionalTranche s 1 + proportionalTranche s 2 + proportionalTranche s 3 = s := by
  simp only [proportionalTranche]; omega

theorem proportional_reproduces_schedule :
    (List.range 4).map (proportionalTranche fullSuspended) = schedule.map Prod.snd := by decide

/-- Source: DL 48-B/2024 [corpo] art. 4 n.º 7 (vigor 1900-01-01). Time to recover: suspended time minus what was
recovered under DL 74/2023 (excluding the time spent in the 5.º / 7.º escalão vacancy lists, passed as
`excludedListTime`). -/
def toRecover (suspended recovered74 excludedListTime : Nat) : Nat :=
  suspended - (recovered74 - excludedListTime)

/-- Source: DL 48-B/2024 [corpo] art. 3 n.ºs 1-2, art. 4 n.º 5 (vigor 1900-01-01). Days credited up to `asOf`:
full-time docentes get the art. 3 tranches, others 25 % per tranche; credits stop when nothing remains or when the
public employment link with the Ministry ends. -/
def credited (suspended r : Nat) (asOf : Date) (linkEnd : Option Date) : Nat :=
  (List.range 4).foldl (fun acc k =>
    let d := (schedule.getD k (⟨0, 0, 0⟩, 0)).1
    let amt := if suspended ≥ fullSuspended then (schedule.getD k (⟨0, 0, 0⟩, 0)).2 else proportionalTranche r k
    let active := decide (d ≤ asOf) && (match linkEnd with | some e => decide (d < e) | none => true)
    if active then acc + min (r - acc) amt else acc) 0

/-- With 600 days deducted under DL 74/2023, a full-time docente has 1793 days and is done by 2026-07-01;
a link ending in 2025-12 stops the credits after the second tranche. -/
theorem credited_examples :
    credited 2393 2393 ⟨2027, 7, 1⟩ none = 2393 ∧
    credited 2393 1793 ⟨2026, 7, 1⟩ none = 1793 ∧
    credited 2393 2393 ⟨2027, 7, 1⟩ (some ⟨2025, 12, 1⟩) = 1197 := by decide

/-- A teacher's position in the career. -/
structure Pos where
  step : Nat
  /-- Service time counted in the current escalão (days). -/
  accrued : Nat
  /-- Days actually spent in the current escalão. -/
  stay : Nat

/-- Source: DL 48-B/2024 [corpo] art. 4 n.ºs 1-4 (vigor 1900-01-01). Effect of a tranche of `c` days on the escalão
held on the crediting date: progression only when the module is complete and the docente has 365 days in the
escalão; surplus time is carried into the next escalão. `module s` = days needed in escalão `s`. -/
def applyCredit (module : Nat → Nat) (p : Pos) (c : Nat) : Pos :=
  let acc := p.accrued + c
  if acc ≥ module p.step ∧ p.stay ≥ 365 then ⟨p.step + 1, acc - module p.step, 0⟩ else ⟨p.step, acc, p.stay⟩

theorem one_step_per_credit (m : Nat → Nat) (p : Pos) (c : Nat) : (applyCredit m p c).step ≤ p.step + 1 := by
  simp only [applyCredit]; split <;> simp

theorem no_progress_before_365 (m : Nat → Nat) (p : Pos) (c : Nat) (h : p.stay < 365) :
    (applyCredit m p c).step = p.step := by
  simp only [applyCredit]; split
  · rename_i h'; omega
  · rfl

/-- Credited time is never lost: it stays in the escalão or carries over. -/
theorem credit_conserved (m : Nat → Nat) (p : Pos) (c : Nat) :
    (applyCredit m p c).accrued + (if (applyCredit m p c).step = p.step then 0 else m p.step) = p.accrued + c := by
  simp only [applyCredit]; split
  · rename_i h; simp; omega
  · simp

end Law.Acts.Varios.P1994
