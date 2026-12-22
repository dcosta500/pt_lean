import Law.Common

/-!
# Decreto Legislativo Regional n.º 28/2016/M (Madeira, teacher recruitment and mobility) — batch 007

## Articles formalized
Context `decreto`: 5, 7, 11, 13, 16, 17, 18, 19, 27, 28, 30, 34, 36, 38, 42, 43, 44, 46, 48,
51, 52. Nothing triaged (`results/triage/DLR_28_2016_M_007.jsonl` is empty).

## Modelling choices and readings
* Working-day periods ("no prazo de cinco dias úteis") are encoded on a working-day ordinal: `k` is the number of the
  working day on which an act is done, counting the first working day after the trigger as 1 ("a contar do dia
  imediato"). An act is on time when `k ≤ limit`. The calendar of working days is left to the caller.
* Hour periods ("48 horas", "72 horas") are kept in hours, as the statute states them. Art. 18 n.º 2 itself equates
  48 hours with "os dois primeiros dias úteis", so that acceptance period is encoded as 2 working days.
* "Pelo menos oito horas de componente letiva" (arts. 5, 27, 30, 34, 36, 43) and "não inferior a oito horas" (art. 51)
  are the same threshold `8 ≤ hours`; "lacking" is `hours < 8` (`lacksTeachingLoad`).
* Graduations and classifications are in thousandths of a point (`Nat`), assuming the certificate has at most three
  decimals. "Arredondamento às milésimas" is read as round half up (the statute does not say how ties go).
* Art. 7 n.º 6: "31 de agosto imediatamente anterior à data de abertura" is the last 31 August strictly before the
  opening date (`cutoffImmediatelyPreceding`); "31 de agosto do ano imediatamente anterior" (art. 7 n.º 6 c), art. 11
  n.º 1 b) i), art. 52 n.º 4 b) i)) is 31 August of the previous calendar year (`cutoffPreviousYear`).
* Art. 13: the priority class of article 10 (not in this batch) is an input; lower is better. N.º 2 ("terão
  prioridade", "sem prejuízo do disposto nos n.os 1 e 4") is read as a preference above graduation inside the priority
  class (`keyReadingA`); the alternative reading where it acts only between equal graduations (`keyReadingB`) is also
  encoded, and `readings_differ` gives a case where they disagree. Which lists fall under n.º 2 (those of article 10
  n.º 3 and article 40 n.os 5 and 6) is an input flag.
* Art. 13 n.º 3: "número de anos em falta" = 4 minus the complete years served (input).
* Art. 28 n.º 2 b): with too few volunteers, all volunteers are indicated and the rest are the lowest-graded
  non-volunteers (reading; literally "os candidatos são indicados por ordem crescente da graduação"). The rule is
  encoded as a check on a proposed selection, which needs no sorting.
* Art. 46 n.os 7 to 9 and 12: day indices are plain `Nat` day numbers; the 3rd working day after the return is an
  input. N.º 8 "mantém-se em vigor até à sua respetiva conclusão" replaces the n.º 7 end by the end of the evaluation
  work (n.º 7 is "sem prejuízo do disposto nos números seguintes").
* Art. 48: the euro value of each index is not in this act (scale in the annex to the Estatuto) and is a parameter;
  monthly pay is truncated to the cent. "Ano de serviço completo" = service days / 365. The non-professional table
  (n.º 6, annex to the decree) is not in this batch: `contractIndex` returns `none` for those teachers.
* Art. 52 n.º 2: "(3CP + 2C) / 5 … arredondado à milésima mais próxima", round half up.

## Findings
* Service-time cutoff (depends on the reading and on the opening date): the head of art. 7 n.º 6
  counts service up to «31 de agosto imediatamente anterior à data de abertura do concurso», and
  art. 52 n.º 3 up to «31 de agosto imediatamente anterior ao concurso»; art. 7 n.º 6 c), art. 11
  n.º 1 b) i) and art. 52 n.º 4 b) i) up to 31 August «do ano imediatamente anterior». If that
  «ano» is the calendar year, in a contest opened between 1 September and 31 December the first
  cutoff is 31 August of the same year and the second is that of the previous year
  (`cutoffs_differ_autumn`), so an art. 52 n.º 3 candidate has up to one more year of service
  counted than an art. 11 candidate in the same ranking. If it is the previous school year, or if
  the contest opens from January to August (`cutoffs_agree_before_september`), the two dates
  coincide and the defect disappears. The act does not fix the opening date. `cutoffPreviousYear`
  encodes the calendar year; no definition encodes the school year.

## Notes (not findings)
* Art. 46 n.º 1 (minimum 30 days) vs n.º 7 (a substitution contract lasts "pelo tempo necessário"): an early return
  gives a substitution shorter than 30 days (`substitution_can_be_shorter_than_minimum`). Usually read as the minimum
  applying to the contract as offered, with early return as caducity; recorded as a note.
* Art. 46 n.º 8, read literally, can end a contract earlier than n.º 7 alone (`n8_can_shorten`) when the substituted
  teacher returns in the last two working days of the evaluation work.
* Art. 48 n.º 2: the training requirement grows with service years, so eligibility for index 188 is not monotone in
  service days (`index188_not_monotone`); whether index 188 is kept once reached is not said.
* Art. 18 n.º 2 / art. 19 n.º 2: for "restantes concursos" the 72-hour presentation period (from placement) can expire
  before the 2-working-day acceptance period over a weekend; not modelled with a calendar.

## Left out
Art. 5 n.º 11, art. 7 n.os 1 to 5, art. 16 n.º 3, art. 17 n.os 2 and 3, art. 28 n.os 3 to 5 and 7, art. 34 n.º 4,
art. 36 n.os 2 to 4, art. 42 n.º 1, art. 43 n.os 7 and 8, art. 44 n.os 6 and 7, art. 46 n.os 6, 10 and 11, art. 48
n.º 4 and the art. 5 n.º 9 paying-school rule ("em regra"): content of forms, competence, publicity, or references
with no decidable condition.
-/

namespace Law.Acts.DLR_28_2016_M.P007

open Law

/-! ## Shared helpers -/

/-- A working-day period: an act on working-day ordinal `k` (first working day after the trigger = 1) is on time. -/
def onTimeWD (limit k : Nat) : Bool := k ≤ limit

/-- Fewer than eight hours of teaching load in the teacher's recruitment group ("não seja possível atribuir, pelo
menos, oito horas"). -/
def lacksTeachingLoad (hours : Nat) : Bool := hours < 8

/-- Every load is either lacking (< 8 h) or sufficient (≥ 8 h), never both: the threshold used across the act has
no gap or overlap at exactly eight hours. -/
theorem teachingLoad_partition (h : Nat) : (lacksTeachingLoad h = true) ↔ ¬ (8 ≤ h) := by
  simp [lacksTeachingLoad]

/-- Round half up of `n / 365`, in the same unit as `n`. -/
def roundDiv365 (n : Nat) : Nat := (2 * n + 365) / 730

/-! ## Art. 5 — Contests and their sequence -/

/-- The contests of the act. -/
inductive Contest
  | ausenciaServico | interno | externo
  | afetacao | mobilidadeInterna | contratacaoInicial | reservaRecrutamento | ofertaPublica
  deriving DecidableEq, Repr

/-- Source: DLR 28/2016/M [decreto] art. 5 n.º 1 (vigor 2026-04-30). Contests that fill permanent needs. -/
def permanentContest : Contest → Bool
  | .ausenciaServico | .interno | .externo => true
  | _ => false

/-- Source: DLR 28/2016/M [decreto] art. 5 n.º 5 (vigor 2026-04-30). Position in the sequential order for temporary
needs (afetação, mobilidade interna, contratação inicial, reserva de recrutamento, oferta pública). -/
def temporaryRank : Contest → Option Nat
  | .afetacao => some 1
  | .mobilidadeInterna => some 2
  | .contratacaoInicial => some 3
  | .reservaRecrutamento => some 4
  | .ofertaPublica => some 5
  | _ => none

/-- Permanent and temporary contests are disjoint, and every contest is one of the two. -/
theorem permanent_xor_temporary (c : Contest) : permanentContest c = true ↔ temporaryRank c = none := by
  cases c <;> simp [permanentContest, temporaryRank]

/-- Source: DLR 28/2016/M [decreto] art. 5 n.º 2 (vigor 2026-04-30). Internal contest: QE/QZP teachers who want
another quadro in the same group or another group. -/
def internoEligible (inQuadro wantsOtherQuadroSameGroup wantsOtherGroup : Bool) : Bool :=
  inQuadro && (wantsOtherQuadroSameGroup || wantsOtherGroup)

/-- Source: DLR 28/2016/M [decreto] art. 5 n.º 3 (vigor 2026-04-30). External contest: professionally qualified
teachers who want to enter the career. -/
def externoEligible (professional inCareer : Bool) : Bool := professional && !inCareer

/-- The internal and external contests have disjoint targets. -/
theorem interno_externo_disjoint (q a b p : Bool) :
    ¬ (internoEligible q a b = true ∧ externoEligible p q = true) := by
  cases q <;> cases a <;> cases b <;> cases p <;> simp [internoEligible, externoEligible]

/-- Source: DLR 28/2016/M [decreto] art. 5 n.º 4 (vigor 2026-04-30). Target of the contest for lack of service: QE
teachers lacking 8 hours or who lost their load; the contest is opened only when justified. -/
def ausenciaServicoEligible (inQuadroEscola : Bool) (hours : Nat) (lostLoad : Bool) : Bool :=
  inQuadroEscola && (lacksTeachingLoad hours || lostLoad)

/-- Source: DLR 28/2016/M [decreto] art. 5 n.º 7 (vigor 2026-04-30). Internal mobility: QE teachers lacking 8 hours
or wishing to teach temporarily in another school. -/
def mobilidadeEligible (inQuadroEscola : Bool) (hours : Nat) (wantsOtherSchool : Bool) : Bool :=
  inQuadroEscola && (lacksTeachingLoad hours || wantsOtherSchool)

/-- Level of teaching for the split-schedule rule. -/
inductive Level | specialEdOrFirstCycle | other
  deriving DecidableEq, Repr

/-- Source: DLR 28/2016/M [decreto] art. 5 n.º 9 e n.º 10 (vigor 2026-04-30). Completing a schedule in more than
one school: for special education and 1st cycle when necessary; for other levels only in exceptional, reasoned
cases, and with the teacher's consent when the teacher is in a quadro de escola. -/
def splitScheduleAllowed (lvl : Level) (necessary exceptionalReasoned inQuadroEscola consent : Bool) : Bool :=
  match lvl with
  | .specialEdOrFirstCycle => necessary
  | .other => necessary && exceptionalReasoned && (!inQuadroEscola || consent)

/-! ## Art. 7 — Application; service-time cutoff -/

/-- Source: DLR 28/2016/M [decreto] art. 7 n.º 6 (vigor 1900-01-01). Service time counts up to the last 31 August
strictly before the opening date of the contest. -/
def cutoffImmediatelyPreceding (opening : Date) : Date :=
  if 9 ≤ opening.m then ⟨opening.y, 8, 31⟩ else ⟨opening.y - 1, 8, 31⟩

/-- Source: DLR 28/2016/M [decreto] art. 7 n.º 6 c) (vigor 1900-01-01). Declarations cover service up to 31 August
of the calendar year before the opening. -/
def cutoffPreviousYear (opening : Date) : Date := ⟨opening.y - 1, 8, 31⟩

/-- The two cutoffs coincide for openings from January to August. -/
theorem cutoffs_agree_before_september (o : Date) (h : o.m < 9) :
    cutoffImmediatelyPreceding o = cutoffPreviousYear o := by
  simp [cutoffImmediatelyPreceding, cutoffPreviousYear]; omega

/-- Finding (depends on the reading): for an opening from September on (and a year ≥ 1), the general
cutoff is one year later than the «ano imediatamente anterior» cutoff, if that «ano» is the calendar
year. If it is the school year, the two coincide. -/
theorem cutoffs_differ_autumn (o : Date) (h : 9 ≤ o.m) (hy : 1 ≤ o.y) :
    cutoffPreviousYear o < cutoffImmediatelyPreceding o ∧
    (cutoffImmediatelyPreceding o).y = (cutoffPreviousYear o).y + 1 := by
  simp only [cutoffImmediatelyPreceding, cutoffPreviousYear, if_pos h]
  refine ⟨?_, show o.y = o.y - 1 + 1 by omega⟩
  show (Date.key _) < Date.key _
  simp only [Date.key]; omega

/-- Outcome of an external-contest application. -/
inductive ExternalStatus | valid | nullKeepsSecondPriorityAndContracting
  deriving DecidableEq, Repr

/-- Source: DLR 28/2016/M [decreto] art. 7 n.º 7 e n.º 8 (vigor 1900-01-01). A candidate who is completing the
three-year limit has time counted to 31 August of that year; if the limit is not completed, the external
application is null but stays for the 2nd priority of the external contest and for contracting. -/
def externalStatus (completingLimit completedBy31August : Bool) : ExternalStatus :=
  if completingLimit && !completedBy31August then .nullKeepsSecondPriorityAndContracting else .valid

/-- Source: DLR 28/2016/M [decreto] art. 7 n.º 9 (vigor 1900-01-01). Lack of the required qualification makes the
placement and the resulting employment null. -/
def placementValid (hasQualification : Bool) : Bool := hasQualification

/-! ## Art. 11 — Graduation -/

/-- Source: DLR 28/2016/M [decreto] art. 11 n.º 1 b) (vigor 1900-01-01). Time component in thousandths: (days after
qualification + 0,5 × days before) / 365, rounded to the thousandth. -/
def timeComponent (daysAfter daysBefore : Nat) : Nat :=
  roundDiv365 (daysAfter * 1000 + daysBefore * 500)

/-- Source: DLR 28/2016/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Graduation = professional classification
(thousandths) + time component. N.º 4: for special education the classification is that of the specialised course. -/
def graduation (cpMilli daysAfter daysBefore : Nat) : Nat :=
  cpMilli + timeComponent daysAfter daysBefore

/-- Source: DLR 28/2016/M [decreto] art. 11 n.º 1 b) i) (vigor 1900-01-01). Window of post-qualification days:
from 1 September of the qualification year to 31 August of the year before the opening. -/
def art11Window (qualificationYear : Nat) (opening : Date) : Date × Date :=
  (⟨qualificationYear, 9, 1⟩, cutoffPreviousYear opening)

/-- Source: DLR 28/2016/M [decreto] art. 11 n.º 3 (vigor 1900-01-01). Fixed-term service counts even without the
minimum time for performance evaluation. -/
def serviceCounts (asTeacherOrEquivalent : Bool) (_meetsEvaluationMinimum : Bool) : Bool := asTeacherOrEquivalent

/-- A full year (365 days) after qualification adds exactly one point. -/
theorem year_after_is_one_point : timeComponent 365 0 = 1000 := by decide

/-- One day after qualification is worth exactly two days before it. -/
theorem after_day_worth_two_before (a b : Nat) : timeComponent a (b + 2) = timeComponent (a + 1) b := by
  unfold timeComponent
  rw [show a * 1000 + (b + 2) * 500 = (a + 1) * 1000 + b * 500 by omega]

/-- More service never lowers the graduation. -/
theorem graduation_mono (cp a a' b b' : Nat) (ha : a ≤ a') (hb : b ≤ b') :
    graduation cp a b ≤ graduation cp a' b' := by
  unfold graduation timeComponent roundDiv365
  have : (2 * (a * 1000 + b * 500) + 365) ≤ (2 * (a' * 1000 + b' * 500) + 365) := by
    have := Nat.mul_le_mul_right 1000 ha; have := Nat.mul_le_mul_right 500 hb; omega
  have := Nat.div_le_div_right (c := 730) this
  omega

/-! ## Art. 13 — Ordering of candidates -/

/-- Source: DLR 28/2016/M [decreto] art. 13 n.º 2 (vigor 2026-04-30). Regional link: Region scholarship holder for at
least one year of the course, specialised special-education course in the Region, at least 90 days of service in a
Madeira school in the contest year, or a professional internship in a Madeira school. -/
def regionalLink (scholarship specialEdCourse : Bool) (daysInRegionThisYear : Nat) (internship : Bool) : Bool :=
  scholarship || specialEdCourse || 90 ≤ daysInRegionThisYear || internship

/-- Source: DLR 28/2016/M [decreto] art. 13 n.º 2 (vigor 2026-04-30). The regional preference applies to the lists it
names, given a regional link, and in the article 10 n.º 3 situation only if the candidate accepts at least four
years of provision. -/
def regionalPreference (listInScope isArt10n3Situation accepts4Years link : Bool) : Bool :=
  listInScope && link && (!isArt10n3Situation || accepts4Years)

/-- Source: DLR 28/2016/M [decreto] art. 13 n.º 3 (vigor 2026-04-30). Indemnity for not completing the four years:
monthly base pay × missing years. -/
def earlyLeaveIndemnity (monthlyBase : Cents) (completeYearsServed : Nat) : Cents :=
  monthlyBase * ((4 - completeYearsServed : Nat) : Int)

theorem indemnity_zero_after_four (m : Cents) (y : Nat) (h : 4 ≤ y) : earlyLeaveIndemnity m y = 0 := by
  simp [earlyLeaveIndemnity, Nat.sub_eq_zero_of_le h]

theorem indemnity_le_four_months (m : Cents) (hm : 0 ≤ m) (y : Nat) : earlyLeaveIndemnity m y ≤ 4 * m := by
  unfold earlyLeaveIndemnity
  have : ((4 - y : Nat) : Int) ≤ 4 := by omega
  have := Int.mul_le_mul_of_nonneg_left this hm
  rw [Int.mul_comm 4 m]; exact this

/-- A candidate as seen by the ordering. -/
structure Candidate where
  priority : Nat        -- article 10 class, 1 = first
  regional : Bool       -- `regionalPreference` holds
  grad : Nat            -- thousandths
  cp : Nat              -- professional classification, thousandths
  daysAfter : Nat       -- service after professionalisation
  daysBefore : Nat      -- service before professionalisation
  birth : Date
  number : Nat          -- application number
  deriving Repr

/-- Lexicographic "strictly smaller" on integer keys. -/
def lexLt : List Int → List Int → Bool
  | [], _ => false
  | _ :: _, [] => false
  | a :: as, b :: bs => a < b || (a == b && lexLt as bs)

/-- Source: DLR 28/2016/M [decreto] art. 13 n.º 1 e n.º 4 (vigor 2026-04-30). Ordering key (smaller first): priority
class, regional preference, graduation descending, then tie-breaks: higher classification, more service after and
before professionalisation, older, lower application number. -/
def keyReadingA (c : Candidate) : List Int :=
  [c.priority, if c.regional then 0 else 1, -(c.grad : Int), -(c.cp : Int), -(c.daysAfter : Int),
   -(c.daysBefore : Int), c.birth.key, c.number]

/-- Alternative reading of n.º 2: the regional preference only separates equal graduations. -/
def keyReadingB (c : Candidate) : List Int :=
  [c.priority, -(c.grad : Int), if c.regional then 0 else 1, -(c.cp : Int), -(c.daysAfter : Int),
   -(c.daysBefore : Int), c.birth.key, c.number]

def precedes (a b : Candidate) : Bool := lexLt (keyReadingA a) (keyReadingA b)

theorem lexLt_total : ∀ (xs ys : List Int), xs.length = ys.length →
    lexLt xs ys = true ∨ lexLt ys xs = true ∨ xs = ys
  | [], [], _ => by simp
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | a :: as, b :: bs, h => by
    have ih := lexLt_total as bs (by simpa using h)
    simp only [lexLt, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.cons.injEq]
    rcases Int.lt_trichotomy a b with hab | hab | hab
    · exact Or.inl (Or.inl hab)
    · subst hab; rcases ih with h1 | h1 | h1
      · exact Or.inl (Or.inr ⟨rfl, h1⟩)
      · exact Or.inr (Or.inl (Or.inr ⟨rfl, h1⟩))
      · exact Or.inr (Or.inr ⟨rfl, h1⟩)
    · exact Or.inr (Or.inl (Or.inl hab))

/-- The last tie-break (application number) makes the order total: two candidates with different numbers are
always ordered one way or the other. -/
theorem order_total (a b : Candidate) (h : a.number ≠ b.number) : precedes a b = true ∨ precedes b a = true := by
  rcases lexLt_total (keyReadingA a) (keyReadingA b) (by simp [keyReadingA]) with h1 | h1 | h1
  · exact Or.inl h1
  · exact Or.inr h1
  · simp [keyReadingA] at h1; omega

/-- The two readings of n.º 2 disagree: a regional candidate with a lower graduation goes first under reading A only. -/
theorem readings_differ :
    let r : Candidate := ⟨1, true, 15000, 14000, 100, 0, ⟨1990, 1, 1⟩, 2⟩
    let n : Candidate := ⟨1, false, 16000, 14000, 100, 0, ⟨1990, 1, 1⟩, 1⟩
    lexLt (keyReadingA r) (keyReadingA n) = true ∧ lexLt (keyReadingB n) (keyReadingB r) = true := by
  decide

/-! ## Art. 16 and 17 — Lists, complaints, appeals, withdrawals -/

/-- Source: DLR 28/2016/M [decreto] art. 16 n.º 2 (vigor 1900-01-01). Complaint against the provisional lists: five
working days from the day after publication. -/
def complaintOnTime (k : Nat) : Bool := onTimeWD 5 k

/-- Source: DLR 28/2016/M [decreto] art. 16 n.º 5 (vigor 1900-01-01). Notice of rejection within 30 working days of
the end of the complaint period (ordinal counted from the day after publication). -/
def rejectionNoticeOnTime (k : Nat) : Bool := onTimeWD (5 + 30) k

/-- Source: DLR 28/2016/M [decreto] art. 16 n.º 4 e n.º 6 (vigor 1900-01-01). Partial or total withdrawal is allowed
until the end of the complaint period; preferences cannot be changed; no complaint means acceptance. -/
def partialWithdrawalAllowed (k : Nat) : Bool := onTimeWD 5 k

def preferencesChangeAllowed (_k : Nat) : Bool := false

def acceptedListData (complained : Bool) : Bool := !complained

/-- Source: DLR 28/2016/M [decreto] art. 17 n.º 1 (vigor 2026-04-30). The provisional lists become definitive once
the 30-working-day notice period has run out. -/
def listsDefinitive (k : Nat) : Bool := 5 + 30 < k

/-- Source: DLR 28/2016/M [decreto] art. 17 n.º 4 (vigor 2026-04-30). Hierarchical appeal against the definitive
lists: five working days, no suspensive effect. -/
def definitiveListAppealOnTime (k : Nat) : Bool := onTimeWD 5 k

def definitiveListAppealSuspends : Bool := false

/-- Source: DLR 28/2016/M [decreto] art. 17 n.º 5 (vigor 2026-04-30). Total withdrawal is allowed until the placement
lists are published. -/
def totalWithdrawalAllowed (placementListsPublished : Bool) : Bool := !placementListsPublished

/-- The lists cannot become definitive while a rejection notice may still be given on time. -/
theorem definitive_after_notice (k : Nat) : listsDefinitive k = true → rejectionNoticeOnTime k = false := by
  simp [listsDefinitive, rejectionNoticeOnTime, onTimeWD]

/-- After the complaint period only total withdrawal remains possible. -/
theorem only_total_after_complaints (k : Nat) (h : 5 < k) : partialWithdrawalAllowed k = false := by
  simp [partialWithdrawalAllowed, onTimeWD]; omega

/-! ## Art. 18 and 19 — Acceptance and presentation -/

/-- Source: DLR 28/2016/M [decreto] art. 18 n.º 1 e n.º 2 (vigor 2021-05-15). Acceptance period in working days:
five for the internal and external contests (and the lack-of-service contest, which follows the internal one), two
("48 horas") for the others, one for the recruitment reserve and public offer (article 43 n.º 10). -/
def acceptanceWorkingDays : Contest → Nat
  | .interno | .externo | .ausenciaServico => 5
  | .reservaRecrutamento | .ofertaPublica => 1
  | _ => 2

/-- When the presentation is due. -/
inductive PresentationDue
  | firstWorkingDayOfSeptember
  | hoursAfterPlacement (h : Nat)
  | hoursAfterAcceptance (h : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 28/2016/M [decreto] art. 19 n.º 1 e n.º 2 (vigor 2026-04-30). Presentation: 1st working day of
September for internal, external, affectation and internal mobility; 72 hours after placement for the others; for
the reserve and public offer 24 hours after acceptance (residents of Madeira) or 72 hours (non-residents). -/
def presentationDue (c : Contest) (residentInMadeira : Bool) : PresentationDue :=
  match c with
  | .interno | .externo | .ausenciaServico | .afetacao | .mobilidadeInterna => .firstWorkingDayOfSeptember
  | .reservaRecrutamento | .ofertaPublica => .hoursAfterAcceptance (if residentInMadeira then 24 else 72)
  | .contratacaoInicial => .hoursAfterPlacement 72

/-- Source: DLR 28/2016/M [decreto] art. 19 n.º 3 (vigor 2026-04-30). When presentation cannot be in person for
holidays, parenthood, illness or another legal reason: communicate on the 1st working day of September and deliver
the proof within five working days. -/
def remotePresentationOk (communicatedOnFirstWorkingDay : Bool) (proofOrdinal : Nat) : Bool :=
  communicatedOnFirstWorkingDay && onTimeWD 5 proofOrdinal

/-- Source: DLR 28/2016/M [decreto] art. 19 n.º 4 (vigor 2026-04-30). QZP teachers awaiting placement present
themselves on the 1st working day of September at the last school where they worked. -/
def awaitingQzpPresentation : PresentationDue := .firstWorkingDayOfSeptember

/-- The permanent contests give the longest acceptance period. -/
theorem acceptance_longest_permanent (c : Contest) : acceptanceWorkingDays c ≤ 5 := by
  cases c <;> decide

/-! ## Art. 27 and 28 — Contest for lack of service -/

/-- Source: DLR 28/2016/M [decreto] art. 27 n.º 1 e n.º 2 (vigor 2026-04-30). The lack-of-service contest is for QE
teachers lacking 8 hours or who lost their load, and takes place before the internal contest when that one is held. -/
def ausenciaScheduleOk (ausencia : Date) (interno : Option Date) : Bool :=
  match interno with
  | none => true
  | some i => decide (ausencia < i)

/-- A teacher in the lack-of-service procedure. -/
structure Teacher where
  grad : Nat
  volunteer : Bool
  selected : Bool
  deriving Repr

/-- Source: DLR 28/2016/M [decreto] art. 28 n.º 2 (vigor 1900-01-01). A selection of `need` teachers is valid when:
with more volunteers than needed, only volunteers, highest-graded first; otherwise all volunteers plus the
lowest-graded non-volunteers. -/
def validSelection (need : Nat) (ts : List Teacher) : Bool :=
  let vols := ts.filter (·.volunteer)
  let sel := ts.filter (·.selected)
  sel.length == min need ts.length &&
  if need < vols.length then
    sel.all (·.volunteer) && sel.all (fun s => vols.all (fun v => v.selected || v.grad ≤ s.grad))
  else
    vols.all (·.selected) &&
      (sel.filter (fun s => !s.volunteer)).all (fun s => ts.all (fun u => u.selected || s.grad ≤ u.grad))

/-- With volunteers in excess the best-graded volunteer goes; without enough, the worst-graded non-volunteer goes. -/
theorem selection_examples :
    validSelection 1 [⟨10, true, false⟩, ⟨20, true, true⟩, ⟨5, false, false⟩] = true ∧
    validSelection 1 [⟨10, true, true⟩, ⟨20, true, false⟩, ⟨5, false, false⟩] = false ∧
    validSelection 2 [⟨10, true, true⟩, ⟨20, false, false⟩, ⟨5, false, true⟩] = true ∧
    validSelection 2 [⟨10, true, true⟩, ⟨20, false, true⟩, ⟨5, false, false⟩] = false := by
  decide

/-- Source: DLR 28/2016/M [decreto] art. 28 n.º 6 (vigor 1900-01-01). Complaint against the provisional list: five
working days; the list then becomes definitive. -/
def ausenciaComplaintOnTime (k : Nat) : Bool := onTimeWD 5 k

/-- Source: DLR 28/2016/M [decreto] art. 28 n.º 8 e n.º 9 (vigor 1900-01-01). Acceptance and presentation follow
the internal contest; the teachers may also apply to the internal contest of the same school year. -/
def ausenciaMayAlsoApplyInterno : Bool := true

theorem ausencia_follows_interno (r : Bool) :
    acceptanceWorkingDays .ausenciaServico = acceptanceWorkingDays .interno ∧
    presentationDue .ausenciaServico r = presentationDue .interno r := by
  simp [acceptanceWorkingDays, presentationDue]

/-! ## Art. 30 and 43 — Order for temporary needs; recruitment reserve -/

/-- Groups of teachers for temporary needs. -/
inductive TempGroup
  | qeLackingLoad | qzpForAffectation | qeWantsOtherSchool | externalNotPlaced | contracting
  deriving DecidableEq, Repr

/-- Source: DLR 28/2016/M [decreto] art. 30 (vigor 2026-04-30). Sequence a) to e); inside each group by graduation. -/
def tempRank : TempGroup → Nat
  | .qeLackingLoad => 1
  | .qzpForAffectation => 2
  | .qeWantsOtherSchool => 3
  | .externalNotPlaced => 4
  | .contracting => 5

/-- Source: DLR 28/2016/M [decreto] art. 43 n.º 2 (vigor 2026-04-30). The reserve uses only groups b), d) and e). -/
def inReserveOrder : TempGroup → Bool
  | .qzpForAffectation | .externalNotPlaced | .contracting => true
  | _ => false

/-- The reserve keeps the relative order of the general sequence (it is a sub-sequence). -/
theorem reserve_order_consistent (a b : TempGroup) (ha : inReserveOrder a = true) (hb : inReserveOrder b = true) :
    tempRank a = tempRank b → a = b := by
  cases a <;> cases b <;> simp_all [inReserveOrder, tempRank]

/-- Source: DLR 28/2016/M [decreto] art. 43 n.º 1 e n.º 3 (vigor 2026-04-30). Members of the reserve: QZP teachers
lacking 8 hours and initial-contracting candidates not yet placed. -/
def inReserve (qzpTeacher : Bool) (hours : Nat) (contractingCandidate placed : Bool) : Bool :=
  (qzpTeacher && lacksTeachingLoad hours) || (contractingCandidate && !placed)

/-- Source: DLR 28/2016/M [decreto] art. 43 n.º 4 e n.º 5 (vigor 2026-04-30). Placements through the reserve last at
most until the end of the school year (`placementEnd ≤ yearEnd`, day numbers). -/
def reservePlacementOk (placementEnd yearEnd : Nat) : Bool := placementEnd ≤ yearEnd

/-- Source: DLR 28/2016/M [decreto] art. 43 n.º 6 e n.º 9 (vigor 2026-04-30). A placement that lapses returns the
candidate to the reserve; contracting candidates must confirm they stay, within the period of the notice. -/
def staysInReserve (placementLapsed confirmedWithinNoticePeriod : Bool) : Bool :=
  placementLapsed || confirmedWithinNoticePeriod

/-- Source: DLR 28/2016/M [decreto] art. 43 n.º 10 a n.º 12 (vigor 2026-04-30). Acceptance on the first working day
after publication; presentation within 24 hours of acceptance (residents) or 72 hours (non-residents); otherwise the
placement has no effect. -/
def reservePlacementEffective (acceptOrdinal : Nat) (residentInMadeira : Bool) (hoursToPresentation : Nat) : Bool :=
  onTimeWD 1 acceptOrdinal && hoursToPresentation ≤ (if residentInMadeira then 24 else 72)

/-- Source: DLR 28/2016/M [decreto] art. 43 n.º 13 e n.º 14 (vigor 2026-04-30). Appeal against the placement: five
working days, no suspensive effect; the fixed-term contract is concluded on the date of effective presentation. -/
def reserveAppealOnTime (k : Nat) : Bool := onTimeWD 5 k

def reserveContractDate (presentation : Date) : Date := presentation

/-! ## Art. 34 and 36 — Four-year affectation and internal mobility -/

/-- Source: DLR 28/2016/M [decreto] art. 34 n.º 1 a n.º 3 (vigor 2026-04-30). A QZP affectation continues within the
four-year cycle (`yearInCycle` 1 to 4) if at least 8 hours remain and the teacher is in effective service; at the
start of a cycle or otherwise the teacher is placed again by the general sequence. -/
def affectationContinues (yearInCycle hoursAtSchool : Nat) (effectiveService : Bool) : Bool :=
  2 ≤ yearInCycle && yearInCycle ≤ 4 && 8 ≤ hoursAtSchool && effectiveService

/-- Mobility priority classes. -/
inductive MobilityClass | ctfpMobility | first | second
  deriving DecidableEq, Repr

/-- Source: DLR 28/2016/M [decreto] art. 36 n.º 1 e n.º 5 (vigor 2026-04-30). Mobility ranking: teachers moved under
the mobility portaria first, then 1st priority (QE lacking 8 hours or lost load), then 2nd priority (QE teachers of
the mainland, Madeira or the Azores who want to teach temporarily in another Madeira school). -/
def mobilityRank : MobilityClass → Nat
  | .ctfpMobility => 0
  | .first => 1
  | .second => 2

/-- Source: DLR 28/2016/M [decreto] art. 36 n.º 6 (vigor 2026-04-30). A mobility placement continues up to four
years if at least 8 hours remain at the destination and, for the 1st priority, the origin still lacks 8 hours. -/
def mobilityContinues (cls : MobilityClass) (yearsPlaced destHours originHours : Nat) : Bool :=
  yearsPlaced < 4 && 8 ≤ destHours && (cls != .first || lacksTeachingLoad originHours)

/-- Source: DLR 28/2016/M [decreto] art. 36 n.º 4 e n.º 7 (vigor 2026-04-30). The destination school pays; a 2nd
priority teacher may ask to return or reapply before the four years end. -/
def mayLeaveEarly (cls : MobilityClass) : Bool := cls == .second

/-- Affectation and mobility apply the same eight-hour test at the destination and the same four-year horizon. -/
theorem affectation_mobility_same_threshold (y h : Nat) (hy : 2 ≤ y ∧ y ≤ 3) :
    affectationContinues y h true = mobilityContinues .second y h 0 := by
  rcases (by omega : y = 2 ∨ y = 3) with rfl | rfl <;> by_cases h8 : 8 ≤ h <;>
    simp [h8, affectationContinues, mobilityContinues] <;> decide

/-! ## Art. 38, 42, 44 — Mobility window, appeals, job offers -/

/-- Source: DLR 28/2016/M [decreto] art. 38 (vigor 1900-01-01). The internal-mobility procedure is open for five
working days after publication of the definitive placement list of the internal and external contests. -/
def mobilityApplicationOnTime (k : Nat) : Bool := 1 ≤ k && onTimeWD 5 k

/-- Source: DLR 28/2016/M [decreto] art. 42 n.º 2 (vigor 2026-04-30). Appeal against the initial-contracting lists:
five working days, no suspensive effect. -/
def contractingListAppealOnTime (k : Nat) : Bool := onTimeWD 5 k

/-- Source: DLR 28/2016/M [decreto] art. 44 n.º 1 (vigor 2026-04-30). A job offer is used for residual needs,
incomplete schedules, or after two consecutive refusals of the same schedule. -/
def jobOfferTriggered (residual incompleteSchedule : Bool) (consecutiveRefusals : Nat) : Bool :=
  residual || incompleteSchedule || 2 ≤ consecutiveRefusals

/-- Source: DLR 28/2016/M [decreto] art. 44 n.º 2 e n.º 5 (vigor 2026-04-30). Offer recipients hold the general,
special and qualification requirements at the time of the offer; exceptionally, those without professional
qualification. -/
def jobOfferEligible (meetsRequirements exceptional : Bool) : Bool := meetsRequirements || exceptional

/-- Who opens the offer. -/
inductive Opener | regionalDirectorate | headOfEntity
  deriving DecidableEq, Repr

/-- Source: DLR 28/2016/M [decreto] art. 44 n.º 3 (vigor 2026-04-30). The regional directorate opens the offer,
except for public professional schools and autonomous institutes, opened by their heads after prior authorisation. -/
def jobOfferOpener (professionalSchoolOrInstitute : Bool) : Opener :=
  if professionalSchoolOrInstitute then .headOfEntity else .regionalDirectorate

/-- Source: DLR 28/2016/M [decreto] art. 44 n.º 8 a n.º 10 (vigor 2026-04-30). The offer is published for three
working days from the day after publication; no provisional lists or hearing; appeal within five working days. -/
def jobOfferApplicationOnTime (k : Nat) : Bool := onTimeWD 3 k

def jobOfferAppealOnTime (k : Nat) : Bool := onTimeWD 5 k

/-- Source: DLR 28/2016/M [decreto] art. 44 n.º 12 (vigor 2026-04-30). A jury is formed only for trainers and
technicians outside the recruitment groups, or when the graduation and tie-break criteria cannot be applied. -/
def juryRequired (outsideRecruitmentGroups criteriaInapplicable : Bool) : Bool :=
  outsideRecruitmentGroups || criteriaInapplicable

/-- Source: DLR 28/2016/M [decreto] art. 44 n.º 4 e n.º 11 (vigor 2026-04-30). Job offers use the general ordering
and the acceptance and presentation rules of the recruitment reserve. -/
def jobOfferUsesReserveRules : Bool :=
  acceptanceWorkingDays .ofertaPublica == acceptanceWorkingDays .reservaRecrutamento

theorem offer_same_as_reserve (r : Bool) :
    presentationDue .ofertaPublica r = presentationDue .reservaRecrutamento r := by
  cases r <;> rfl

/-! ## Art. 46 — Limits of the fixed-term contract -/

/-- Source: DLR 28/2016/M [decreto] art. 46 n.º 1 (vigor 2026-04-30). Duration between 30 days and one school year
(holidays included). -/
def durationOk (days schoolYearDays : Nat) : Bool := 30 ≤ days && days ≤ schoolYearDays

/-- Source: DLR 28/2016/M [decreto] art. 46 n.º 4 (vigor 2026-04-30). Service that counts for the limit: Madeira
public network, in a recruitment group, with professional qualification and teaching load. -/
def countsForLimit (madeiraPublic inGroup professional teachingLoad : Bool) : Bool :=
  madeiraPublic && inGroup && professional && teachingLoad

/-- Source: DLR 28/2016/M [decreto] art. 46 n.º 2 e n.º 3 (vigor 2026-04-30). Successive annual full contracts may
not exceed three years; reaching the limit opens a vacancy in the QZP (or QE of the named school). -/
def vacancyOpened (countedAnnualFullYears : Nat) : Bool := 3 ≤ countedAnnualFullYears

/-- Parameters of a substitution contract, as day numbers. -/
structure Substitution where
  returnDay : Nat
  thirdWorkingDayAfterReturn : Nat
  evalStart : Nat
  evalEnd : Nat
  holidayDays : Nat
  schoolYearEnd : Nat
  substituteTeaching : Bool   -- substitute in effective teaching (n.º 12)
  subsequentHire : Bool       -- n.º 10: holidays deferred to the last contract

/-- Source: DLR 28/2016/M [decreto] art. 46 n.º 7 a n.º 9 e n.º 12 (vigor 2026-04-30). End of a substitution contract:
3rd working day after the return, or the end of the evaluation work if the return falls in it or in the 15 days
before; then the holiday days, up to the end of the school year. If the substitute is not teaching, the holidays
run from the return day. -/
def substitutionEnd (p : Substitution) : Nat :=
  let base :=
    if p.substituteTeaching then
      (if p.evalStart ≤ p.returnDay + 15 ∧ p.returnDay ≤ p.evalEnd then p.evalEnd else p.thirdWorkingDayAfterReturn)
    else p.returnDay
  min p.schoolYearEnd (base + (if p.subsequentHire then 0 else p.holidayDays))

/-- The n.º 7 end alone (no evaluation rule). -/
def substitutionEndN7 (p : Substitution) : Nat :=
  min p.schoolYearEnd (p.thirdWorkingDayAfterReturn + (if p.subsequentHire then 0 else p.holidayDays))

/-- Read literally, n.º 8 ends the contract earlier than n.º 7 when the evaluation work ends before the 3rd working
day after the return. -/
theorem n8_can_shorten (p : Substitution) (ht : p.substituteTeaching = true)
    (hw : p.evalStart ≤ p.returnDay + 15 ∧ p.returnDay ≤ p.evalEnd)
    (hlt : p.evalEnd < p.thirdWorkingDayAfterReturn)
    (hy : p.thirdWorkingDayAfterReturn + p.holidayDays ≤ p.schoolYearEnd) :
    substitutionEnd p < substitutionEndN7 p := by
  unfold substitutionEnd substitutionEndN7
  simp only [ht, if_true, if_pos hw]
  split <;> omega

/-- A substitution can end before the 30-day minimum of n.º 1 (start day 0, return on day 10). -/
theorem substitution_can_be_shorter_than_minimum :
    let p : Substitution := ⟨10, 13, 200, 220, 5, 300, true, false⟩
    durationOk (substitutionEnd p - 0) 365 = false := by
  decide

/-! ## Art. 48 — Pay of fixed-term teachers -/

/-- State of a fixed-term teacher at the start of a school year. -/
structure PayState where
  professional : Bool
  daysAtYearStart : Nat       -- service days completed before this school year
  bomLastTwoYears : Bool      -- evaluation at least Bom in the last two school years
  trainingTenthsHours : Nat   -- continuous training completed, in tenths of an hour
  yearsAt188 : Nat

/-- Training of at least 12,5 hours per complete year of service (tenths of an hour). -/
def trainingOk (s : PayState) : Bool := 125 * (s.daysAtYearStart / 365) ≤ s.trainingTenthsHours

/-- Source: DLR 28/2016/M [decreto] art. 48 n.º 2 (vigor 2026-04-30). Index 188 from the school year after 1460 days,
with evaluation at least Bom in the last two years and the training requirement. -/
def eligible188 (s : PayState) : Bool :=
  s.professional && 1460 ≤ s.daysAtYearStart && s.bomLastTwoYears && trainingOk s

/-- Source: DLR 28/2016/M [decreto] art. 48 n.º 3 (vigor 2026-04-30). Index 205 after at least one year at index 188,
from the school year after 2920 days, with the same evaluation and cumulative training requirements. -/
def eligible205 (s : PayState) : Bool :=
  s.professional && 1 ≤ s.yearsAt188 && 2920 ≤ s.daysAtYearStart && s.bomLastTwoYears && trainingOk s

/-- Source: DLR 28/2016/M [decreto] art. 48 n.º 1 a n.º 3 e n.º 6 (vigor 2026-04-30). Pay index: 167, 188 or 205 for
professionally qualified teachers; `none` means the annex table for the others. -/
def contractIndex (s : PayState) : Option Nat :=
  if !s.professional then none
  else if eligible205 s then some 205
  else if eligible188 s then some 188
  else some 167

/-- Source: DLR 28/2016/M [decreto] art. 48 n.º 1 e n.º 5 (vigor 2026-04-30). Monthly pay in proportion to the weekly
hours (`indexPay` = monthly pay of the index at full time); due from the presentation day. -/
def monthlyPay (indexPay : Nat → Cents) (idx weeklyHours fullHours : Nat) : Cents :=
  indexPay idx * weeklyHours / fullHours

/-- Index 205 needs at least 100 hours of training; index 188 needs at least 50. -/
theorem index205_needs_100h (s : PayState) (h : eligible205 s = true) : 1000 ≤ s.trainingTenthsHours := by
  simp [eligible205, trainingOk] at h
  have : 8 ≤ s.daysAtYearStart / 365 := by omega
  omega

theorem index188_needs_50h (s : PayState) (h : eligible188 s = true) : 500 ≤ s.trainingTenthsHours := by
  simp [eligible188, trainingOk] at h
  have : 4 ≤ s.daysAtYearStart / 365 := by omega
  omega

/-- Index 205 is never reached without a year at index 188. -/
theorem no_205_without_188 (s : PayState) (h : s.yearsAt188 = 0) : contractIndex s ≠ some 205 := by
  unfold contractIndex eligible205
  simp [h]
  intro _; split <;> simp

/-- Eligibility for index 188 is not monotone in service days: 50 hours suffice at 1460 days but not at 1825. -/
theorem index188_not_monotone :
    eligible188 ⟨true, 1460, true, 500, 0⟩ = true ∧ eligible188 ⟨true, 1825, true, 500, 0⟩ = false := by
  decide

/-! ## Art. 51 — Consolidation of mobility for teachers with disabilities -/

/-- Source: DLR 28/2016/M [decreto] art. 51 (vigor 2026-04-30). Mobility is consolidated for teachers who are blind,
have low vision or use a wheelchair, if the school has the conditions, the load is at least 8 hours with continuity,
and the teacher asks. -/
def mobilityConsolidated (qualifyingDisability schoolConditions : Bool) (hours : Nat)
    (continuityGuaranteed requested : Bool) : Bool :=
  qualifyingDisability && schoolConditions && 8 ≤ hours && continuityGuaranteed && requested

/-! ## Art. 52 — Specific graduation cases -/

/-- Source: DLR 28/2016/M [decreto] art. 52 n.º 2 (vigor 1900-01-01). Combined classification (3CP + 2C) / 5, to the
nearest thousandth (inputs and result in thousandths). -/
def combinedClassification (cp c : Nat) : Nat := (2 * (3 * cp + 2 * c) + 5) / 10

/-- Source: DLR 28/2016/M [decreto] art. 52 n.º 1 (vigor 1900-01-01). The teacher may opt for the initial
classification or the combined one; the best option is the larger. -/
def bestOption (cp c : Nat) : Nat := max cp (combinedClassification cp c)

theorem combined_between (cp c : Nat) :
    min cp c ≤ combinedClassification cp c ∧ combinedClassification cp c ≤ max cp c := by
  unfold combinedClassification; omega

/-- Opting gains something only when the course classification is higher (rounding can absorb a tiny gain). -/
theorem option_gains_only_if (cp c : Nat) (h : cp < bestOption cp c) : cp < c := by
  revert h
  unfold bestOption combinedClassification
  simp only [Nat.max_def]; split <;> omega

/-- Source: DLR 28/2016/M [decreto] art. 52 n.º 3 (vigor 1900-01-01). Non-professionalised permanent teachers:
academic classification + days of service from 1 September 1985 / 365, to the thousandth; counting window. -/
def graduation52n3 (academicMilli days : Nat) : Nat := academicMilli + roundDiv365 (days * 1000)

def window52n3 (opening : Date) : Date × Date := (⟨1985, 9, 1⟩, cutoffImmediatelyPreceding opening)

/-- Source: DLR 28/2016/M [decreto] art. 52 n.º 4 (vigor 1900-01-01). Teachers exempted from in-service
professionalisation: as the general graduation, with the academic classification and days counted from the year of
the exemption. -/
def graduation52n4 (academicMilli daysAfterExemption daysBefore : Nat) : Nat :=
  graduation academicMilli daysAfterExemption daysBefore

/-- For an autumn opening the art. 52 n.º 3 window ends one year after the general-graduation
window, if «ano imediatamente anterior» is the calendar year. -/
theorem windows_differ_autumn (q : Nat) (o : Date) (h : 9 ≤ o.m) (hy : 1 ≤ o.y) :
    (art11Window q o).2 < (window52n3 o).2 := (cutoffs_differ_autumn o h hy).1

end Law.Acts.DLR_28_2016_M.P007
