import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DRR 2/2007/A — Azores Regional Secretariat of Education and Science (organic law), batch 007

## Articles formalized
* [decreto] 2 (transitional rules: n.º 10–12 30-day option period from publication; n.º 13 default
  placement and tie-break order a)–d); n.º 14 integration at the equal or next higher index; n.º 18
  retroactive effect of anexo I art. 7 n.º 4 from 2005-10-01).
* [anexo] 31 (CCCT: composition count, non-voting invitees, expenses at the "above index 405" bracket for members
  outside the regional administration, attendance fee per working day).
* [anexo] 95 (FRE board: president + 2 vogais; vogais' gratification 80 % of index 100 unless dirigente/chefia).
* [anexo] 96 (FRE board meets at least weekly; simple majority).
* [anexo] 107 (inspector superior career access: 3 years Muito bom or 5 years Bom; 3 years Bom; n.º 4 12-month
  reduction for masters/doctorate).
* [anexo] 110 (inspector técnico / inspector-adjunto career access).
* [anexo] 111 (admission to the stage: cumulative requirements, age 21–35, eliminatory methods except interview).
* [anexo] 113 (trainee status kept until posse within 6 months; reimbursement duty).
* [anexo] 115 (work at any hour; compensation and equal rest within the 8 following days).
* [anexo] 118 (conselheiro de orientação profissional career access; stage grade ≥ 14).
* [anexo] 121 (técnico contabilista: 1.ª classe access).

No article is left out whole.

## Data taken from outside the batch (read from the DB in this session)
* Art. 105 [anexo] (IRT careers: inspector superior; transitional inspector técnico / inspector-adjunto) and
  art. 114 [anexo] (training; contains no working-time circumstance) were read to check arts. 110 and 115; no
  value is taken from them.

## Modelling choices and readings
* Classifications are an ordered type; "classificados de Bom" is read as "at least Bom" (as art. 118 b) says
  expressly, "no mínimo, de Bom"). Service time is counted in months: `monthsMB` (years rated at least Muito bom)
  and `monthsBom` (years rated at least Bom).
* Art. 107 n.º 4 "é reduzido em 12 meses o tempo legalmente exigido": both alternatives of a) and b) and the
  single one of c) are reduced by 12 months.
* Art. 111 n.º 3 a) "idade compreendida entre os 21 e os 35 anos": completed years, both bounds inclusive.
* Art. 2 n.º 10–12 "no prazo de 30 dias a contar da data de publicação": calendar days, publication day excluded
  (`addDays`). Publication date 2007-01-30 is the DR date shown by the DB header.
* Art. 2 n.º 13: the a)–d) criteria are applied lexicographically (each one only to break ties of the previous).
* Art. 2 n.º 14: given the indices of the target career, the integration index is the least one ≥ the current
  index (`integrationIndex`); `none` if the target scale has no such index (the text does not cover that case).
* Money in integer cents; index values (index 100, daily allowance) are parameters.
* Art. 115 n.º 2: rest on day `r` is timely iff `work < r ≤ work + 8`.

## Findings
* Art. 115 n.º 2 [anexo]: wrong reference. «Quando ocorra o circunstancialismo previsto no artigo
  anterior» says «artigo anterior» for «número anterior»: the preceding article (114, training)
  describes no circumstance, and the one meant (work at night, on rest days or holidays) is in n.º 1
  of art. 115 itself. It is a writing error with no effect: the compensation and the equal rest
  within 8 days apply in the case of n.º 1 (`art115_intended_triggers`).
  `art115_literal_trigger_eq_false` only illustrates the letter of the reference.

## Notes (not findings)
* Art. 2 n.º 18 gives effect from 2005-10-01, before the diploma's own publication (`art2_18_retroactive`).
* Art. 31 n.º 4 limits expenses to members outside the regional administration, but n.º 5 grants the attendance
  fee to all members.

## Left out
[decreto] Art. 2 n.os 1 to 9 and 15 (individual transfers; n.º 15 repeats the index rule of n.º 14
for one post), 16 (reference to DL 353-A/89 art. 18 n.os 2 and 3) and 17 (organisational). [anexo]
Art. 31 n.º 1 (role of the CCCT), art. 95 n.os 2 and 3 (status of the president, appointment of the
vogais), art. 96 n.os 1 and 3 (competences), art. 107 n.os 1 and 3 and art. 110 n.º 1 (entry under
the general law, optional paper), art. 111 n.os 1 and 2 (stage required, number of vacancies), art.
113 n.os 1, 3 and 5 to 7 (stage regulation, appointment and pay) and art. 121 n.º 3 (pay scale of
DLR 6/2001/A).
-/

namespace Law.Acts.DRR_2_2007_A.P007

open Law
open Law.Civil.GeralObrigacoes (addMonths)

/-! ## Classifications and service time -/

/-- Performance classifications, ordered. -/
inductive Classif | insuficiente | regular | bom | muitoBom | excelente
  deriving DecidableEq, Repr

def Classif.rank : Classif → Nat
  | .insuficiente => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3 | .excelente => 4

/-- Service record in the current category. -/
structure Record where
  /-- months in the category rated at least Muito bom -/
  monthsMB : Nat
  /-- months in the category rated at least Bom -/
  monthsBom : Nat
  deriving Repr

/-- "três anos classificados de Muito bom ou cinco anos classificados de Bom", minus a reduction in months. -/
def mbOrBom (r : Record) (reduction : Nat) : Bool :=
  decide (36 - reduction ≤ r.monthsMB) || decide (60 - reduction ≤ r.monthsBom)

/-- "três anos classificados de Bom", minus a reduction in months. -/
def bom3 (r : Record) (reduction : Nat) : Bool := decide (36 - reduction ≤ r.monthsBom)

/-! ## Art. 107 — inspector superior do trabalho -/

inductive InspSupCat | estagiario | inspector | principal | superior | superiorPrincipal
  deriving DecidableEq, Repr

/-- Source: DRR 2/2007/A [anexo] art. 107 n.º 4 (vigor 1900-01-01). 12-month reduction for a masters or doctorate of interest to the IRT. -/
def art107Reduction (postgradOfInterest : Bool) : Nat := if postgradOfInterest then 12 else 0

/-- Source: DRR 2/2007/A [anexo] art. 107 n.º 2 (vigor 1900-01-01). Eligibility to compete for promotion to `target` from `current`; for `inspector`, the stage concluded with success. -/
def art107Eligible (target current : InspSupCat) (r : Record) (postgrad stagePassed : Bool) : Bool :=
  let red := art107Reduction postgrad
  match target, current with
  | .superiorPrincipal, .superior => mbOrBom r red
  | .superior, .principal => mbOrBom r red
  | .principal, .inspector => bom3 r red
  | .inspector, .estagiario => stagePassed
  | _, _ => false

/-- With a qualifying postgraduate degree, two years rated Muito bom suffice for inspector superior principal. -/
theorem art107_postgrad_two_years :
    art107Eligible .superiorPrincipal .superior ⟨24, 24⟩ true false = true ∧
    art107Eligible .superiorPrincipal .superior ⟨24, 24⟩ false false = false := by decide

/-- The reduction never makes a candidate ineligible (monotone in the degree). -/
theorem art107_reduction_monotone (t c : InspSupCat) (r : Record) (s : Bool) :
    art107Eligible t c r false s = true → art107Eligible t c r true s = true := by
  cases t <;> cases c <;> simp [art107Eligible, art107Reduction, mbOrBom, bom3] <;> omega

/-! ## Art. 110 — inspector técnico / inspector-adjunto -/

inductive TecCat
  | adjuntoEspecialista | adjuntoEspecialistaPrincipal
  | tecnicoPrincipal | tecnicoEspecialista | tecnicoEspecialistaPrincipal
  deriving DecidableEq, Repr

/-- Source: DRR 2/2007/A [anexo] art. 110 n.º 2 (vigor 1900-01-01). Access within the inspector técnico / inspector-adjunto careers; for técnico principal, a non-licenciatura higher course or an approved training course. -/
def art110Eligible (target current : TecCat) (r : Record) (higherCourseOrTraining : Bool) : Bool :=
  match target, current with
  | .tecnicoEspecialistaPrincipal, .tecnicoEspecialista => mbOrBom r 0
  | .tecnicoEspecialista, .tecnicoPrincipal => mbOrBom r 0
  | .tecnicoPrincipal, .adjuntoEspecialistaPrincipal => bom3 r 0 && higherCourseOrTraining
  | .adjuntoEspecialistaPrincipal, .adjuntoEspecialista => bom3 r 0
  | _, _ => false

/-- Crossing from the adjunto to the técnico career needs the course even with a long Bom record. -/
theorem art110_crossing_needs_course :
    art110Eligible .tecnicoPrincipal .adjuntoEspecialistaPrincipal ⟨120, 120⟩ false = false := by decide

/-! ## Art. 111 — admission to the stage -/

structure StageCandidate where
  age : Nat
  fitAndProfile : Bool
  vaccinated : Bool
  lightVehicleLicence : Bool
  deriving Repr

/-- Source: DRR 2/2007/A [anexo] art. 111 n.º 3 (vigor 1900-01-01). Cumulative requirements for the inspector superior stage contest. -/
def art111Admissible (c : StageCandidate) : Bool :=
  decide (21 ≤ c.age) && decide (c.age ≤ 35) && c.fitAndProfile && c.vaccinated && c.lightVehicleLicence

/-- Selection results of art. 111 n.º 3–4. -/
structure SelectionResults where
  knowledgeTests : Bool
  curricular : Bool
  medical : Bool
  psychological : Bool
  interviewScore : Nat
  deriving Repr

/-- Source: DRR 2/2007/A [anexo] art. 111 n.º 5 (vigor 1900-01-01). Every method except the interview (n.º 4 c)) is eliminatory. -/
def art111Survives (s : SelectionResults) : Bool :=
  s.knowledgeTests && s.curricular && s.medical && s.psychological

theorem art111_interview_not_eliminatory (s : SelectionResults) (k : Nat) :
    art111Survives { s with interviewScore := k } = art111Survives s := rfl

theorem art111_age_window (c : StageCandidate) :
    art111Admissible c = true → 21 ≤ c.age ∧ c.age ≤ 35 := by
  simp [art111Admissible]; omega

/-! ## Art. 113 — stage regime -/

/-- Source: DRR 2/2007/A [anexo] art. 113 n.º 2 (vigor 1900-01-01). Trainee status runs from the end of the stage to posse only if posse occurs within six months of the end. -/
def art113StatusKept (stageEnd posse : Date) : Bool :=
  decide (stageEnd ≤ posse) && decide (posse ≤ addMonths stageEnd 6)

/-- Source: DRR 2/2007/A [anexo] art. 113 n.º 4 (vigor 1900-01-01). Reimbursement of training costs and stage pay when, after appointment and by own fault, the service given is shorter than the stage. -/
def art113MustReimburse (appointed imputable : Bool) (serviceMonths stageMonths : Nat) : Bool :=
  appointed && imputable && decide (serviceMonths < stageMonths)

/-- Source: DRR 2/2007/A [anexo] art. 113 n.º 4 (vigor 1900-01-01). Amount to reimburse: all training expenses plus stage remuneration. -/
def art113Reimbursement (appointed imputable : Bool) (serviceMonths stageMonths : Nat)
    (trainingCosts stagePay : Cents) : Cents :=
  if art113MustReimburse appointed imputable serviceMonths stageMonths then trainingCosts + stagePay else 0

/-- The reimbursement is all-or-nothing: one month short costs as much as leaving at once. -/
theorem art113_cliff (s : Nat) (tc sp : Cents) :
    art113Reimbursement true true s (s + 1) tc sp = art113Reimbursement true true 0 (s + 1) tc sp := by
  simp [art113Reimbursement, art113MustReimburse]

/-! ## Art. 115 — working time -/

/-- Source: DRR 2/2007/A [anexo] art. 115 n.º 1 (vigor 1900-01-01). The circumstance: work at night, on a weekly rest day or holiday because the service requires it. -/
def art115Circumstance (serviceNeed nightOrRestOrHoliday : Bool) : Bool := serviceNeed && nightOrRestOrHoliday

/-- Article 114 [anexo] (training) states no working-time circumstance. -/
def art114Circumstance (_serviceNeed _nightOrRestOrHoliday : Bool) : Bool := false

/-- Source: DRR 2/2007/A [anexo] art. 115 n.º 2 (vigor 1900-01-01). Right to compensation and equal rest, triggered by the circumstance of `trigger`. -/
def art115Entitled (trigger : Bool → Bool → Bool) (serviceNeed nightOrRestOrHoliday : Bool) : Bool :=
  trigger serviceNeed nightOrRestOrHoliday

/-- Source: DRR 2/2007/A [anexo] art. 115 n.º 2 (vigor 1900-01-01). The equal rest falls on one of the eight following days. -/
def art115RestTimely (workDay restDay : Date) : Bool :=
  decide (workDay < restDay) && decide (restDay ≤ workDay.addDays 8)

/-- The letter of the reference («artigo anterior» = art. 114, which describes no circumstance).
Only an illustration of the wrong reference: n.º 2 does apply, in the case of n.º 1. -/
theorem art115_literal_trigger_eq_false (a b : Bool) :
    art115Entitled art114Circumstance a b = false := rfl

/-- With the reference corrected to n.º 1, n.º 2 applies to night or rest-day work required by the
service. -/
theorem art115_intended_triggers : art115Entitled art115Circumstance true true = true := rfl

/-! ## Art. 118 — conselheiro de orientação profissional -/

inductive COPCat | estagiario | segunda | primeira | principal | assessor | assessorPrincipal
  deriving DecidableEq, Repr

/-- Source: DRR 2/2007/A [anexo] art. 118 a)–c) (vigor 1900-01-01). Promotion eligibility within the career. -/
def art118Eligible (target current : COPCat) (r : Record) : Bool :=
  match target, current with
  | .assessorPrincipal, .assessor => mbOrBom r 0
  | .assessor, .principal => mbOrBom r 0
  | .principal, .primeira => bom3 r 0
  | .primeira, .segunda => bom3 r 0
  | _, _ => false

/-- Source: DRR 2/2007/A [anexo] art. 118 d) (vigor 1900-01-01). Entry at 2.ª classe: adequate licenciatura and stage passed with at least Bom (14 valores). -/
def art118EntryEligible (adequateDegree : Bool) (stageGrade : Nat) : Bool :=
  adequateDegree && decide (14 ≤ stageGrade)

/-- Source: DRR 2/2007/A [anexo] art. 118 d) (vigor 1900-01-01). Preference among eligible candidates for experience in labour, employment and vocational training. -/
def art118Preferred (aExp bExp : Bool) : Bool := aExp && !bExp

theorem art118_grade_13_excluded (d : Bool) : art118EntryEligible d 13 = false := by
  cases d <;> decide

/-! ## Art. 121 — técnico contabilista -/

/-- Source: DRR 2/2007/A [anexo] art. 121 n.º 1–2 (vigor 1900-01-01). Access to 1.ª classe from 2.ª classe: 3 years' effective service, at least Bom in each of the last three years, and an adequate training course. -/
def art121Eligible (effectiveYears : Nat) (lastThree : Classif × Classif × Classif) (course : Bool) : Bool :=
  let ok (c : Classif) := decide (2 ≤ c.rank)
  decide (3 ≤ effectiveYears) && ok lastThree.1 && ok lastThree.2.1 && ok lastThree.2.2 && course

/-- One Regular year in the last three blocks access, whatever the rest. -/
theorem art121_one_regular_blocks (y : Nat) (a b : Classif) (k : Bool) :
    art121Eligible y (.regular, a, b) k = false := by
  simp [art121Eligible, Classif.rank]

/-! ## Arts. 95–96 — Fundo Regional do Emprego -/

/-- Source: DRR 2/2007/A [anexo] art. 95 n.º 1 (vigor 1900-01-01). Board size: a president and two vogais. -/
def art95BoardSize : Nat := 1 + 2

/-- Source: DRR 2/2007/A [anexo] art. 95 n.º 4 (vigor 1900-01-01). Monthly gratification of a part-time vogal: 80 % of index 100 (cents, floored), nothing for holders of a dirigente or chefia post. -/
def art95Gratification (index100Value : Cents) (holdsDirigenteOrChefia : Bool) : Cents :=
  if holdsDirigenteOrChefia then 0 else index100Value * 80 / 100

/-- Source: DRR 2/2007/A [anexo] art. 96 n.º 2 (vigor 1900-01-01). Simple majority: more votes in favour than against. -/
def art96Passes (inFavour against : Nat) : Bool := decide (against < inFavour)

/-- Source: DRR 2/2007/A [anexo] art. 96 n.º 2 (vigor 1900-01-01). The board meets at least once in every week. -/
def art96WeekCompliant (meetingsInWeek : Nat) : Bool := decide (1 ≤ meetingsInWeek)

/-- On the three-member board, two votes always carry a deliberation. -/
theorem art96_two_of_three (f a : Nat) (h : f + a ≤ art95BoardSize) (h2 : 2 ≤ f) :
    art96Passes f a = true := by
  simp [art96Passes, art95BoardSize] at *; omega

/-! ## Art. 31 — CCCT -/

/-- Source: DRR 2/2007/A [anexo] art. 31 n.º 2 (vigor 1900-01-01). Members: the president, the 12 representatives of a)–l), one per accredited research unit seated in the Azores (m)). -/
def art31Members (researchUnits : Nat) : Nat := 1 + 12 + researchUnits

/-- Source: DRR 2/2007/A [anexo] art. 31 n.º 3 (vigor 1900-01-01). Invited experts and entities take part without vote. -/
def art31Votes (isMember : Bool) : Bool := isMember

/-- Source: DRR 2/2007/A [anexo] art. 31 n.º 4 (vigor 1900-01-01). Expenses (travel, lodging) paid at the bracket of staff above index 405, only to members outside the regional administration. -/
def art31ExpensesPaid (outsideRegionalAdmin : Bool) : Bool := outsideRegionalAdmin

/-- Source: DRR 2/2007/A [anexo] art. 31 n.º 5 (vigor 1900-01-01). Attendance fee: one daily allowance (above-index-405 bracket) per working day. -/
def art31AttendanceFee (dailyAllowanceAbove405 : Cents) (workingDays : Nat) : Cents :=
  dailyAllowanceAbove405 * workingDays

/-! ## Art. 2 [decreto] — transitional rules -/

/-- Publication date of the diploma (DR n.º 21/2007, Série I, 2007-01-30). -/
def publication : Date := ⟨2007, 1, 30⟩

/-- Source: DRR 2/2007/A [decreto] art. 2 n.º 10–12 (vigor 1900-01-01). Last day for the option of the reprography operators and cleaning auxiliaries: 30 days from publication. -/
def art2OptionDeadline : Date := publication.addDays 30

/-- Source: DRR 2/2007/A [decreto] art. 2 n.º 10–13 (vigor 1900-01-01). An option counts only if made by the deadline. -/
def art2OptionValid (optionDate : Date) : Bool := decide (optionDate ≤ art2OptionDeadline)

/-- Data used by the tie-break of art. 2 n.º 13. -/
structure Official where
  daysPublicService : Nat
  daysCareer : Nat
  daysDRE : Nat
  /-- birth date as days since epoch: smaller = older -/
  birth : Nat
  deriving Repr

/-- Source: DRR 2/2007/A [decreto] art. 2 n.º 13 a)–d) (vigor 1900-01-01). `a` is placed before `b`: more public-service time, then career time, then DRE time, then older. -/
def art2RanksBefore (a b : Official) : Bool :=
  if a.daysPublicService ≠ b.daysPublicService then a.daysPublicService > b.daysPublicService
  else if a.daysCareer ≠ b.daysCareer then a.daysCareer > b.daysCareer
  else if a.daysDRE ≠ b.daysDRE then a.daysDRE > b.daysDRE
  else a.birth < b.birth

/-- Source: DRR 2/2007/A [decreto] art. 2 n.º 14 (vigor 1900-01-01). Integration index: the equal index of the target career, else the nearest higher one. -/
def integrationIndex (current : Nat) (targetScale : List Nat) : Option Nat :=
  (targetScale.filter (fun i => current ≤ i)).foldl
    (fun acc i => match acc with | none => some i | some j => some (min i j)) none

/-- Source: DRR 2/2007/A [decreto] art. 2 n.º 18 (vigor 1900-01-01). Effect date of anexo I art. 7 n.º 4. -/
def art2_18EffectDate : Date := ⟨2005, 10, 1⟩

theorem art2_option_deadline : art2OptionDeadline = ⟨2007, 3, 1⟩ := by decide +kernel

theorem art2_18_retroactive : art2_18EffectDate < publication := by decide

/-- Public-service time dominates: any lead there beats any lead in the later criteria. -/
theorem art2_public_service_first (a b : Official) (h : a.daysPublicService > b.daysPublicService) :
    art2RanksBefore a b = true := by
  have hne : a.daysPublicService ≠ b.daysPublicService := by omega
  simp [art2RanksBefore, hne, h]

private theorem foldl_min_ge (c : Nat) (l : List Nat) (acc : Option Nat)
    (hacc : ∀ j, acc = some j → c ≤ j) (hl : ∀ i ∈ l, c ≤ i) :
    ∀ j, l.foldl (fun acc i => match acc with | none => some i | some j => some (min i j)) acc = some j →
      c ≤ j := by
  induction l generalizing acc with
  | nil => simpa using hacc
  | cons x xs ih =>
    intro j hj
    simp only [List.foldl] at hj
    apply ih _ _ (fun i hi => hl i (by simp [hi])) j hj
    intro k hk
    cases acc with
    | none => simp at hk; subst hk; exact hl x (by simp)
    | some m =>
      simp at hk; subst hk
      have := hl x (by simp); have := hacc m rfl; omega

/-- The integration never lowers the index. -/
theorem integrationIndex_ge (c : Nat) (s : List Nat) (j : Nat) (h : integrationIndex c s = some j) :
    c ≤ j :=
  foldl_min_ge c _ none (by simp) (fun i hi => by simp [List.mem_filter] at hi; exact hi.2) j h

example : integrationIndex 140 [128, 137, 149, 160] = some 149 := by decide
example : integrationIndex 137 [128, 137, 149, 160] = some 137 := by decide

end Law.Acts.DRR_2_2007_A.P007
