import Law.Common

/-!
# DL 139-B/2023 — recruitment of teachers for the Portuguese schools abroad (EPERP), batch 007

## Articles formalized (all, [corpo])
4 (internal / external competitions, three external priorities, temporary needs, fallback to
DL 32-A/2023 art. 40 n.º 9), 6 (jury composition, substitution order, 3-working-day certificate period),
7 (jury quorum = all members present, simple majority of members), 8 (selection criteria 30/30/40, final
score 0–100, phased application), 10 (5-working-day application window, documents, exemption except criminal
record), 11 (provisional lists, 5-day complaint, 15-day decision, definitive lists ordered by score),
12 (5-working-day hierarchical appeal, no suspensive effect), 13 (2-working-day acceptance, annulment and
extinction of the place), 14 (presentation on the 1st working day of September, justified remote
communication, documents within 5 working days, annulment), 16 (fixed-term contract: start, two-school-year
first contract, succession limit borrowed from DL 32-A/2023 art. 42 n.º 2, renewal requirements, substitution
contracts, opening of vacancies incl. dynamic binding of DL 32-A/2023 art. 43 n.º 1 with the n.º 11
restriction).

## Modelling choices and readings
* Working-day periods ("prazo de k dias úteis a contar do dia útil seguinte ao da publicitação") are modelled
  on an index of working days: `p` is the index of the last working day not after the triggering event; the
  first counted day is `p + 1` and the last is `p + k`. This is exact whatever the calendar (holidays abroad
  differ by school) and does not need a holiday list.
* Art. 14: the 1st working day of September is computed on the real calendar (Mon–Fri) minus a holiday
  predicate supplied by the user (EPERP follow local holidays).
* Art. 4 n.º 2 "preencham as condições previstas nos n.os 2 e 10 do artigo 16.º": read literally as cumulative
  (`JointReading.cumulative`) or as "either" (`alternative`). `priority_readings_differ` gives a candidate who
  meets only the dynamic-binding conditions (n.º 10) and is 1st priority under one reading, 2nd under the
  other. The text does not settle it; noted, not claimed as a finding.
* Art. 6 n.º 2 (substitution of the president by the 1st effective member) is modelled for the school jury;
  for the polo jury (n.º 3) it is not said whether the subdirector counts as "primeiro vogal efetivo"; we
  leave the polo substitution unmodelled.
* Art. 8 n.º 3: each criterion score is capped at its weight (30/30/40 points), so the final score is the plain
  sum (n.º 2). `final_le_100`, `phase1_le_60`.
* Art. 11 n.º 3-4: the start of the 15-working-day decision period is not stated (filing of the complaint or end
  of the complaint period); it is an input index.
* Art. 16 n.º 8: "mantém-se em vigor até à sua conclusão" read as extending the n.º 7 end date (max of both).
* Art. 16 n.º 2 borrows the limit "três anos ou duas renovações" (DL 32-A/2023 art. 42 n.º 2, read in the DB
  this session). Because n.º 1 makes the first contract last at least two school years, a single renewal of
  at least one school year already reaches three years: `limit_reached_after_one_renewal` — the "duas
  renovações" branch can never be the one that binds. Note, not a finding (it only makes a branch idle).
* Cited articles of DL 32-A/2023 (40, 42, 43) are marked revoked in the DB (vigor 2026-11-04); the replacing
  provisions were not read, so the text read in the DB is used as the content of the remissions.

## Notes (not findings)
* Art. 4 n.º 4 (service counted for the 2nd priority) lists a)–e); DL 32-A/2023 art. 43 n.º 2 adds f)
  (private schools with association contract). Different purposes; noted only.
* Art. 7 n.º 4 refers to "o diretor da EPERP" — consistent with art. 6 n.º 1.
* Art. 16 n.º 11 restricts the service counted for DL 32-A/2023 art. 43 n.º 1 b) to EPERP service with
  professional qualification and teaching component; the 1095-day total of a) still uses art. 43 n.º 2.

## Findings
None.

## Left out
Art. 6 n.º 5 a)-c), n.º 6, art. 7 n.º 2-3, art. 11 n.º 5, art. 16 n.º 6, 12-14 (competences, publicity,
models, remuneration by remission to DL 32-A/2023 art. 44, which was not read), the contents of the
interview (art. 9, outside this batch) and ECD art. 22 requirements (an input).
-/

namespace Law.Acts.DL_139_B_2023.P007

open Law

/-! ## Working-day index helpers -/

/-- Last working-day index of a period of `k` working days counted from the working day after index `p`. -/
def periodEnd (p k : Nat) : Nat := p + k

/-- Whether working-day index `t` lies inside the period of `k` working days after `p`. -/
def withinPeriod (p k t : Nat) : Bool := p + 1 ≤ t && t ≤ p + k

/-! ## Art. 4 — candidates and priorities -/

/-- Kinds of establishment where teaching service may have been rendered. -/
inductive Estab
  | mePublic | raPublic | higherPublic | otherMinistryProtocol | ptAbroad
  | privateAssociation | other
  deriving DecidableEq, Repr

/-- Source: DL 139-B/2023 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Establishments whose service counts for the
2nd external priority (a)–e)). -/
def countsForPriority2 : Estab → Bool
  | .mePublic | .raPublic | .higherPublic | .otherMinistryProtocol | .ptAbroad => true
  | _ => false

/-- Service days in the last six school years, counting only n.º 4 establishments. -/
def countedDays (svc : List (Estab × Nat)) : Nat :=
  (svc.filter (fun e => countsForPriority2 e.1)).foldr (fun e acc => e.2 + acc) 0

structure ExtCandidate where
  /-- qualificação profissional para o grupo de recrutamento -/
  profQualified : Bool
  /-- demais requisitos do artigo 22.º do ECD -/
  ecd22 : Bool
  /-- meets the conditions of art. 16 n.º 2 (succession limit reached) -/
  art16n2 : Bool
  /-- meets the conditions of art. 16 n.º 10 (dynamic binding) -/
  art16n10 : Bool
  /-- service in the last six school years, by establishment -/
  service : List (Estab × Nat)
  deriving Repr

inductive Priority | first | second | third
  deriving DecidableEq, Repr

/-- The two readings of "n.os 2 e 10 do artigo 16.º". -/
inductive JointReading | cumulative | alternative
  deriving DecidableEq, Repr

def art16Cond (r : JointReading) (c : ExtCandidate) : Bool :=
  match r with
  | .cumulative => c.art16n2 && c.art16n10
  | .alternative => c.art16n2 || c.art16n10

/-- Source: DL 139-B/2023 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Priority in the external competition:
1st = n.º 2 (art. 16 conditions), 2nd = n.º 3 (≥ 365 counted days), 3rd = n.º 5; `none` = not admissible. -/
def externalPriority (r : JointReading) (c : ExtCandidate) : Option Priority :=
  if !(c.profQualified && c.ecd22) then none
  else if art16Cond r c then some .first
  else if 365 ≤ countedDays c.service then some .second
  else some .third

/-- Source: DL 139-B/2023 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Internal competition: career teachers only. -/
def internalEligible (careerTeacher : Bool) : Bool := careerTeacher

/-- Source: DL 139-B/2023 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Temporary needs: qualified for teaching and
ECD art. 22 requirements at the opening date. -/
def temporaryEligible (qualifiedForTeaching ecd22 : Bool) : Bool := qualifiedForTeaching && ecd22

/-- Source: DL 32-A/2023 [decreto] art. 40 n.º 9 (vigor 2026-11-04). Score of a candidate with habilitação própria
(thousandths of a point): academic classification + 0,5 per complete school year. -/
def habPropriaScore (academicMilli completeYears : Nat) : Nat := academicMilli + 500 * completeYears

/-- Source: DL 139-B/2023 [corpo] art. 4 n.º 7 (vigor 1900-01-01). Only once no professionally qualified teacher
can be placed are habilitação-própria candidates selected (by `habPropriaScore`). -/
def mayUseHabPropria (qualifiedPlaceable : Bool) : Bool := !qualifiedPlaceable

theorem priority_readings_differ :
    let c : ExtCandidate := ⟨true, true, false, true, [(.ptAbroad, 400)]⟩
    externalPriority .alternative c = some .first ∧ externalPriority .cumulative c = some .second := by
  decide

/-- Service in a private school with association contract does not count for the 2nd priority. -/
theorem private_service_not_counted (d : Nat) :
    externalPriority .cumulative ⟨true, true, false, false, [(.privateAssociation, d)]⟩ = some .third := by
  simp [externalPriority, art16Cond, countedDays, countsForPriority2]

/-- Unqualified candidates are never admitted, whatever the reading. -/
theorem unqualified_none (r : JointReading) (c : ExtCandidate) (h : c.profQualified = false) :
    externalPriority r c = none := by
  simp [externalPriority, h]

/-- The cumulative reading never gives a better priority than the alternative one. -/
theorem cumulative_first_imp_alternative_first (c : ExtCandidate) :
    externalPriority .cumulative c = some .first → externalPriority .alternative c = some .first := by
  cases h1 : c.profQualified <;> cases h2 : c.ecd22 <;> cases h3 : c.art16n2 <;> cases h4 : c.art16n10 <;>
    simp [externalPriority, art16Cond, h1, h2, h3, h4] <;> split <;> simp

/-! ## Art. 6 / 7 — jury -/

inductive JuryKind | school | polo
  deriving DecidableEq, Repr

/-- Source: DL 139-B/2023 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Voting members: school = director + 2 vogais;
polo (n.º 3) = director + subdirector + 1 vogal. -/
def votingMembers : JuryKind → Nat
  | .school => 3
  | .polo => 3

/-- Source: DL 139-B/2023 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Substitute members: 2 (school), 1 (polo). -/
def substituteMembers : JuryKind → Nat
  | .school => 2
  | .polo => 1

inductive SchoolMember | director | vogal1 | vogal2 | suplente1 | suplente2
  deriving DecidableEq, Repr

/-- Source: DL 139-B/2023 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Who presides (school jury): the director, or
if absent the 1st effective vogal, whose own seat is then taken by the 1st substitute. -/
def actingPresident (directorAvailable : Bool) : SchoolMember :=
  if directorAvailable then .director else .vogal1

def vogal1SeatHolder (directorAvailable vogal1Available : Bool) : SchoolMember :=
  if directorAvailable && vogal1Available then .vogal1 else .suplente1

/-- Source: DL 139-B/2023 [corpo] art. 6 n.º 5 d) (vigor 1900-01-01). Certificates within 3 working days of the
request's entry (working-day index `req`). -/
def certificateDeadline (req : Nat) : Nat := periodEnd req 3

/-- Source: DL 139-B/2023 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Valid deliberation: all members present
and a simple majority of the members (not of those voting) in favour. -/
def deliberationPasses (k : JuryKind) (present votesFor : Nat) : Bool :=
  present == votingMembers k && 2 * votesFor > votingMembers k

/-- Two votes always suffice and one never does, in either jury. -/
theorem majority_is_two (k : JuryKind) :
    deliberationPasses k 3 2 = true ∧ deliberationPasses k 3 1 = false := by
  cases k <;> decide

/-- With any member absent the jury cannot deliberate, even unanimously among those present. -/
theorem absence_blocks (k : JuryKind) (p v : Nat) (h : p < votingMembers k) :
    deliberationPasses k p v = false := by
  simp [deliberationPasses]; intro h'; omega

/-! ## Art. 8 — selection criteria -/

structure Scores where
  formacao : Nat
  experiencia : Nat
  perfil : Nat
  deriving Repr

/-- Source: DL 139-B/2023 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Each criterion is capped at its weight
(n.º 1: 30 / 30 / 40 points). -/
def Scores.valid (s : Scores) : Prop := s.formacao ≤ 30 ∧ s.experiencia ≤ 30 ∧ s.perfil ≤ 40

/-- Source: DL 139-B/2023 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Final score = sum of criterion scores, 0–100. -/
def finalScore (s : Scores) : Nat := s.formacao + s.experiencia + s.perfil

/-- Source: DL 139-B/2023 [corpo] art. 8 n.º 6 a) (vigor 1900-01-01). First phase: criteria a) and b) only. -/
def phase1Score (s : Scores) : Nat := s.formacao + s.experiencia

theorem final_le_100 (s : Scores) (h : s.valid) : finalScore s ≤ 100 := by
  unfold Scores.valid at h; unfold finalScore; omega

/-- A candidate never interviewed (phase 2, n.º 6 b)) has at most 60 points. -/
theorem phase1_le_60 (s : Scores) (h : s.valid) : phase1Score s ≤ 60 := by
  unfold Scores.valid at h; unfold phase1Score; omega

/-! ## Art. 10 — application -/

/-- Source: DL 139-B/2023 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Applications within 5 working days from the
working day after the notice (index `pub`); documents by the same deadline (n.º 4). -/
def applicationInTime (pub t : Nat) : Bool := withinPeriod pub 5 t

/-- Source: DL 139-B/2023 [corpo] art. 10 n.º 3 (vigor 1900-01-01). A document must be uploaded unless archived
and valid in the personal file; the criminal record (or access authorisation) is never exempt. -/
def mustUpload (archivedValid isCriminalRecord : Bool) : Bool := isCriminalRecord || !archivedValid

/-! ## Art. 11 / 12 — lists, complaints and appeal -/

/-- Source: DL 139-B/2023 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Complaint against the provisional
exclusion list within 5 working days from the day after publication (index `pub`). -/
def complaintInTime (pub t : Nat) : Bool := withinPeriod pub 5 t

/-- Source: DL 139-B/2023 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Lists become definitive when the 15-working-day
decision period (started at index `start`, not fixed by the text) ends. -/
def definitiveAt (start : Nat) : Nat := periodEnd start 15

/-- Source: DL 139-B/2023 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Definitive list within a recruitment group:
decreasing order of final score. -/
def orderedDesc : List Nat → Prop
  | [] => True
  | [_] => True
  | a :: b :: t => b ≤ a ∧ orderedDesc (b :: t)

/-- Source: DL 139-B/2023 [corpo] art. 12 (vigor 1900-01-01). Hierarchical appeal within 5 working days from the
first working day after publication; it never suspends the list. -/
def appealInTime (pub t : Nat) : Bool := withinPeriod pub 5 t

/-- Source: DL 139-B/2023 [corpo] art. 12 (vigor 1900-01-01). Appeal has no suspensive effect. -/
def appealSuspends : Bool := false

/-! ## Art. 13 / 14 — acceptance and presentation -/

inductive Outcome | placed | annulled
  deriving DecidableEq, Repr

/-- Source: DL 139-B/2023 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Acceptance within 2 working days from the
working day after publication of the definitive placement lists (index `pub`); otherwise (n.º 2) the placement
is annulled and the place extinguished for that competition. -/
def acceptanceOutcome (pub : Nat) (acceptedAt : Option Nat) : Outcome :=
  match acceptedAt with
  | some t => if withinPeriod pub 2 t then .placed else .annulled
  | none => .annulled

/-- Source: DL 139-B/2023 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The place is extinguished exactly when the
placement is annulled for non-acceptance. -/
def placeExtinguished (pub : Nat) (acceptedAt : Option Nat) : Bool :=
  acceptanceOutcome pub acceptedAt == .annulled

/-- Monday–Friday and not a (local) holiday. -/
def isWorkingDay (holiday : Date → Bool) (d : Date) : Bool := d.weekday < 5 && !holiday d

/-- First working day of September of year `y` (searching days 1–30; `none` if none exists). -/
def firstWorkingDaySept (holiday : Date → Bool) (y : Nat) : Option Date :=
  ((List.range 30).map (fun i => (⟨y, 9, i + 1⟩ : Date))).find? (isWorkingDay holiday)

inductive AbsenceReason | ferias | parentalidade | doenca | otherLegal | none
  deriving DecidableEq, Repr

/-- Source: DL 139-B/2023 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Duty of presentation met: presented on the
1st working day of September (index `d1`, n.º 1), or a legal reason prevented it, the EPERP was told on that day
and the justification arrived by the 5th following working day; otherwise annulment (n.º 3). -/
def presentationOutcome (d1 : Nat) (presented : Bool) (reason : AbsenceReason) (communicatedAt : Option Nat)
    (docAt : Option Nat) : Outcome :=
  if presented then .placed
  else if reason != .none && communicatedAt == some d1 &&
      (match docAt with | some t => t ≤ periodEnd d1 5 | none => false) then .placed
  else .annulled

/-- With no holidays, the presentation day is one of 1–3 September. -/
theorem sept_first_le_3 (y : Nat) (h : y ∈ [2025, 2026, 2027, 2028, 2029, 2030, 2031]) :
    ∃ d, firstWorkingDaySept (fun _ => false) y = some d ∧ d.d ≤ 3 := by
  simp at h; rcases h with h | h | h | h | h | h | h <;> subst h <;> exact ⟨_, rfl, by decide⟩

/-! ## Art. 16 — fixed-term contract -/

/-- Source: DL 139-B/2023 [corpo] art. 16 n.º 1 (vigor 2025-05-13). Effects from the working day after acceptance;
the first contract lasts at least two school years. -/
def contractStart (acceptance : Nat) : Nat := acceptance + 1

def firstContractMinYears : Nat := 2

/-- Source: DL 32-A/2023 [decreto] art. 42 n.º 2 (vigor 2026-11-04). Succession limit: three years or two
renewals. -/
def successionLimitReached (years renewals : Nat) : Bool := 3 ≤ years || 2 ≤ renewals

/-- Source: DL 139-B/2023 [corpo] art. 16 n.º 9 (vigor 2025-05-13). Reaching the n.º 2 limit with the same EPERP
opens a vacancy in that EPERP's staff. -/
def opensVacancyBySuccession (years renewals : Nat) : Bool := successionLimitReached years renewals

/-- Source: DL 139-B/2023 [corpo] art. 16 n.º 4 (vigor 2025-05-13). Renewal (annual full timetable) requires,
cumulatively, persistence of the need in the same group, appraisal ≥ Bom and express agreement; in writing (n.º 5). -/
def mayRenew (needPersists evalAtLeastBom agreement written : Bool) : Bool :=
  needPersists && evalAtLeastBom && agreement && written

/-- Years served after a first contract of `first` years and renewals of the given lengths. -/
def yearsServed (first : Nat) (renewals : List Nat) : Nat := first + renewals.foldr (· + ·) 0

/-- Under n.º 1 (first contract ≥ 2 school years) any single renewal of ≥ 1 school year reaches the
three-year limit: the "duas renovações" branch of the borrowed limit never binds first. -/
theorem limit_reached_after_one_renewal (first r : Nat) (h1 : firstContractMinYears ≤ first) (h2 : 1 ≤ r) :
    successionLimitReached (yearsServed first [r]) 1 = true := by
  simp [successionLimitReached, yearsServed, firstContractMinYears] at *; omega

/-- Source: DL 139-B/2023 [corpo] art. 16 n.º 7 (vigor 2025-05-13). End of a substitution contract: until the
need ends, or the 3rd working day from the day after the substituted teacher's return (index `ret`); if the return
falls in the assessment period, until that work ends (n.º 8). -/
def substitutionEnd (needEnd : Nat) (ret : Option Nat) (assessmentEnd : Option Nat) : Nat :=
  match ret with
  | none => needEnd
  | some r =>
    let e := min needEnd (periodEnd r 3)
    match assessmentEnd with
    | some a => max e a
    | none => e

/-- Source: DL 32-A/2023 [decreto] art. 43 n.º 1 (vigor 2026-11-04). Dynamic-binding conditions: ≥ 1095 days of
service for competition purposes, and contracts in both previous school years with ≥ 180 days in each, or
≥ 365 days in total with ≥ 120 in each. -/
def dynamicBinding (totalDays : Nat) (contractsBothYears : Bool) (y1 y2 : Nat) : Bool :=
  1095 ≤ totalDays && contractsBothYears &&
    ((180 ≤ y1 && 180 ≤ y2) || (365 ≤ y1 + y2 && 120 ≤ y1 && 120 ≤ y2))

/-- Source: DL 139-B/2023 [corpo] art. 16 n.º 10 (vigor 2025-05-13). Vacancy in the EPERP where the teacher
teaches on 31 December; for the yearly days (art. 43 n.º 1 b)) only EPERP service with professional
qualification and teaching component counts (n.º 11). -/
def opensVacancyByBinding (totalDays : Nat) (contractsBothYears : Bool) (eperpQualTeachY1 eperpQualTeachY2 : Nat) :
    Bool :=
  dynamicBinding totalDays contractsBothYears eperpQualTeachY1 eperpQualTeachY2

/-- The two alternatives of art. 43 n.º 1 b) overlap only partially: (180,180) meets i) only,
(245,120) meets ii) only. -/
theorem binding_alternatives_independent :
    dynamicBinding 1095 true 180 180 = true ∧ dynamicBinding 1095 true 245 120 = true ∧
    dynamicBinding 1095 true 100 300 = false := by decide

end Law.Acts.DL_139_B_2023.P007
