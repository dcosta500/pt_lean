import Law.Common
import Law.Profissoes.Ordens
import Law.Prazos.Counting

/-!
# Lei n.º 131/2015 (Estatuto da Ordem dos Farmacêuticos) — batch 014

## Articles formalized
* `decreto` art. 3 (transitional: regulations within 180 days, old regulations meanwhile) and art. 6
  (entry into force).
* `anexo2` (Estatuto): arts. 7, 10, 13, 16, 16-A, 18, 19, 21, 22, 23, 27, 28-A, 28-D, 42, 54, 56, 58,
  60, 64, 70, 94, 100.
Triaged: none.

## Modelling choices and readings
* Day periods are calendar days through `Law.Date.toDays`; month/year periods use `addMonths` (same day,
  clamped to the end of the month, as DL 47344/1966 [anexo] art. 279 c) says; that rule is cited where
  art. 18 n.º 8 refers to it). Art. 6: publication 2015-09-04 (DB header) + 30 days = 2015-10-04.
* Notice periods ("antecedência mínima de k dias") = `convocation.toDays + k ≤ meeting.toDays`.
* Art. 16 n.º 1 is compared with Lei 2/2013 [corpo] art. 15 n.º 5 through `Ordens.lappMandateOk`
  (careers = list of mandate durations in months): 3 years renewable once is inside the frame.
* Art. 16 n.º 4: "inferior a 20 %" of the electorate = `5 * lessRepresented < electorate`; the 40 %
  test is `Ordens.genderOk` applied to the *elected* persons (the text speaks of "pessoas eleitas").
* Art. 16-A n.º 1 b): 24 days = 48 half-days per year. N.º 2 gives "24 faltas justificadas" with no
  period; modelled per year (reading). N.º 4 "logo que ... convocadas" is a `Bool` input.
* Art. 18: the DB shows two versions of n.ºs 1–2 (pre- and post-2024 text) in one fragment (DB
  artefact); the later text is formalized (no accumulation "independentemente da sua natureza"; n.º 2
  revoked). N.º 7 "até um ano antes" = the vacancy falls within the 12 months before the ordinary
  election (inclusive) → no intercalary election.
* Art. 19: three regional sections (art. 2 n.º 1, read in the DB: Norte, Centro, Sul e regiões
  autónomas). The proportional method is not specified: only the hard constraints are encoded (total 30,
  cap 50 %, the two island delegates inside the Sul delegation, n.º 5).
* Arts. 22 n.º 1 e) / 64 n.º 2 "maioria absoluta": the base (votes cast vs. delegates) is an input.
  Art. 28-A n.º 6: absolute majority of the 12 elected voting members (reading).
* Art. 23 n.º 4 / 58 n.º 1: signatures per section; no section above 2/3 of all signatories.
* Art. 27 n.º 2 = `Ordens.crp126` (more than half of valid votes, blank and null excluded).
* Art. 54 n.º 3: D'Hondt implemented (`dhondt`); ties go to the earlier list (the text is silent).
* Art. 56 n.º 2 = `Ordens.binding` (same words as Lei 2/2013 [corpo] art. 21 n.º 5, read in the DB).
* Art. 94: n.º 4 fixes the start of the n.º 1 period (n.º 1 "prática do ato" for a permanent infraction
  is read as its cessation). Two readings of n.º 2 (`CrimReading`): the longer criminal period displaces
  only the 5 years of n.º 1, or also the 1-year limit of n.º 5 ("apenas prescreve após o decurso deste
  último prazo"); they differ (`crim_readings_differ`). N.ºs 6–8: suspended days are added; an
  interruption restarts the period (reading).
* Art. 100 n.º 1 c): DL 433/1982 [corpo] art. 17 (read in the DB): singular 3,74 €–3 740,98 €; colectiva
  maximum 44 891,81 € (no minimum stated for colectivas: modelled as > 0); negligence maxima 1 870,49 € /
  22 445,91 € (n.º 3). Since art. 100 n.º 4 applies the fine to "negligência grave", whether the negligence
  maxima apply is a reading (`FineReading`, `fine_readings_differ`).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Notes (not findings)
* `quota_matches_lapp`: art. 100 n.ºs 6–7 reproduce Lei 2/2013 [corpo] art. 18 n.ºs 4–5 exactly.
* `seniority_within_lapp`, `pharm_within_lapp`, `supervisory_split`: art. 27 n.º 1 (10 years), art. 16
  n.º 1 and art. 28-A n.º 2 (6/6/3) are within Lei 2/2013 arts. 16 n.º 2, 15 n.º 5 and 15-A n.º 3.
* Art. 16 n.º 4 asks the *lists* to "assegurar" a proportion of *elected* persons; for a single seat or
  three seats it can never hold (`single_seat_gender_infeasible`, via `Ordens.gender_feasible_iff`) and
  with proportional lists (art. 28-A n.º 3) the elected mix depends on votes. Drafting issue, harmless
  where lists are closed and whole.
* Art. 19: the 50 % cap means Norte + Centro always get at least 15 of 30 delegates
  (`cap_guarantees_half_to_others`), whatever the membership.
* Art. 54 n.º 1 with arts. 23 n.º 3 / 42 n.º 3: a delegate-electing regional assembly fits iff the AG
  meeting is at least 10 days after its convocation (`delegate_schedule_iff`); the 15-day AG notice
  always leaves room (`ag_notice_leaves_room`).
* Art. 54 n.º 1 elects AG delegates per meeting, while art. 16 n.º 1 gives every organ a 3-year mandate
  and Lei 2/2013 [corpo] art. 15 n.º 7 requires the assembleia representativa to be elected by
  "sufrágio universal, direto, secreto e periódico". Whether the AG is that assembly and whether per-meeting
  election by the regional assemblies satisfies it is a legal qualification, not decidable here.
* Art. 58 n.º 2 (legality opinion by the conselho jurisdicional nacional) adds to, and does not replace,
  art. 28-B f) (prior opinion of the conselho de supervisão, the organ Lei 2/2013 art. 21 n.º 4 names).
* Art. 18 n.º 3 is subsumed by n.º 1 (no two offices at all). Art. 7 n.º 4: the consequence of not
  revalidating the cédula is not stated (n.º 3 makes it lapse only on cancellation).

## Left out
Decreto art. 3 n.ºs 1, 4 (continuity of organs/name); arts. 10 n.ºs 1–2, 13 n.ºs 3–5 (revoked), 16 n.ºs
2–3, 18 n.ºs 4 a)–d) as judgment facts only, 18 n.º 5, 19 n.ºs 4, 6, 21 n.º 2, 22 n.º 1 b)–d), f)–j),
n.ºs 2–3, 23 n.ºs 1–2, 28-A n.ºs 1, 3–5, 28-D n.º 1 a), d)–f), n.º 2, 42 n.ºs 1–2, 54 n.º 2, 56 n.º 1, 64
n.ºs 1, 3, 70 n.ºs 2–3, 100 n.ºs 2–5, 8, 11 (qualitative grading of faults).
-/

namespace Law.Acts.Lei_131_2015.P014

open Law
open Law.Profissoes
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- Same day `n` months later, clamped to the last day of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` happens at most `k` calendar days after `trigger`. -/
def withinDays (trigger act : Date) (k : Nat) : Prop := act.toDays ≤ trigger.toDays + k

/-- Notice of at least `k` days between convocation and meeting. -/
def noticeOk (convocation meeting : Date) (k : Nat) : Prop := convocation.toDays + k ≤ meeting.toDays

/-! ## Decreto -/

/-- Source: Lei 131/2015 [decreto] art. 6 (vigor 1900-01-01). Entry into force 30 days after publication
(DR n.º 173/2015, 2015-09-04). -/
def entryIntoForce : Date := Date.addDays ⟨2015, 9, 4⟩ 30

example : entryIntoForce = ⟨2015, 10, 4⟩ := by decide

/-- Source: Lei 131/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The Order approves the regulations
of its Estatuto within 180 days of entry into force. -/
def regulationsOnTime (approval : Date) : Prop := withinDays entryIntoForce approval 180

/-- Source: Lei 131/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). An old regulation of the Order stays
in force until the new regulation is approved, if not contrary to the Estatuto. -/
def oldRegulationApplies (contraryToEstatuto newApproved : Bool) : Bool :=
  !contraryToEstatuto && !newApproved

theorem regulations_deadline : Date.addDays entryIntoForce 180 = ⟨2016, 4, 1⟩ := by decide +kernel

/-! ## Art. 7 — inscription and cédula -/

/-- Source: Lei 131/2015 [anexo2] art. 7 n.º 2 (vigor 2024-03-01). Inscription or revalidation may be
refused only for lack of the access requirements of the Estatuto. -/
def refusalLawful (meetsRequirements : Bool) : Bool := !meetsRequirements

/-- Source: Lei 131/2015 [anexo2] art. 7 n.º 1 (vigor 2024-03-01). A refused candidate may appeal to the
direção nacional. -/
def mayAppeal (refused : Bool) : Bool := refused

/-- Source: Lei 131/2015 [anexo2] art. 7 n.ºs 3–4 (vigor 2024-03-01). The cédula lapses on cancellation
of the inscription; it is revalidated every five years (date of the next revalidation). -/
def cedulaLapsed (inscriptionCancelled : Bool) : Bool := inscriptionCancelled

def nextRevalidation (lastIssueOrRevalidation : Date) : Date := addMonths lastIssueOrRevalidation 60

/-- Source: Lei 131/2015 [anexo2] art. 7 n.º 4 (vigor 2024-03-01). Revalidation is granted iff the
requirements that justified issue still hold. -/
def revalidationGranted (requirementsStillMet : Bool) : Bool := requirementsStillMet

/-! ## Arts. 10 and 13 — EU professionals and foreign organisations -/

/-- Source: Lei 131/2015 [anexo2] art. 10 n.º 3 (vigor 2024-03-01). If the membership in an associative
organisation arises after the recognition request, it is identified to the Order within 60 days. -/
def lateIdentificationOk (fact identification : Date) : Prop := withinDays fact identification 60

/-- Source: Lei 131/2015 [anexo2] art. 13 n.ºs 1–2 (vigor 2024-03-01). A permanent representation of an
EU/EEA professional organisation is equated to a sociedade de farmacêuticos iff its manager is a
professional and the voting capital belongs mainly to professionals (or to organisations held by them);
without share capital, the majority of voting rights replaces the capital test. -/
def equatedToSociety (managerIsProfessional hasShareCapital votingCapitalMajority
    votingRightsMajority : Bool) : Bool :=
  managerIsProfessional && (if hasShareCapital then votingCapitalMajority else votingRightsMajority)

/-! ## Art. 16 — mandates and elections -/

/-- Source: Lei 131/2015 [anexo2] art. 16 n.º 1 (vigor 2024-03-01). Mandates of three years (36 months),
renewable only once. -/
def pharmMandateOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 36

theorem pharm_within_lapp (c : List Nat) (h : pharmMandateOk c) : Ordens.lappMandateOk c :=
  ⟨h.1, fun d hd => Nat.le_trans (h.2 d hd) (by decide)⟩

/-- Source: Lei 131/2015 [anexo2] art. 16 n.º 4 (vigor 2024-03-01). At least 40 % of the elected persons
of each sex (`w` women among `n` elected), unless the less represented sex is below 20 % of the
electorate. -/
def genderRuleOk (n w lessRepresented electorate : Nat) : Prop :=
  5 * lessRepresented < electorate ∨ Ordens.genderOk n w

theorem single_seat_gender_infeasible (w lr e : Nat) (h : ¬ 5 * lr < e) :
    ¬ genderRuleOk 1 w lr e ∧ ¬ genderRuleOk 3 w lr e := by
  have h1 : ¬ Ordens.genderFeasible 1 := by rw [Ordens.gender_feasible_iff]; decide
  have h3 : ¬ Ordens.genderFeasible 3 := by rw [Ordens.gender_feasible_iff]; decide
  refine ⟨?_, ?_⟩
  · intro hg; rcases hg with hg | hg
    · exact h hg
    · exact h1 ⟨w, hg⟩
  · intro hg; rcases hg with hg | hg
    · exact h hg
    · exact h3 ⟨w, hg⟩

/-! ## Art. 16-A — working conditions of organ members -/

/-- Source: Lei 131/2015 [anexo2] art. 16-A n.º 1 b) (vigor 1900-01-01). Executive members who are
employees have a credit of 24 working days a year, usable in half-days (48 half-days). -/
def creditUseOk (employee : Bool) (halfDaysUsedThisYear : Nat) : Prop :=
  employee = true ∧ halfDaysUsedThisYear ≤ 2 * 24

/-- Source: Lei 131/2015 [anexo2] art. 16-A n.º 1 a) (vigor 1900-01-01). Unpaid leave up to the length
of the mandate (months). -/
def unpaidLeaveOk (employee : Bool) (leaveMonths mandateMonths : Nat) : Prop :=
  employee = true ∧ leaveMonths ≤ mandateMonths

/-- Source: Lei 131/2015 [anexo2] art. 16-A n.º 2 (vigor 1900-01-01). Non-executive members: 24 justified
absences, counted as effective service except for pay. -/
def absencesOk (absencesUsed : Nat) : Prop := absencesUsed ≤ 24

/-- Source: Lei 131/2015 [anexo2] art. 16-A n.ºs 1 b), 2 (vigor 1900-01-01). Whether the time off is paid:
the executive credit counts "para todos os efeitos"; non-executive absences not for pay. -/
def timeOffPaid (executive : Bool) : Bool := executive

/-- Source: Lei 131/2015 [anexo2] art. 16-A n.º 4 (vigor 1900-01-01). The Order notifies the employer at
least five days ahead, or, for extraordinary meetings, as soon as they are convened. -/
def employerNoticeOk (extraordinary promptlyAfterConvocation : Bool) (communication activity : Date) :
    Prop :=
  if extraordinary then promptlyAfterConvocation = true else noticeOk communication activity 5

/-! ## Art. 18 — accumulation, incompatibilities, vacancies -/

/-- Source: Lei 131/2015 [anexo2] art. 18 n.º 1 (vigor 2024-03-01). No elected member holds two offices
in the same mandate, whatever their nature. -/
def accumulationOk (officesHeld : Nat) : Prop := officesHeld ≤ 1

inductive Fn | executive | disciplinary | fiscal | supervision
  deriving DecidableEq, Repr

/-- Source: Lei 131/2015 [anexo2] art. 18 n.º 3 (vigor 2024-03-01). Executive, disciplinary, fiscal and
supervisory functions are mutually incompatible. -/
def fnsCompatible (a b : Fn) : Bool := a == b

/-- Source: Lei 131/2015 [anexo2] art. 18 n.º 4 (vigor 2024-03-01). External incompatibilities: public
service management, union/employer association organs, interest associations with conflicts, higher
management of pharmacy schools. -/
def externallyCompatible (publicManager unionOrEmployerOrgan conflictingAssociation schoolManager : Bool) :
    Bool :=
  !(publicManager || unionOrEmployerOrgan || conflictingAssociation || schoolManager)

inductive VacantOffice | pmag | bastonario | other
  deriving DecidableEq, Repr

/-- An intercalary election is held for the president of the AG table and the bastonário always; for
other seats only if the vacancy breaks the quorum and does not fall in the year before the ordinary
election, counted back from it, first day included (then the bastonário appoints interim members).

Source: Lei 131/2015 [anexo2] art. 18 n.ºs 6–8 (vigor 2024-03-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def intercalaryElection (o : VacantOffice) (quorumLost : Bool) (vacancy ordinary : Date) : Prop :=
  match o with
  | .pmag | .bastonario => True
  | .other => quorumLost = true ∧ vacancy < mesesAntes ordinary 12

/-- Source: Lei 131/2015 [anexo2] art. 18 n.º 8 (vigor 2024-03-01), with DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01): election within six months, ending on the corresponding day (or last day of the
month). -/
def specialElectionDeadline (vacancy : Date) : Date := addMonths vacancy 6

theorem other_seat_last_year_no_election (q : Bool) :
    ¬ intercalaryElection .other q ⟨2026, 1, 15⟩ ⟨2026, 12, 1⟩ := by
  cases q <;> simp only [intercalaryElection] <;> decide

/-- Ordinary election on 29 February 2028: the year before starts on 28 February 2027, and a vacancy
of that day no longer leads to an intercalary election. -/
example :
    ¬ intercalaryElection .other true ⟨2027, 2, 28⟩ ⟨2028, 2, 29⟩ ∧
    intercalaryElection .other true ⟨2027, 2, 27⟩ ⟨2028, 2, 29⟩ := by
  simp only [intercalaryElection]; decide

/-! ## Art. 19 — composition of the AG -/

structure Alloc where
  norte : Nat
  centro : Nat
  sul : Nat
  deriving Repr

/-- Source: Lei 131/2015 [anexo2] art. 19 n.ºs 1, 3, 5 (vigor 1900-01-01). 30 delegates; no regional
assembly elects more than 50 %; the Azores and Madeira delegates (one each) sit in the Sul delegation. -/
def allocationOk (a : Alloc) : Prop :=
  a.norte + a.centro + a.sul = 30 ∧ 2 * a.norte ≤ 30 ∧ 2 * a.centro ≤ 30 ∧ 2 * a.sul ≤ 30 ∧ 2 ≤ a.sul

theorem cap_guarantees_half_to_others (a : Alloc) (h : allocationOk a) : 15 ≤ a.norte + a.centro := by
  unfold allocationOk at h; omega

/-! ## Arts. 21, 23, 42 — meetings -/

/-- Source: Lei 131/2015 [anexo2] art. 21 n.ºs 1, 3 (vigor 1900-01-01). National plenaries: convened by
the PMAG (own initiative or at the request of the bastonário or direção nacional), announced in two
national dailies at least 15 days ahead; their proposals are only consultative. -/
def plenaryConvocationOk (byPmag : Bool) (dailies : Nat) (announcement meeting : Date) : Prop :=
  byPmag = true ∧ 2 ≤ dailies ∧ noticeOk announcement meeting 15

/-- Source: Lei 131/2015 [anexo2] art. 23 n.º 4 (vigor 1900-01-01) and art. 58 n.º 1 (vigor 1900-01-01).
A members' requisition: at least `pct` % of the effective members sign, and no section holds more than
two thirds of the signatories (`sigs` = signatures per section). -/
def requisitionOk (pct members : Nat) (sigs : List Nat) : Prop :=
  100 * Ordens.sumL sigs ≥ pct * members ∧ ∀ s ∈ sigs, 3 * s ≤ 2 * Ordens.sumL sigs

theorem single_section_requisition_impossible (pct members s : Nat) (hp : 0 < pct) (hm : 0 < members) :
    ¬ requisitionOk pct members [s] := by
  intro ⟨h1, h2⟩
  have := h2 s (by simp)
  simp only [Ordens.sumL] at h1 this
  have : 0 < pct * members := Nat.mul_pos hp hm
  omega

/-- Source: Lei 131/2015 [anexo2] art. 23 n.ºs 3–5 (vigor 1900-01-01). AG meetings: convened by the PMAG
on his initiative, at the request of the direção nacional or of regional directions, or by a 5 %
requisition; at least 15 days' notice, in the form of art. 21 n.º 3 (two dailies). -/
def agConvocationOk (pmagOrDN regionalRequest : Bool) (members : Nat) (sigs : List Nat) (dailies : Nat)
    (announcement meeting : Date) : Prop :=
  (pmagOrDN = true ∨ regionalRequest = true ∨ requisitionOk 5 members sigs) ∧
    2 ≤ dailies ∧ noticeOk announcement meeting 15

/-- Source: Lei 131/2015 [anexo2] art. 42 n.ºs 3, 5 (vigor 1900-01-01). Regional assembly: at least five
days' notice; by the PMAG, the regional direction, ≥ 5 % of the section members, the AG president or
the direção nacional; announced in one national and one regional daily. -/
def raConvocationOk (organRequest : Bool) (sectionMembers requesters : Nat) (nationalDaily regionalDaily : Bool)
    (announcement meeting : Date) : Prop :=
  (organRequest = true ∨ 100 * requesters ≥ 5 * sectionMembers) ∧ nationalDaily = true ∧
    regionalDaily = true ∧ noticeOk announcement meeting 5

/-- Source: Lei 131/2015 [anexo2] art. 42 n.º 4 (vigor 1900-01-01). A meeting requested by members takes
place only with at least two thirds of the requesters present. -/
def requestedMeetingHeld (requesters present : Nat) : Prop := 3 * present ≥ 2 * requesters

/-! ## Art. 22 / 64 / 70 — AG competences, fees, annual report -/

/-- Source: Lei 131/2015 [anexo2] art. 22 n.º 1 a) (vigor 2024-03-01). Report and accounts (of year
`y - 1`) voted by 31 March of `y`; budget for year `y` voted by the end of `y - 1`. -/
def accountsOnTime (y : Nat) (vote : Date) : Prop := vote ≤ ⟨y, 3, 31⟩
def budgetOnTime (y : Nat) (vote : Date) : Prop := vote ≤ ⟨y - 1, 12, 31⟩

/-- Source: Lei 131/2015 [anexo2] art. 22 n.º 1 e) (vigor 2024-03-01) and art. 64 n.º 2 (vigor
1900-01-01). Fees approved by absolute majority on a proposal of the direção nacional (`base`: votes
cast or delegates, a reading). -/
def feesApproved (dnProposal : Bool) (favour base : Nat) : Prop := dnProposal = true ∧ 2 * favour > base

/-- Source: Lei 131/2015 [anexo2] art. 70 n.º 1 (vigor 1900-01-01). Annual report to the Assembleia da
República and the Government by 31 March. -/
def annualReportOnTime (y : Nat) (submission : Date) : Prop := submission ≤ ⟨y, 3, 31⟩

/-! ## Art. 27 — bastonário -/

/-- Source: Lei 131/2015 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). Eligible with at least 10 years of
practice on the election date. -/
def bastonarioEligible (yearsPractice : Nat) : Prop := 10 ≤ yearsPractice

theorem seniority_within_lapp (r : Bool) : 10 ≤ Ordens.lappCap r .bastonario := by cases r <;> decide

/-- Source: Lei 131/2015 [anexo2] art. 27 n.º 2 (vigor 1900-01-01). Elected with more than half of the
votes cast, blank and null not counting. -/
def bastonarioElected (w : Nat) (others : List Nat) : Prop := Ordens.crp126 w others

/-- Source: Lei 131/2015 [anexo2] art. 27 n.º 3 (vigor 1900-01-01). Second round within 21 days between
the two most voted candidates that have not withdrawn. -/
def runoffOnTime (firstRound runoff : Date) : Prop := withinDays firstRound runoff 21

theorem runoff_decisive (a c : Nat) (h : a ≠ c) : bastonarioElected a [c] ∨ bastonarioElected c [a] := by
  unfold bastonarioElected Ordens.crp126; simp [Ordens.sumL]; omega

/-! ## Art. 28-A / 28-D — supervisory council, provedor -/

/-- Source: Lei 131/2015 [anexo2] art. 28-A n.º 2 (vigor 1900-01-01). 15 voting members: 6 pharmacists,
6 academics, 3 co-opted personalities. -/
def supervisoryComposition : Nat × Nat × Nat := (6, 6, 3)

theorem supervisory_split : Ordens.splitOk 15 6 6 3 := by unfold Ordens.splitOk; decide

/-- Source: Lei 131/2015 [anexo2] art. 28-A n.º 6 (vigor 1900-01-01). Co-option by absolute majority of
the 12 elected members. -/
def cooptOk (favour : Nat) : Prop := 2 * favour > 6 + 6

/-- Source: Lei 131/2015 [anexo2] art. 28-A n.º 7 (vigor 1900-01-01). The president is chosen among the
members not inscribed in the Order. -/
def presidentEligible (inscribed : Bool) : Bool := !inscribed

/-- Source: Lei 131/2015 [anexo2] art. 28-D n.º 1 b)–c) (vigor 1900-01-01). The provedor appraises
complaints within 15 days. -/
def complaintHandledOnTime (received decided : Date) : Prop := withinDays received decided 15

/-! ## Art. 54 — election of AG delegates -/

/-- Source: Lei 131/2015 [anexo2] art. 54 n.º 1 (vigor 2024-03-01), day numbers: regional assembly at least
five days before the AG meeting; it needs five days' notice (art. 42 n.º 3) from the AG convocation. -/
def delegateScheduleOk (agConvocation ra agMeeting : Nat) : Prop :=
  agConvocation + 5 ≤ ra ∧ ra + 5 ≤ agMeeting

theorem delegate_schedule_iff (c m : Nat) : (∃ r, delegateScheduleOk c r m) ↔ c + 10 ≤ m := by
  constructor
  · intro ⟨r, h1, h2⟩; omega
  · intro h; exact ⟨c + 5, by omega, by omega⟩

theorem ag_notice_leaves_room (c m : Nat) (h : c + 15 ≤ m) : ∃ r, delegateScheduleOk c r m :=
  (delegate_schedule_iff c m).2 (by omega)

/-- Index of the largest D'Hondt quotient `v / (s + 1)`; ties go to the earlier list. -/
def bestIdx : List (Nat × Nat) → Nat → Nat → Nat → Nat → Nat
  | [], _, best, _, _ => best
  | (v, s) :: rest, i, best, bv, bs =>
    if v * (bs + 1) > bv * (s + 1) then bestIdx rest (i + 1) i v s else bestIdx rest (i + 1) best bv bs

/-- Source: Lei 131/2015 [anexo2] art. 54 n.º 3 (vigor 2024-03-01). Seats per list by the D'Hondt method. -/
def dhondt (votes : List Nat) : Nat → List Nat
  | 0 => votes.map (fun _ => 0)
  | k + 1 =>
    let s := dhondt votes k
    let i := bestIdx (votes.zip s) 0 0 0 0
    s.set i (s.getD i 0 + 1)

example : dhondt [100, 80, 30, 20] 8 = [4, 3, 1, 0] := by decide

/-- Source: Lei 131/2015 [anexo2] art. 54 n.ºs 1, 4–5 (vigor 2024-03-01). A candidate is a member of the
section, on at most one list, and not a member of the Order's organs. -/
def delegateCandidateOk (sectionMember : Bool) (lists : Nat) (organMember : Bool) : Prop :=
  sectionMember = true ∧ lists ≤ 1 ∧ organMember = false

/-! ## Arts. 56, 58, 60 — referendum -/

/-- Source: Lei 131/2015 [anexo2] art. 56 n.º 2 (vigor 2024-03-01). Binding if more than half of the
members vote, or more than 66 % yes with participation above 40 %. -/
def referendumBinding (members voters yes : Nat) : Prop := Ordens.binding members voters yes

theorem binding_needs_40pct (m v y : Nat) (h : referendumBinding m v y) : 100 * v > 40 * m := by
  unfold referendumBinding Ordens.binding at h; omega

/-- Source: Lei 131/2015 [anexo2] art. 58 n.ºs 1–2 (vigor 1900-01-01). Initiative of the PMAG at the
request of the direção nacional or of ≥ 20 % of effective members (≤ 2/3 from one section); the conselho
jurisdicional nacional must give its opinion on legality. -/
def referendumInitiativeOk (dnRequest : Bool) (members : Nat) (sigs : List Nat) (cjnOpinion : Bool) : Prop :=
  (dnRequest = true ∨ requisitionOk 20 members sigs) ∧ cjnOpinion = true

/-- Source: Lei 131/2015 [anexo2] art. 60 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. No referendum convened from three months before the elections
until the organs take office, except for colleges of specialty. -/
def referendumConvocationAllowed (college : Bool) (d election posse : Date) : Prop :=
  college = true ∨ ¬ (mesesAntes election 3 ≤ d ∧ d ≤ posse)

/-- Elections on 31 May: no referendum may be convened on 28 February, and one may be on the 27th.
-/
example :
    ¬ referendumConvocationAllowed false ⟨2026, 2, 28⟩ ⟨2026, 5, 31⟩ ⟨2026, 6, 30⟩ ∧
    referendumConvocationAllowed false ⟨2026, 2, 27⟩ ⟨2026, 5, 31⟩ ⟨2026, 6, 30⟩ := by
  unfold referendumConvocationAllowed
  decide

/-! ## Art. 94 — prescription -/

inductive InfrKind | instantaneous | continued | permanent
  deriving DecidableEq, Repr

/-- Source: Lei 131/2015 [anexo2] art. 94 n.ºs 1, 3–4 (vigor 2024-03-01). Start of the period: practice,
last act, or cessation. -/
def periodStart : InfrKind → (practice lastAct cessation : Date) → Date
  | .instantaneous, p, _, _ => p
  | .continued, _, l, _ => l
  | .permanent, _, _, c => c

/-- Source: Lei 131/2015 [anexo2] art. 94 n.ºs 1–2 (vigor 2024-03-01). Five years, or the longer criminal
limitation period (`criminalYears`, 0 if not a crime). -/
def prescriptionYears (criminalYears : Nat) : Nat := max 5 criminalYears

inductive CrimReading | onlyN1 | alsoN5
  deriving DecidableEq, Repr

/-- Source: Lei 131/2015 [anexo2] art. 94 n.ºs 1, 2, 5 (vigor 2024-03-01). The disciplinary procedure is
prescribed at `instauration` if it comes after the n.º 1/2 term, or more than one year after the
competent organ's knowledge (n.º 5) — unless, under reading `alsoN5`, a longer criminal period applies. -/
def prescribed (r : CrimReading) (start knowledge instauration : Date) (criminalYears : Nat) : Prop :=
  addMonths start (12 * prescriptionYears criminalYears) < instauration ∨
    (addMonths knowledge 12 < instauration ∧ ¬ (r = .alsoN5 ∧ 5 < criminalYears))

theorem crim_readings_differ :
    prescribed .onlyN1 ⟨2020, 1, 1⟩ ⟨2020, 1, 1⟩ ⟨2023, 1, 1⟩ 10 ∧
      ¬ prescribed .alsoN5 ⟨2020, 1, 1⟩ ⟨2020, 1, 1⟩ ⟨2023, 1, 1⟩ 10 := by
  unfold prescribed prescriptionYears; decide

/-- Source: Lei 131/2015 [anexo2] art. 94 n.ºs 6–8 (vigor 2024-03-01). Running period: restarts at the last
interrupting notification (instauration, accusation); days of suspension pending criminal proceedings
are added. Returns the last day number of the period. -/
def periodEnd (start : Date) (lastInterruption : Option Date) (years suspendedDays : Nat) : Nat :=
  (addMonths (lastInterruption.getD start) (12 * years)).toDays + suspendedDays

theorem permanent_starts_at_cessation (p l c : Date) : periodStart .permanent p l c = c := rfl

/-! ## Art. 100 — disciplinary sanctions -/

inductive Sanction
  | advertencia | repreensao | multa (cents : Int) | suspensao (months : Nat) | expulsao
  deriving Repr

def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .repreensao => 1 | .multa _ => 2 | .suspensao _ => 3 | .expulsao => 4

inductive FineReading | generalMax | negligenceMax
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 17 n.ºs 1–3 (vigor 2002-01-01). Coima frame: singular 3,74 €–3 740,98 €,
colectiva up to 44 891,81 €; negligence maxima 1 870,49 € / 22 445,91 €. -/
def rgcoMax (r : FineReading) (colectiva : Bool) : Int :=
  match r, colectiva with
  | .generalMax, false => 374098 | .generalMax, true => 4489181
  | .negligenceMax, false => 187049 | .negligenceMax, true => 2244591

def rgcoMin (colectiva : Bool) : Int := if colectiva then 1 else 374

/-- Source: Lei 131/2015 [anexo2] art. 100 n.º 1 (vigor 2024-03-01). Valid sanctions: fine within the RGCO
limits; suspension up to 15 years (180 months). -/
def Sanction.valid (r : FineReading) (colectiva : Bool) : Sanction → Prop
  | .multa c => rgcoMin colectiva ≤ c ∧ c ≤ rgcoMax r colectiva
  | .suspensao m => 1 ≤ m ∧ m ≤ 180
  | _ => True

theorem fine_readings_differ :
    (Sanction.multa 200000).valid .generalMax false ∧ ¬ (Sanction.multa 200000).valid .negligenceMax false := by
  simp only [Sanction.valid, rgcoMax, rgcoMin]; decide

/-- Source: Lei 131/2015 [anexo2] art. 100 n.ºs 6–7 (vigor 2024-03-01). Suspension for unpaid fees only if
culpable, unpaid for more than 12 months, and not voluntarily paid. -/
def quotaSuspension (culpable : Bool) (unpaidSince today : Date) (paidVoluntarily : Bool) : Prop :=
  culpable = true ∧ Law.Prazos.addMonths unpaidSince 12 < today ∧ paidVoluntarily = false

theorem quota_matches_lapp (c : Bool) (s t : Date) (p : Bool) :
    quotaSuspension c s t p ↔ Ordens.lappQuotaSusp c s t ∧ p = false := by
  unfold quotaSuspension Ordens.lappQuotaSusp; exact and_assoc.symm

/-- Source: Lei 131/2015 [anexo2] art. 100 n.º 9 (vigor 2024-03-01). For free provision of services,
suspension and expulsion take the form of a temporary or definitive interdiction. -/
def asInterdiction (freeProvision : Bool) (s : Sanction) : Bool := freeProvision && decide (3 ≤ s.rank)

/-- Source: Lei 131/2015 [anexo2] art. 100 n.º 10 (vigor 2024-03-01). A sanction more serious than
repreensão registada removes an office-holder from office immediately. -/
def removedFromOffice (holdsOffice : Bool) (s : Sanction) : Bool := holdsOffice && decide (1 < s.rank)

theorem fine_removes_office (c : Int) : removedFromOffice true (.multa c) = true := rfl

end Law.Acts.Lei_131_2015.P014
