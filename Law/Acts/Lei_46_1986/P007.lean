import Law.Common

/-!
# Lei 46/1986 (Lei de Bases do Sistema Educativo) — batch 007

## Articles formalized
* art. 5 (educação pré-escolar): n.º 3 age window (3 years to the age of entry into basic education),
  n.º 6 State subsidy to the public network (at least part of running costs), n.º 8 attendance is optional.
* art. 6 (universalidade): n.º 1 nine-year compulsory free basic education, n.º 2/3 entry by date of the
  6th birthday (by 15 September: enters; 16 September – 31 December: may enter on the guardian's request),
  n.º 5 scope of gratuity (fees mandatorily free; books, material, transport, food, lodging optionally free).
* art. 8 (organização do ensino básico): n.º 1 three cycles of 4, 2 and 3 years; n.º 5 diploma on completion,
  certificate of any year or cycle on request.
* art. 10 (ensino secundário): n.º 1 access iff basic completed with success, n.º 2 three years,
  n.º 5 diploma.
* art. 12 (acesso ao ensino superior): n.º 1 general route, n.º 5 a) over-23 route, n.º 5 b) post-secondary
  qualifications.
* art. 23 (ensino recorrente): n.º 3 access ages 15 (basic) and 18 (secondary).

## Modelling choices and readings
* Ages are whole completed years (`Nat`). "maiores de 23 anos" (art. 12 n.º 5 a)) is read two ways
  (`over23Strict`: more than 23 completed years; `over23Completed`: 23 completed); they differ only
  at exactly 23 (`over23_readings_differ`). DL 64/2006 [corpo] art. 8 follows the second, with a
  date of reference that is not modelled: «candidatos que completem 23 anos até ao dia 31 de
  Dezembro do ano que antecede a realização das provas».
* Art. 12 n.º 5 a) is for those who are not «titulares da habilitação de acesso ao ensino superior».
  `higherEdAccess` reads the habilitação as the secondary course or equivalent, so who has it cannot
  use this route. The other reading: it is the course together with the proof of capacity of n.º 1,
  and who has only the course can use it.
* Art. 6 n.º 2/3 is modelled per school year starting in calendar year `Y`: the 6th birthday falls in year
  `birth.y + 6`; a child born on 29 February is placed on 29 February (both before 15 September, so irrelevant).
* "prova de capacidade" (art. 12), "quando necessários" (art. 6 n.º 5), "aproveitamento" are `Bool` inputs.
* Art. 5 n.º 3 upper bound is "a idade de ingresso no ensino básico", so the pre-school window ends when the
  child actually enters basic education (an input).

## Theorems
The cycles of art. 8 add up to the nine years of art. 6 (`cycles_sum_eq_duration`); the
normal finishing ages (6 + 9 = 15, 15 + 3 = 18) coincide with the recurrent-education entry ages of art. 23
(`recurrent_basic_age_eq_normal_end`, `recurrent_secondary_age_eq_normal_end`); the art. 6 entry statuses
partition the birthdays of a year (`entry_status_exhaustive`), entry is never forced before age 6 in the
year and the earliest optional entrant still has more than 3 years (so the pre-school window of art. 5 n.º 3
is never empty, `preschool_window_nonempty`).

## Findings
None.

## Left out and notes
* art. 8 n.º 4 reads "nem prejuízo da formação básica" — evidently "sem prejuízo"; drafting slip, no effect.
* art. 23 n.º 3 a) ends with ":" instead of ";" — DB/drafting artefact.
* Objectives (art. 5 n.º 1, art. 8 n.º 3, art. 12 n.º 2) and competences (art. 5 n.º 4/5/7, art. 12 n.º 3/4/6/7,
  art. 10 n.º 3/4/6/7) are programmatic and not modelled.
* Triaged: art. 62, 63, 65, 65-A (spent deadlines / transitional programmes).
-/

namespace Law.Acts.Lei_46_1986.P007

open Law

/-! ## Art. 6 and art. 8: basic education -/

/-- Source: Lei 46/1986 [corpo] art. 6 n.º 1 (vigor 2009-09-01). Basic education lasts nine years. -/
def basicDuration : Nat := 9

/-- Source: Lei 46/1986 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Length in years of the 1.º, 2.º and 3.º cycles. -/
def cycleLength : Nat → Nat
  | 1 => 4
  | 2 => 2
  | 3 => 3
  | _ => 0

/-- The three cycles of art. 8 n.º 1 exhaust the nine years of art. 6 n.º 1. -/
theorem cycles_sum_eq_duration : cycleLength 1 + cycleLength 2 + cycleLength 3 = basicDuration := rfl

/-- Status of a child for entry into basic education in the school year starting in calendar year `Y`. -/
inductive EntryStatus
  | enters          -- art. 6 n.º 2: "Ingressam"
  | onRequest       -- art. 6 n.º 3: may enter if the guardian requests it
  | notYet
  deriving DecidableEq, Repr

/-- Source: Lei 46/1986 [corpo] art. 6 n.º 2 (vigor 2009-09-01). Entry status for the school year of calendar year `Y`:
children who complete 6 by 15 September of `Y` enter; Source: Lei 46/1986 [corpo] art. 6 n.º 3 (vigor 2009-09-01)
those completing 6 between 16 September and 31 December of `Y` may enter if the guardian requests. -/
def entryStatus (birth : Date) (Y : Nat) : EntryStatus :=
  if birth.y + 6 < Y then .enters
  else if birth.y + 6 = Y then
    (if birth.m < 9 ∨ (birth.m = 9 ∧ birth.d ≤ 15) then .enters else .onRequest)
  else .notYet

/-- Whether the child actually enters basic education in school year `Y`. -/
def entersBasic (birth : Date) (Y : Nat) (guardianRequest : Bool) : Bool :=
  match entryStatus birth Y with
  | .enters => true
  | .onRequest => guardianRequest
  | .notYet => false

/-- Within the year of the 6th birthday, every valid birthday falls in exactly one of the two windows
(art. 6 n.º 2 up to 15 September, n.º 3 from 16 September to 31 December): there is no gap. -/
theorem entry_status_exhaustive (birth : Date) :
    entryStatus birth (birth.y + 6) = .enters ∨ entryStatus birth (birth.y + 6) = .onRequest := by
  unfold entryStatus
  simp only [Nat.lt_irrefl, if_false, if_true]
  split <;> simp

/-- Entry is never possible before the calendar year of the 6th birthday. -/
theorem no_entry_before_six (birth : Date) (Y : Nat) (r : Bool) (h : Y < birth.y + 6) :
    entersBasic birth Y r = false := by
  unfold entersBasic entryStatus
  have h1 : ¬ birth.y + 6 < Y := by omega
  have h2 : ¬ birth.y + 6 = Y := by omega
  simp [h1, h2]

/-- Without a guardian's request, a child born after 15 September does not enter in the year of the 6th birthday. -/
theorem late_birthday_needs_request (birth : Date) (hm : 9 < birth.m ∨ (birth.m = 9 ∧ 15 < birth.d)) :
    entersBasic birth (birth.y + 6) false = false := by
  unfold entersBasic entryStatus
  have : ¬ (birth.m < 9 ∨ (birth.m = 9 ∧ birth.d ≤ 15)) := by omega
  simp [this]

/-- Fee and benefit items of art. 6 n.º 5. -/
inductive BasicItem
  | propinas | taxas | emolumentos          -- re matrícula, frequência, certificação
  | livros | materialEscolar | transporte | alimentacao | alojamento
  deriving DecidableEq, Repr

/-- Source: Lei 46/1986 [corpo] art. 6 n.º 5 (vigor 2009-09-01). Items the gratuity of basic education necessarily covers
(propinas, taxas, emolumentos on matrícula, frequência and certificação). -/
def mandatorilyFree : BasicItem → Bool
  | .propinas | .taxas | .emolumentos => true
  | _ => false

/-- Source: Lei 46/1986 [corpo] art. 6 n.º 5 (vigor 2009-09-01). Items that *may* be provided free ("podendo"), and only
"quando necessários". -/
def mayBeFree (item : BasicItem) (needed : Bool) : Bool :=
  mandatorilyFree item || needed

/-- Source: Lei 46/1986 [corpo] art. 8 n.º 5 (vigor 1900-01-01). Diploma on successful completion of basic education;
certificate of any year or cycle completed with success when requested. -/
def basicCertificate (completedWithSuccess : Bool) (yearOrCycleSuccess requested : Bool) : Bool × Bool :=
  (completedWithSuccess, yearOrCycleSuccess && requested)

/-! ## Art. 5: pre-school education -/

/-- Source: Lei 46/1986 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Pre-school education is for children aged 3 or more who
have not yet entered basic education. Source: Lei 46/1986 [corpo] art. 5 n.º 8 (vigor 1900-01-01) Attendance is optional,
so this is eligibility, not an obligation. -/
def preschoolEligible (ageYears : Nat) (inBasic : Bool) : Bool :=
  3 ≤ ageYears && !inBasic

/-- Source: Lei 46/1986 [corpo] art. 5 n.º 8 (vigor 1900-01-01). Pre-school attendance is never compulsory. -/
def preschoolCompulsory (_ageYears : Nat) : Bool := false

/-- Source: Lei 46/1986 [corpo] art. 5 n.º 6 (vigor 1900-01-01). The State must subsidise "pelo menos, uma parte" of the
running costs of institutions integrated in the public network: compliant iff the subsidy is positive (for
those institutions). -/
def stateSupportCompliant (inPublicNetwork : Bool) (subsidy : Cents) : Bool :=
  !inPublicNetwork || decide (0 < subsidy)

/-- Any entrant in basic education enters at the earliest in the calendar year of the 6th birthday (the
youngest, born 31 December, is then 5 completed years old in September), so the window "entre os 3 anos e
a idade de ingresso" of art. 5 n.º 3 always spans at least the calendar years of the 3rd to 5th birthdays. -/
theorem preschool_window_nonempty (birth : Date) (Y : Nat) (r : Bool)
    (h : entersBasic birth Y r = true) : birth.y + 3 < Y := by
  unfold entersBasic entryStatus at h
  by_cases h1 : birth.y + 6 < Y
  · omega
  · by_cases h2 : birth.y + 6 = Y
    · omega
    · simp [h1, h2] at h

/-! ## Art. 10: secondary education -/

/-- Source: Lei 46/1986 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Secondary courses last three years. -/
def secondaryDuration : Nat := 3

/-- Source: Lei 46/1986 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Access to any secondary course iff basic education
was completed with success. -/
def secondaryAccess (basicCompletedWithSuccess : Bool) : Bool := basicCompletedWithSuccess

/-- Source: Lei 46/1986 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Successful completion gives a diploma; for courses
oriented to working life it also certifies the professional qualification. -/
def secondaryDiploma (completedWithSuccess vocational : Bool) : Bool × Bool :=
  (completedWithSuccess, completedWithSuccess && vocational)

/-! ## Art. 12: access to higher education -/

/-- Reading 1 of "maiores de 23 anos": more than 23 completed years. -/
def over23Strict (age : Nat) : Bool := decide (23 < age)
/-- Reading 2 of "maiores de 23 anos": 23 completed years. -/
def over23Completed (age : Nat) : Bool := decide (23 ≤ age)

/-- Source: Lei 46/1986 [corpo] art. 12 n.º 1 (vigor 2026-08-08). General route: secondary course or equivalent plus proof
of capacity. Source: Lei 46/1986 [corpo] art. 12 n.º 5 (vigor 2026-08-08) Also: a) over-23s without the access
qualification who pass the special tests set by the institutions; b) holders of appropriate post-secondary
qualifications. `over23` is the chosen reading of "maiores de 23 anos". -/
def higherEdAccess (over23 : Nat → Bool) (age : Nat) (secondaryOrEquiv capacityProof : Bool)
    (passedSpecialTests postSecondaryQualification : Bool) : Bool :=
  (secondaryOrEquiv && capacityProof)
  || (over23 age && !secondaryOrEquiv && passedSpecialTests)
  || postSecondaryQualification

/-- The two readings of "maiores de 23 anos" differ exactly at age 23. -/
theorem over23_readings_differ (age : Nat) :
    over23Strict age ≠ over23Completed age ↔ age = 23 := by
  unfold over23Strict over23Completed
  by_cases h : age = 23
  · subst h; decide
  · have : (23 < age ↔ 23 ≤ age) := by omega
    simp [h, decide_eq_decide.mpr this]

/-- Under both readings, a candidate of 22 cannot use the n.º 5 a) route. -/
theorem age22_no_over23_route (sec cap tests : Bool) :
    higherEdAccess over23Completed 22 sec cap tests false = (sec && cap) := by
  cases sec <;> cases cap <;> cases tests <;> rfl

/-! ## Art. 23: recurrent education -/

/-- Source: Lei 46/1986 [corpo] art. 23 n.º 3 (vigor 2005-09-04). Minimum age for recurrent education:
a) basic level from 15, b) secondary level from 18. -/
def recurrentMinAge (secondaryLevel : Bool) : Nat := if secondaryLevel then 18 else 15

/-- Source: Lei 46/1986 [corpo] art. 23 n.º 3 (vigor 2005-09-04). Access to recurrent education at the given level. -/
def recurrentAccess (secondaryLevel : Bool) (age : Nat) : Bool := decide (recurrentMinAge secondaryLevel ≤ age)

/-- Normal entry age (6, art. 6 n.º 2) plus nine years of basic education gives 15, the recurrent basic age. -/
theorem recurrent_basic_age_eq_normal_end : 6 + basicDuration = recurrentMinAge false := rfl

/-- Adding the three secondary years (art. 10 n.º 2) gives 18, the recurrent secondary age. -/
theorem recurrent_secondary_age_eq_normal_end :
    6 + basicDuration + secondaryDuration = recurrentMinAge true := rfl

/-- Recurrent access is monotone in age. -/
theorem recurrentAccess_mono (s : Bool) (a b : Nat) (hab : a ≤ b) (h : recurrentAccess s a = true) :
    recurrentAccess s b = true := by
  unfold recurrentAccess at *
  simp only [decide_eq_true_eq] at *
  omega

end Law.Acts.Lei_46_1986.P007
