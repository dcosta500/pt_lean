import Law.Common
import Law.Majorias.Votes

/-!
# DL 249/2015 (Instituto Universitário Militar, IUM): batch 007

Articles formalized:
* [decreto] art. 23: n.º 4 (military teachers), n.º 6 (military doctors count as career staff),
  n.º 7 + n.º 9 (qualification as "especialista de reconhecida experiência e competência profissional").
* [decreto] art. 30: art. 57 n.º 5 DL 74/2006 applies during an installation period of at most five
  academic years.
* [decreto] art. 31: existing polytechnic departments run until 2016-01-31.
* [decreto] art. 34 n.º 1: internal regulations within 180 days of entry into force.
* [anexo] art. 10 n.º 1: commander's rank, rotation among the three Armed Forces branches, 3-year term.
* [anexo] art. 12: composition of the conselho geral and the two-thirds majority of n.º 5.
* [anexo] art. 13: composition (n.º 1), recusal (n.º 2), doctors' two-thirds and 25-member cap (n.º 3),
  scientific committees (n.º 4–5).
* [anexo] art. 15: composition (n.º 1), 40-member cap (n.º 5), pedagogic committees (n.º 3–4).

Triaged: [decreto] art. 12 (organisational).

Modelling choices and readings:
* The number of university autonomous units is 3 (EN, AM, AFA), read from [anexo] art. 21 n.º 1; the
  council sizes are also given as functions of that number `n` to show how tight the caps are.
* Entry into force: day after publication ([decreto] art. 37); publication 2015-10-28 (DB act header).
  The 180-day period of art. 34 n.º 1 is counted excluding the start day (`addDays entry 180`).
* Art. 10 n.º 1 ranks: "vice-almirante" is the Navy rank, "tenente-general" the Army/Air Force rank;
  we pair rank with branch. "Rotativamente" is modelled two ways: weak (differs from the previous
  commander's branch) and strict cycle (Armada → Exército → Força Aérea → Armada).
* Art. 12 n.º 5 "maioria de dois terços dos seus membros": n.º 2 says the council "é presidido pelo
  comandante e é composto por" a)–g) (9 people). Whether the commander is a member gives 9 or 10
  members, i.e. 6 or 7 votes (`conselhoGeral_two_readings`). Invitees of n.º 3 have no vote and are
  not members.

Notes (not findings):
* Art. 13 n.º 1 with 3 units totals exactly the 25-member cap of n.º 3 (`cc_total_eq_cap`); a fourth
  university unit would breach it (`cc_cap_iff`).
* Art. 13 n.º 3 (two thirds doctors, ≥ 17 of 25) is not guaranteed by the composition: only d)–f)
  (12 seats) must hold a doctorate, so at least 5 of the commander, the 4 directors/chief and the 8
  coordinators must be doctors (`cc_doctors_needed`). This constrains designations; no conflict.
* Art. 13 n.º 4–5 and art. 15 n.º 3–4: each committee has 7 (resp. 9) members, a president and 5
  (resp. 7) nominees, so one seat has no stated designation rule (`comissao_seat_unassigned`). Likely
  left to the internal regulations (decreto art. 34 n.º 2 a)); recorded as a drafting gap only.
* Art. 15 n.º 2 names only alíneas d) and g) as designated by the commander; e) and f) have no stated
  designator.
* Art. 31's departments close (2016-01-31) before the art. 34 regulation deadline (2016-04-26)
  (`departments_close_before_regulation_deadline`).

Left out: competences (art. 10 n.º 2–4, art. 12 n.º 1, 4, 6), art. 23 n.º 1–3, 5, 8 and art. 34 n.º 2
(lists of content, no decidable condition), art. 12 n.º 7 (no remuneration; nothing to compute).

Findings: none.
-/

namespace Law.Acts.DL_249_2015.P007

open Law

/-! ## Entry into force -/

/-- Source: DL 249/2015 [decreto] art. 37 (vigor 1900-01-01). Entry into force: the day after
publication (published 2015-10-28, DR n.º 211/2015). -/
def entryIntoForce : Date := ⟨2015, 10, 29⟩

/-! ## [decreto] art. 23 — teaching staff -/

/-- Source: DL 249/2015 [decreto] art. 23 n.º 4 (vigor 2021-04-29). A military teacher must be an
officer of recognised experience with the curricular attributes, designated after a favourable
opinion of the competent scientific body. -/
def militaryTeacherEligible (isOfficer recognisedExperience curricularAttributes
    favourableScientificOpinion : Bool) : Bool :=
  isOfficer && recognisedExperience && curricularAttributes && favourableScientificOpinion

/-- Source: DL 249/2015 [decreto] art. 23 n.º 6 (vigor 2021-04-29). Permanent-staff military of the
Armed Forces or GNR with a doctorate, teaching or researching at the IUM, count as career teachers or
researchers for DL 74/2006. -/
def countsAsCareerStaff (permanentStaffFAorGNR hasDoctorate teachesOrResearchesAtIUM : Bool) : Bool :=
  permanentStaffFAorGNR && hasDoctorate && teachesOrResearchesAtIUM

/-- Facts about a candidate for the art. 23 n.º 7 qualification. -/
structure SpecialistCandidate where
  isMilitary : Bool
  higherEducationDegree : Bool
  /-- total years of professional experience -/
  yearsExperience : Nat
  /-- years of effective exercise in the area within the last 10 years -/
  yearsInAreaLast10 : Nat
  /-- "currículo profissional de qualidade e relevância comprovadas" confirmed by the UPM CTC -/
  curriculumAcceptedByCTC : Bool
  /-- requirements of Lei 62/2007 art. 49 n.º 1 respected (outside the text; input) -/
  meetsLei62Art49n1 : Bool

/-- Source: DL 249/2015 [decreto] art. 23 n.º 7 (vigor 2021-04-29). Military qualify as specialist
(for polytechnic accreditation) with a higher degree, ≥ 10 years' experience, ≥ 5 of the last 10 years
in the area, and a curriculum accepted by the UPM technical-scientific council. -/
def qualifiesAsSpecialist (c : SpecialistCandidate) : Bool :=
  c.isMilitary && c.higherEducationDegree && decide (10 ≤ c.yearsExperience) &&
  decide (5 ≤ c.yearsInAreaLast10) && decide (c.yearsInAreaLast10 ≤ 10) &&
  c.curriculumAcceptedByCTC && c.meetsLei62Art49n1

/-- Source: DL 249/2015 [decreto] art. 23 n.º 9 (vigor 2021-04-29). The n.º 7–8 recognition never
confers the specialist title of DL 206/2009. -/
def confersDL206TitleViaArt23 (_c : SpecialistCandidate) : Bool := false

/-- Ten years of experience do not suffice: the 5-in-the-last-10 condition is independent. -/
theorem ten_years_not_enough :
    qualifiesAsSpecialist ⟨true, true, 20, 4, true, true⟩ = false := by decide

/-- Qualification is monotone in experience. -/
theorem specialist_monotone (c : SpecialistCandidate) (k : Nat)
    (h : qualifiesAsSpecialist c = true) :
    qualifiesAsSpecialist { c with yearsExperience := c.yearsExperience + k } = true := by
  unfold qualifiesAsSpecialist at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩ := h
  exact ⟨⟨⟨⟨⟨⟨h1, h2⟩, by omega⟩, h4⟩, h5⟩, h6⟩, h7⟩

/-! ## [decreto] art. 30, 31, 34 — transitional rules -/

/-- Source: DL 249/2015 [decreto] art. 30 (vigor 1900-01-01). DL 74/2006 art. 57 n.º 5 applies to the
IUM during an installation period of at most five academic years: `periodLength ≤ 5` and the current
academic year (0-based from the start of installation) lies inside it. -/
def art57n5Applies (periodLength academicYearIndex : Nat) : Bool :=
  decide (periodLength ≤ 5) && decide (academicYearIndex < periodLength)

theorem art57n5_never_sixth_year (L : Nat) : art57n5Applies L 5 = false := by
  simp [art57n5Applies]

/-- Source: DL 249/2015 [decreto] art. 31 (vigor 1900-01-01). Existing polytechnic departments stay
in operation until 31 January 2016 (inclusive). -/
def polytechnicDeptLastDay : Date := ⟨2016, 1, 31⟩

/-- Source: DL 249/2015 [decreto] art. 31 (vigor 1900-01-01). Whether an existing polytechnic
department may operate on day `t`. -/
def polytechnicDeptOperates (t : Date) : Bool := decide (t ≤ polytechnicDeptLastDay)

/-- Source: DL 249/2015 [decreto] art. 34 n.º 1 (vigor 2021-04-29). Internal regulations (approved
by the CEMGFA, hearing the CCEM and, for GNR courses, the GNR Commander-General; homologated by the
defence minister) are due within 180 days of entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 180

/-- Source: DL 249/2015 [decreto] art. 34 n.º 1 (vigor 2021-04-29). Approval and homologation on day
`t` is timely. GNR hearing required only for regulations on GNR study cycles. -/
def regulationValid (t : Date) (heardCCEM concernsGNRCycles heardGNRCommander homologated : Bool) :
    Bool :=
  heardCCEM && (!concernsGNRCycles || heardGNRCommander) && homologated &&
  decide (t ≤ regulationDeadline)

theorem regulationDeadline_value : regulationDeadline = ⟨2016, 4, 26⟩ := by decide +kernel

theorem departments_close_before_regulation_deadline :
    polytechnicDeptLastDay < regulationDeadline := by decide +kernel

/-! ## [anexo] art. 10 n.º 1 — commander -/

inductive Branch | armada | exercito | forcaAerea
  deriving DecidableEq, Repr

inductive Rank | viceAlmirante | tenenteGeneral | other
  deriving DecidableEq, Repr

/-- Source: DL 249/2015 [anexo] art. 10 n.º 1 (vigor 2021-04-29). The commander is a vice-almirante
(Navy) or tenente-general (Army/Air Force). -/
def commanderRankOk : Branch → Rank → Bool
  | .armada, .viceAlmirante => true
  | .exercito, .tenenteGeneral => true
  | .forcaAerea, .tenenteGeneral => true
  | _, _ => false

/-- Source: DL 249/2015 [anexo] art. 10 n.º 1 (vigor 2021-04-29). Term of office: three years. -/
def commanderTermYears : Nat := 3

/-- Source: DL 249/2015 [anexo] art. 10 n.º 1 (vigor 2021-04-29). Strict rotation reading. -/
def nextBranch : Branch → Branch
  | .armada => .exercito
  | .exercito => .forcaAerea
  | .forcaAerea => .armada

/-- Source: DL 249/2015 [anexo] art. 10 n.º 1 (vigor 2021-04-29). Designation is valid: proposed by
the CEMGFA after hearing the CCEM, rank fits, and the branch rotates (weak reading: differs from the
previous commander's; strict reading: follows the cycle). -/
def commanderDesignationOk (strict : Bool) (prev next : Branch) (r : Rank)
    (proposedByCEMGFA heardCCEM : Bool) : Bool :=
  proposedByCEMGFA && heardCCEM && commanderRankOk next r &&
  (if strict then decide (next = nextBranch prev) else decide (next ≠ prev))

/-- Under strict rotation each branch holds command exactly once in any 9-year (3-term) window. -/
theorem strict_rotation_covers_all (b : Branch) :
    [b, nextBranch b, nextBranch (nextBranch b)].Nodup ∧ nextBranch (nextBranch (nextBranch b)) = b := by
  cases b <;> decide

/-- The weak reading allows two branches to alternate, excluding the third indefinitely. -/
theorem weak_rotation_can_skip_branch :
    commanderDesignationOk false .armada .exercito .tenenteGeneral true true = true ∧
    commanderDesignationOk false .exercito .armada .viceAlmirante true true = true ∧
    commanderDesignationOk true .exercito .armada .viceAlmirante true true = false := by decide

/-! ## [anexo] art. 12 — conselho geral -/

/-- Source: DL 249/2015 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Members listed in a)–g): six
representatives plus three personalities. -/
def cgListedMembers : Nat := 6 + 3

/-- Source: DL 249/2015 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Membership count, with or without
the presiding commander. -/
def cgMembers (commanderIsMember : Bool) : Nat :=
  cgListedMembers + (if commanderIsMember then 1 else 0)

/-- Source: DL 249/2015 [anexo] art. 12 n.º 5 (vigor 1900-01-01). The council's rules are approved by
two thirds of its members (not of those present). -/
def cgRulesApproved (commanderIsMember : Bool) (votesFor : Nat) : Prop :=
  Law.Majorias.Votes.twoThirdsEff (cgMembers commanderIsMember) votesFor

instance (c : Bool) (v : Nat) : Decidable (cgRulesApproved c v) := by
  unfold cgRulesApproved Law.Majorias.Votes.twoThirdsEff; infer_instance

/-- The two readings of membership differ exactly at 6 votes. -/
theorem conselhoGeral_two_readings :
    cgRulesApproved false 6 ∧ ¬ cgRulesApproved true 6 ∧ cgRulesApproved true 7 ∧
    ¬ cgRulesApproved false 5 := by decide

/-! ## [anexo] art. 13 — conselho científico -/

/-- Source: DL 249/2015 [anexo] art. 21 n.º 1 (vigor 1900-01-01). University autonomous units: EN, AM,
AFA. -/
def universityUnits : Nat := 3

/-- Source: DL 249/2015 [anexo] art. 13 n.º 1 (vigor 2021-04-29). Size of the scientific council for
`n` university units: commander, `n` directors + DEPG chief, 8 coordinators, 3 × 4 doctors. -/
def ccSize (n : Nat) : Nat := 1 + (n + 1) + 8 + 4 + 4 + 4

/-- Source: DL 249/2015 [anexo] art. 13 n.º 1 (vigor 2021-04-29). Seats that must hold a doctorate
(alíneas d)–f)). -/
def ccDoctorSeats : Nat := 4 + 4 + 4

/-- Source: DL 249/2015 [anexo] art. 13 n.º 3 (vigor 2021-04-29). At least two thirds doctors and at
most 25 members. -/
def ccCompositionOk (total doctors : Nat) : Bool :=
  decide (3 * doctors ≥ 2 * total) && decide (total ≤ 25) && decide (doctors ≤ total)

theorem cc_total_eq_cap : ccSize universityUnits = 25 := by decide

theorem cc_cap_iff (n : Nat) : ccSize n ≤ 25 ↔ n ≤ 3 := by simp [ccSize]; omega

/-- With 25 members, at least 5 doctors are needed beyond the 12 guaranteed seats. -/
theorem cc_doctors_needed (extra : Nat) :
    ccCompositionOk (ccSize universityUnits) (ccDoctorSeats + extra) = true ↔ 5 ≤ extra ∧ extra ≤ 13 := by
  simp [ccCompositionOk, ccSize, universityUnits, ccDoctorSeats]; omega

/-- Source: DL 249/2015 [anexo] art. 13 n.º 2 (vigor 2021-04-29). Members under c)–f) may not vote on
career acts of teachers of higher category, nor on competitions they could enter. -/
def ccMemberMayPronounce (isAlineaCtoF : Bool) (memberCategory subjectCategory : Nat)
    (isCareerAct isCompetition memberEligibleForCompetition : Bool) : Bool :=
  !isAlineaCtoF ||
    (!(isCareerAct && decide (subjectCategory > memberCategory)) &&
     !(isCompetition && memberEligibleForCompetition))

/-- Source: DL 249/2015 [anexo] art. 13 n.º 4 (vigor 2021-04-29). Each scientific committee (EN, AM,
AFA, DEPG) has seven members, presided by the unit commander/chief. -/
def scientificCommitteeSize : Nat := 7

/-- Source: DL 249/2015 [anexo] art. 13 n.º 5 (vigor 2021-04-29). The president names five of them
from the scientific council. -/
def scientificCommitteeNominees : Nat := 5

/-! ## [anexo] art. 15 — conselho pedagógico -/

/-- Source: DL 249/2015 [anexo] art. 15 n.º 1 (vigor 2021-04-29). Size for `n` university units:
commander, `n` directors + DEPG chief, `n` cadet-corps commanders, 3 × 4 staff, 12 students. -/
def cpSize (n : Nat) : Nat := 1 + (n + 1) + n + 4 + 4 + 4 + 12

/-- Source: DL 249/2015 [anexo] art. 15 n.º 5 (vigor 2021-04-29). At most 40 members. -/
def cpCap : Nat := 40

theorem cp_size_value : cpSize universityUnits = 32 := by decide

theorem cp_cap_iff (n : Nat) : cpSize n ≤ cpCap ↔ n ≤ 7 := by simp [cpSize, cpCap]; omega

/-- Source: DL 249/2015 [anexo] art. 15 n.º 3 (vigor 2021-04-29). Each pedagogic committee has nine
members, presided by the unit commander/chief. -/
def pedagogicCommitteeSize : Nat := 9

/-- Source: DL 249/2015 [anexo] art. 15 n.º 4 (vigor 2021-04-29). The president names seven of them
from the pedagogic council. -/
def pedagogicCommitteeNominees : Nat := 7

/-- In both kinds of committee, president + nominees leave exactly one seat with no designation rule. -/
theorem comissao_seat_unassigned :
    scientificCommitteeSize - (1 + scientificCommitteeNominees) = 1 ∧
    pedagogicCommitteeSize - (1 + pedagogicCommitteeNominees) = 1 := by decide

end Law.Acts.DL_249_2015.P007
