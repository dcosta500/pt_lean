import Law.Common

/-!
# DL 282/1977 (Estatuto da Ordem dos Médicos, anexo) — arts. 92, 100, 102

## Formalized
* art. 92 n.º 1 — admission to a specialty college (`colégio da especialidade`): either approval in the
  specialty exams before a jury proposed by the college, or a qualification the Order considers equivalent
  *with* a favourable opinion of a national jury of the specialty (`admissibleToCollege`).
* art. 92 n.º 2 — equivalence by curricular appraisal requires at least one of a) a foreign specialty title
  obtained by equivalent exams, b) exams of equivalent level before a national jury whose majority is
  external to the candidate's hospital (`curricularEquivalenceEligible`). "Maioria" is read as strict
  majority of the jury members (`2 * external > members`).
* art. 100 — revision of the Statute / dissolution of the Order must be preceded by a plebiscite of the
  enrolled doctors, valid when approval reaches 2/3 (revision) or 3/4 (dissolution).
* art. 102 — the Conselho Nacional Executivo must present the general and special regulations within six
  months of the Statute's entry into force.

## Readings and modelling choices
* art. 100 does not say over which base the 2/3 or 3/4 is computed (votes cast or enrolled doctors), nor
  whether "por dois terços" means at least or more than. We take "at least" and encode both bases
  (`approvedOverVotes`, `approvedOverEnrolled`); `bases_differ` shows they diverge. This is an ambiguity
  noted here, not claimed as a finding.
* art. 92 n.º 1 "qualificação considerada equivalente pela Ordem" and the jury opinion are judgment calls:
  `Bool` inputs. Which jury/Order organ decides is organisational and not encoded beyond the conditions.
* art. 102: the entry-into-force date is not in the DB text of this act, so it is a parameter. Six months
  is computed by calendar months, clamping the day to the end of a shorter target month (modelling choice).
  The rule is a spent transitional duty for a 1977 Statute; it is still encoded as a deadline.
* DB text artefact: art. 92 n.º 2 b) reads "equivavalente" (typo, no effect).

## Findings
None.
-/

namespace Law.Acts.DL_282_1977.P014

open Law

/-! ## Art. 92 — admission to the specialty colleges -/

/-- Source: DL 282/1977 [anexo] art. 92 n.º 2 (vigor 1900-01-01). Facts relevant to curricular equivalence. -/
structure CurricularCase where
  /-- a) holds a specialty title obtained by equivalent exams, taken or recognised by a foreign medical association -/
  foreignTitle : Bool
  /-- b) took exams of equivalent technical level before a jury of national scope -/
  nationalJuryExam : Bool
  /-- b) number of members of that jury -/
  juryMembers : Nat
  /-- b) number of its members external to the candidate's hospital institution -/
  juryExternal : Nat
  deriving Repr

/-- Source: DL 282/1977 [anexo] art. 92 n.º 2 b) (vigor 1900-01-01). The majority of the jury is external to the candidate's hospital. -/
def externalMajority (c : CurricularCase) : Bool :=
  decide (2 * c.juryExternal > c.juryMembers)

/-- Source: DL 282/1977 [anexo] art. 92 n.º 2 (vigor 1900-01-01). Eligibility for equivalence by curricular appraisal: at least one of a), b). -/
def curricularEquivalenceEligible (c : CurricularCase) : Bool :=
  c.foreignTitle || (c.nationalJuryExam && externalMajority c)

/-- Source: DL 282/1977 [anexo] art. 92 n.º 1 (vigor 1900-01-01). Inputs of an application to a specialty college. -/
structure Application where
  /-- application addressed to the Conselho Nacional Executivo -/
  filedWithCNE : Bool
  /-- approved in the specialty exams before the jury proposed by the college -/
  passedSpecialtyExams : Bool
  /-- qualification considered equivalent by the Order (judgment) -/
  equivalentQualification : Bool
  /-- favourable opinion of the national jury of the specialty appointed by the CNE (judgment) -/
  nationalJuryFavourable : Bool

/-- Source: DL 282/1977 [anexo] art. 92 n.º 1 (vigor 1900-01-01). Admission to the specialty college: exam route, or equivalence plus favourable national-jury opinion. -/
def admissibleToCollege (a : Application) : Bool :=
  a.filedWithCNE && (a.passedSpecialtyExams || (a.equivalentQualification && a.nationalJuryFavourable))

/-- Without the exams, equivalence alone never suffices: the national jury's favourable opinion is necessary. -/
theorem equivalence_needs_jury (a : Application) (h : a.passedSpecialtyExams = false)
    (hj : a.nationalJuryFavourable = false) : admissibleToCollege a = false := by
  cases a; simp_all [admissibleToCollege]

/-- Under b), a jury drawn half from the candidate's own hospital is not enough (a tie is no majority). -/
theorem half_external_fails (n : Nat) :
    externalMajority ⟨false, true, 2 * n, n⟩ = false := by
  simp [externalMajority]

/-- Under b), adding external members (jury size fixed) never loses eligibility. -/
theorem externalMajority_mono (c : CurricularCase) (k : Nat) (h : externalMajority c = true) :
    externalMajority { c with juryExternal := c.juryExternal + k } = true := by
  simp [externalMajority] at *; omega

/-! ## Art. 100 — plebiscite for revision or dissolution -/

/-- Source: DL 282/1977 [anexo] art. 100 (vigor 1900-01-01). The two measures subject to plebiscite. -/
inductive Measure | revision | dissolution
  deriving DecidableEq, Repr

/-- Source: DL 282/1977 [anexo] art. 100 (vigor 1900-01-01). Required approval fraction (num, den): 2/3 for revision, 3/4 for dissolution. -/
def threshold : Measure → Nat × Nat
  | .revision => (2, 3)
  | .dissolution => (3, 4)

/-- Source: DL 282/1977 [anexo] art. 100 (vigor 1900-01-01). `yes` reaches the fraction of `base` ("at least"). -/
def reaches (m : Measure) (yes base : Nat) : Bool :=
  decide ((threshold m).2 * yes ≥ (threshold m).1 * base)

/-- Source: DL 282/1977 [anexo] art. 100 (vigor 1900-01-01). Reading 1: fraction of the votes cast. -/
def approvedOverVotes (m : Measure) (yes votesCast : Nat) : Bool := reaches m yes votesCast

/-- Source: DL 282/1977 [anexo] art. 100 (vigor 1900-01-01). Reading 2: fraction of the doctors enrolled in the Order. -/
def approvedOverEnrolled (m : Measure) (yes enrolled : Nat) : Bool := reaches m yes enrolled

/-- Dissolution is strictly harder: reaching 3/4 always reaches 2/3, not conversely. -/
theorem dissolution_implies_revision (yes base : Nat) (h : reaches .dissolution yes base = true) :
    reaches .revision yes base = true := by
  simp [reaches, threshold] at *; omega

theorem revision_not_dissolution : reaches .revision 2 3 = true ∧ reaches .dissolution 2 3 = false := by
  decide

/-- Since votes cast never exceed enrolment, the enrolled-base reading is always at least as strict,
and it is strictly stricter on some electorate (e.g. 100 enrolled, 60 voting, 45 yes). -/
theorem enrolled_stricter (m : Measure) (yes cast enrolled : Nat) (hc : cast ≤ enrolled)
    (h : approvedOverEnrolled m yes enrolled = true) : approvedOverVotes m yes cast = true := by
  cases m <;> simp [approvedOverEnrolled, approvedOverVotes, reaches, threshold] at * <;> omega

theorem bases_differ :
    approvedOverVotes .dissolution 45 60 = true ∧ approvedOverEnrolled .dissolution 45 100 = false := by
  decide

/-! ## Art. 102 — six-month deadline for the regulations -/

/-- Add `k` calendar months, clamping the day to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 282/1977 [anexo] art. 102 (vigor 1900-01-01). Deadline: six months from the Statute's entry into force (a parameter). -/
def regulationsDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 6

/-- Source: DL 282/1977 [anexo] art. 102 (vigor 1900-01-01). The CNE complied iff it presented the general and special regulations by the deadline. -/
def regulationsOnTime (entryIntoForce presented : Date) : Bool :=
  decide (presented ≤ regulationsDeadline entryIntoForce)

example : regulationsDeadline ⟨1977, 8, 31⟩ = ⟨1978, 2, 28⟩ := by decide

end Law.Acts.DL_282_1977.P014
