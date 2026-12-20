import Law.Common

/-!
# Lei n.º 19/80 (Estatuto da Carreira Docente Universitária, amendments to DL 448/79) — batch 001

Contexts: `decreto` (art. 1, which restates the amended articles of the 1979 statute) and `anexo` (the consolidated
statute: arts. 5, 10, 11, 12, 14, 15, 16, 18, 19, 20, 21, 22, 24, 25, 26, 27, 28, 30, 32, 33, 34, 35, 36).

## Formalized
* anexo arts. 10 (transfer), 11 and 12 (recruitment of auxiliares and assistentes), 14 and 15 (visiting and invited
  professors, votes, cap of one third), 16 (assistentes convidados), 18 (candidatures by 31 March), 19 (initial terms),
  20 (report, 90 days, opinion 30 days, extension for public-interest functions), 21 (majority of catedráticos,
  8 days), 22 (effect, second term, notification 30 days before the end, appeal), 24 (report 30 days before each
  quinquennium), 25 (auxiliares), 26 (assistentes: 6 years + 1 biénio, extension, automatic contract as auxiliar),
  27 (dispensation: 6 months, max 3 years, 2 years served), 28 (placement in the carreira técnica superior),
  30, 32, 33 (contract durations and renewals), 34 (staff outside the quadro), 35 (90 days to regularise),
  36 (the only grounds for rescission).
* decreto art. 1: the passages of the amended articles that state a figure or a condition and do not already appear in
  the anexo articles above: weekly teaching hours (6 to 9; monitors 6), supplementary remuneration of 35 %,
  exclusive-dedication subsidy and its repayment, admission to the contest for assistentes estagiários, the
  transitional curriculum assessment (30, 8, 60, 30 and 30 day periods, jury of 3 to 5, who may speak), counting of time
  for associados, assistentes with 8 years, equiparados, doctorate processes in progress, first meeting of the jury.
  The restatements of arts. 10, 11, 12, 15, 21, 24, 25, 26, 27, 28 are the same text as the anexo and are modelled once, there.

## Modelling choices and readings
* Votes: "dois terços dos membros" is `3 * favour >= 2 * members` and "maioria absoluta" is `2 * favour > members`,
  where `members` is the number "em exercício efectivo de funções" (given as an input).
* Dates: `Law.Date`; day periods are calendar days (`addDays`/`subDays`); month and year periods use `addMonths`
  (the day is cut to the length of the month). Where the text does not say from when a period runs, the trigger date is an input.
* Open-textured facts ("reconhecida competência", "motivo ponderoso", "valor científico ou pedagógico",
  "fase adiantada") are `Bool` inputs.
* Anexo art. 5 is not modelled (see the triage file); art. 20 n.º 3 is modelled as "no specialist at all in the school";
  with exactly one specialist the text is silent and we do not decide.
* Art. 18 n.º 3: no hearing is needed when the candidate indicated no category (nothing to "coincidir").
* Art. 28 n.º 4: "terminado o prazo de assistentes sem efectuarem o doutoramento" is read as every assistant who did
  not obtain the doctorate (including those who failed the tests); the five years run from the end of the term.
* Art. 32 n.º 3: the extension of art. 26 n.º 4 keeps its condition of the full-time option.
* Art. 21 n.º 3 cites "o relatório referido no n.º 2 do artigo anterior"; the report is in n.º 1 of art. 20 (n.º 2 is the
  opinion). We read it as the report and the opinion of art. 20 and do not model the publication.
* Decreto art. 1 (art. 90 n.º 5 of the amended text): the 30 days to appoint the jury are counted from the end of the
  30-day period for submitting the curricula, for every jury "mencionado nos artigos 87.º, 88.º e 89.º".

## Findings
None.

## Observations (not findings)
* `jury_deadline_can_precede_request` (arts. 87 n.º 2 and 90 n.ºs 4 and 5) is not a finding for the
  law in force. The annex of Lei 19/1980 reproduces DL 448/1979, whose arts. 87 to 90 the base marks
  «Revogado pelo/a Artigo 20.º do/a Decreto-Lei n.º 205/2009», from 2009-09-01; the entry of
  Lei 19/1980 does not say so. They were also transitional rules, for the teachers in post at the
  time. The theorem stays as a property of the revoked text; see its docstring.

## Left out
Organisational and procedural clauses without a decidable condition (who designates whom, publication in the
Diário da República, minutes, internal competence), arts. 4, 6, 8, 63, 76, 81, 94, 98, 105 of the amended text, and
references to articles that are not in the batch (arts. 23, 40, 45, 46, 50, 84).
-/

namespace Law.Acts.Lei_19_1980.P001

open Law

/-! ## Helpers -/

/-- `k` days before `t`. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- `n` months after `t`, the day cut to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `n` months before `t`, the day cut to the length of the target month. -/
def subMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- "Dois terços dos membros": at least two thirds of `members` vote in favour. -/
def twoThirds (favour members : Nat) : Bool := decide (3 * favour ≥ 2 * members)

/-- "Maioria absoluta dos membros": more than half of `members` vote in favour. -/
def absoluteMajority (favour members : Nat) : Bool := decide (2 * favour > members)

/-- The staff categories named in the batch. -/
inductive Post
  | catedratico | associado | auxiliar | visitante
  | catedraticoConvidado | associadoConvidado | auxiliarConvidado
  | assistente | assistenteConvidado | assistenteEstagiario | leitor
  deriving DecidableEq, Repr

/-- Where a candidate comes from, for the recruitment articles 11 and 12. -/
inductive PriorPost
  | assistente | assistenteConvidado | auxiliarConvidado | assistenteEstagiario | other
  deriving DecidableEq, Repr

/-- A two-thirds vote is always an absolute majority (when there are members). -/
theorem twoThirds_implies_absoluteMajority (f n : Nat) (hn : 0 < n) (h : twoThirds f n = true) :
    absoluteMajority f n = true := by
  simp [twoThirds, absoluteMajority] at *
  omega

/-- The converse fails: with 10 members, 6 votes are an absolute majority but not two thirds. -/
theorem absoluteMajority_not_twoThirds : absoluteMajority 6 10 = true ∧ twoThirds 6 10 = false := by decide

/-! ## Anexo art. 10 -/

/-- Basis of a request for transfer. -/
inductive TransferBasis
  | otherUniversityOrSchool   -- alínea a)
  | sameSchoolOtherGroup      -- alínea b)
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [anexo] art. 10 n.º 1 e 2 (vigor 1900-01-01). A transfer request is admissible when the requester
is a professor catedrático or associado of the category of the vacancy; on basis b) the requester must attach the
published works on the matter of the vacancy. -/
def transferRequestAdmissible (sameCategoryAsVacancy : Bool) (basis : TransferBasis) (worksAttached : Bool) : Bool :=
  sameCategoryAsVacancy &&
    (match basis with
     | .otherUniversityOrSchool => true
     | .sameSchoolOtherGroup => worksAttached)

/-- Source: Lei 19/1980 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Condition of granting the transfer: favourable opinion of
the consulted school, approved by two thirds of the members of its scientific council. It is necessary, not
sufficient. -/
def transferConditionMet (favourableOpinion : Bool) (favour members : Nat) : Bool :=
  favourableOpinion && twoThirds favour members

/-- Source: Lei 19/1980 [anexo] art. 10 n.º 5 (vigor 1900-01-01). The Minister may, at the request of a member of the
school's own staff who meets the conditions to apply, order the transfer file closed and a contest opened. -/
def ministerMayArchiveAndOpenContest (localStaffQualifies requestedByThatPerson : Bool) : Bool :=
  localStaffQualifies && requestedByThatPerson

/-- With a council of 10, 7 votes meet the condition and 6 do not. -/
theorem transfer_threshold_ten : transferConditionMet true 7 10 = true ∧ transferConditionMet true 6 10 = false := by decide

/-- Without the favourable opinion no number of votes suffices. -/
theorem transfer_needs_opinion (f n : Nat) : transferConditionMet false f n = false := by
  simp [transferConditionMet]

/-! ## Anexo arts. 11 and 12 -/

/-- Source: Lei 19/1980 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Professores auxiliares are recruited from a) assistentes,
assistentes convidados and professores auxiliares convidados with a doctorate, b) other individuals with a doctorate. -/
def recruitableAsAuxiliar (prior : PriorPost) (hasDoctorate : Bool) : Bool :=
  (hasDoctorate && (prior == .assistente || prior == .assistenteConvidado || prior == .auxiliarConvidado)) ||
  (hasDoctorate && !(prior == .assistente || prior == .assistenteConvidado || prior == .auxiliarConvidado))

/-- Source: Lei 19/1980 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Right to be contracted as professor auxiliar once the
doctorate is obtained: assistentes, assistentes convidados, auxiliares convidados, and those who were assistentes or
assistentes convidados less than five years ago (`formerAssistantYearsAgo`), always with at least five years bound to
the school. -/
def auxiliarContractRight (prior : PriorPost) (formerAssistantYearsAgo : Option Nat) (yearsBoundToSchool : Nat)
    (doctorateObtained : Bool) : Bool :=
  doctorateObtained && decide (yearsBoundToSchool ≥ 5) &&
    (prior == .assistente || prior == .assistenteConvidado || prior == .auxiliarConvidado ||
     (match formerAssistantYearsAgo with
      | some y => decide (y < 5)
      | none => false))

/-- Source: Lei 19/1980 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Recruitment of other doctorates as professor auxiliar:
deliberation of the scientific council on a reasoned proposal of the group or department committee. -/
def otherDoctorateRecruitmentValid (councilDeliberated reasonedProposal : Bool) : Bool :=
  councilDeliberated && reasonedProposal

/-- Both limbs of n.º 1 together amount to "has a doctorate": the doctorate is the only recruitment condition. -/
theorem auxiliar_recruitable_iff_doctorate (p : PriorPost) (d : Bool) : recruitableAsAuxiliar p d = d := by
  cases p <;> cases d <;> simp [recruitableAsAuxiliar]

/-- Source: Lei 19/1980 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Assistentes are recruited from a) assistentes
estagiários or convidados with a master's degree, or who after two years in the category passed the pedagogical and
scientific tests; b) other individuals (not in a)) with a master's degree. -/
def recruitableAsAssistente (prior : PriorPost) (hasMaster : Bool) (yearsInCategory : Nat) (passedTests : Bool) : Bool :=
  ((prior == .assistenteEstagiario || prior == .assistenteConvidado) &&
     (hasMaster || (decide (yearsInCategory ≥ 2) && passedTests))) ||
  (!(prior == .assistenteEstagiario || prior == .assistenteConvidado) && hasMaster)

/-- Source: Lei 19/1980 [anexo] art. 12 n.º 2 (vigor 1900-01-01). An assistente estagiário or convidado who meets either
condition of n.º 1 a) has the right to be contracted at once as assistente. -/
def assistenteImmediateRight (prior : PriorPost) (hasMaster : Bool) (yearsInCategory : Nat) (passedTests : Bool) : Bool :=
  (prior == .assistenteEstagiario || prior == .assistenteConvidado) &&
    (hasMaster || (decide (yearsInCategory ≥ 2) && passedTests))

/-- Source: Lei 19/1980 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Recruitment of the individuals of n.º 1 b): deliberation
of the scientific council (or coordinating committee) on a proposal of the group or department committee. -/
def otherAssistenteRecruitmentValid (deliberated proposal : Bool) : Bool := deliberated && proposal

/-- An assistente estagiário with neither a master's degree nor the tests cannot be recruited, and nothing else
(e.g. one year of service) helps. -/
theorem estagiario_without_condition (y : Nat) :
    recruitableAsAssistente .assistenteEstagiario false y false = false := by
  simp [recruitableAsAssistente]

/-! ## Anexo arts. 14, 15 and 16 -/

/-- Source: Lei 19/1980 [anexo] art. 14 n.º 1 e 2 (vigor 1900-01-01). Invitation of a visiting professor: a professor of
recognised competence teaching in a foreign higher-education institution in an analogous area; report signed by at
least two professors of the specialty, approved by two thirds of the members of the scientific council in effective
service, who must first receive the invitee's curriculum vitae. -/
def visitingInvitationValid (recognisedCompetence teachesAbroadAnalogousArea : Bool) (specialistSigners : Nat)
    (favour members : Nat) (cvProvided : Bool) : Bool :=
  recognisedCompetence && teachesAbroadAnalogousArea && decide (specialistSigners ≥ 2) && twoThirds favour members &&
    cvProvided

/-- Source: Lei 19/1980 [anexo] art. 15 n.º 1 e 2 (vigor 1900-01-01). Invitation of a professor convidado: proven merit
(work, or curriculum and competent professional activity); opinions signed by at least three specialists, at most one of
them foreign; approval by the absolute majority of the members in effective service, who first receive the curriculum
vitae. -/
def invitedProfessorInvitationValid (meritProven : Bool) (specialistSigners foreignSigners : Nat) (favour members : Nat)
    (cvProvided : Bool) : Bool :=
  meritProven && decide (specialistSigners ≥ 3) && decide (foreignSigners ≤ 1) && absoluteMajority favour members &&
    cvProvided

/-- Source: Lei 19/1980 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Maximum number of professores catedráticos (or associados)
convidados in a school: one third of the posts of that category in the quadro (`posts / 3`), unless a ministerial
dispatch sets a higher limit. -/
def maxInvitedProfessors (posts : Nat) (ministerialLimit : Option Nat) : Nat :=
  match ministerialLimit with
  | some l => max (posts / 3) l
  | none => posts / 3

/-- "Não pode exceder um terço" is the same as `3 * n ≤ posts` when there is no ministerial limit. -/
theorem invited_cap_iff (posts n : Nat) : n ≤ maxInvitedProfessors posts none ↔ 3 * n ≤ posts := by
  simp [maxInvitedProfessors]
  omega

/-- A ministerial limit never lowers the cap below one third (it applies only if "mais elevado"). -/
theorem invited_cap_never_lowered (posts : Nat) (l : Option Nat) : posts / 3 ≤ maxInvitedProfessors posts l := by
  cases l <;> simp [maxInvitedProfessors]
  omega

/-- Source: Lei 19/1980 [anexo] art. 16 n.º 1 e 3 (vigor 1900-01-01). Assistentes convidados are licenciados with at
least four years of scientific or professional activity in the area; they may also be effective teachers of the
preparatory and secondary levels who hold a licenciatura, under art. 9 of DL 373/77 (`dl373Art9Met`, not in the batch). -/
def assistenteConvidadoEligible (hasLicenciatura : Bool) (yearsActivityInArea : Nat) (effectiveSchoolTeacher dl373Art9Met : Bool) : Bool :=
  (hasLicenciatura && decide (yearsActivityInArea ≥ 4)) || (effectiveSchoolTeacher && hasLicenciatura && dl373Art9Met)

/-- Source: Lei 19/1980 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Recruitment needs a reasoned proposal of the group or
department committee approved by the plenary of the scientific council or its coordinating committee. -/
def assistenteConvidadoRecruitmentValid (reasonedProposal approvedByPlenaryOrCommittee : Bool) : Bool :=
  reasonedProposal && approvedByPlenaryOrCommittee

/-- Invitation of a visiting professor needs a stricter vote than that of an invited professor, but fewer signers. -/
theorem visiting_vote_stricter (f n : Nat) (hn : 0 < n)
    (h : visitingInvitationValid true true 2 f n true = true) :
    invitedProfessorInvitationValid true 3 0 f n true = true := by
  simp [visitingInvitationValid, invitedProfessorInvitationValid] at *
  have := twoThirds_implies_absoluteMajority f n hn h
  simpa using this

/-! ## Anexo art. 18 -/

/-- Source: Lei 19/1980 [anexo] art. 18 n.º 1 (vigor 1900-01-01). A candidature to teach as invited staff is on time if it is
presented by 31 March of the year (the year of the submission date). -/
def candidatureOnTime (submitted : Date) : Bool := decide (submitted ≤ ⟨submitted.y, 3, 31⟩)

/-- Source: Lei 19/1980 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The councils may assess a candidature when service needs
and the merit of the curricula justify it. -/
def candidatureMayBeAssessed (serviceNeedsJustify meritJustifies : Bool) : Bool := serviceNeedsJustify && meritJustifies

/-- Source: Lei 19/1980 [anexo] art. 18 n.º 3 (vigor 1900-01-01). The candidate must be heard in writing when the solution
proposed by the council differs from the category requested (no category requested: no hearing). -/
def candidateMustBeHeard (requested : Option Post) (proposed : Post) : Bool :=
  match requested with
  | some r => decide (r ≠ proposed)
  | none => false

theorem candidature_31_march : candidatureOnTime ⟨2025, 3, 31⟩ = true ∧ candidatureOnTime ⟨2025, 4, 1⟩ = false := by decide

/-! ## Anexo arts. 19 to 22 -/

/-- Source: Lei 19/1980 [anexo] art. 19 n.º 2 e 3 (vigor 1900-01-01). Length in years of the initial nomination: two for
professores catedráticos (except in the case of art. 23, where this article fixes none), five for associados. -/
def initialNominationYears (p : Post) (art23Case : Bool) : Option Nat :=
  match p with
  | .catedratico => if art23Case then none else some 2
  | .associado => some 5
  | _ => none

/-- Length in days of the period from `start` to `stop`. -/
def spanDays (start stop : Date) : Nat := stop.toDays - start.toDays

/-- Source: Lei 19/1980 [anexo] art. 20 n.º 5 (vigor 1900-01-01). Days by which the time to present the report is extended:
the length of the public-interest functions, when recognised by ministerial dispatch and exercised during at least half of
the nomination period; otherwise zero. -/
def reportExtension (termStart termEnd : Date) (publicInterestRecognised : Bool) (publicInterestDays : Nat) : Nat :=
  if publicInterestRecognised && decide (2 * publicInterestDays ≥ spanDays termStart termEnd) then publicInterestDays else 0

/-- Source: Lei 19/1980 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Last day to present the report: 90 days before the end of
the nomination, plus the extension of n.º 5. -/
def reportDeadline (termStart termEnd : Date) (publicInterestRecognised : Bool) (publicInterestDays : Nat) : Date :=
  Date.addDays (subDays termEnd 90) (reportExtension termStart termEnd publicInterestRecognised publicInterestDays)

/-- Source: Lei 19/1980 [anexo] art. 20 n.º 2 (vigor 1900-01-01). The two professores catedráticos of the specialty
designated at the first meeting have 30 days to give their reasoned opinion. -/
def opinionDeadline (designationDate : Date) : Date := Date.addDays designationDate 30

/-- Source: Lei 19/1980 [anexo] art. 20 n.º 2 e 3 (vigor 1900-01-01). Two catedráticos of the specialty give the opinion;
if the school has none of the specialty, the council asks homologous bodies of other universities to designate them. -/
def mustRequestExternalReviewers (specialistCatedraticosInSchool : Nat) : Bool := decide (specialistCatedraticosInSchool = 0)

/-- Source: Lei 19/1980 [anexo] art. 20 n.º 4 (vigor 1900-01-01). The opinion always takes into account the four factors
a) to d). -/
structure OpinionFactors where
  competence : Bool
  publications : Bool
  supervision : Bool
  training : Bool

/-- Source: Lei 19/1980 [anexo] art. 20 n.º 4 (vigor 1900-01-01). The opinion is complete only if all four factors were
considered. -/
def opinionComplete (f : OpinionFactors) : Bool := f.competence && f.publications && f.supervision && f.training

/-- The extension exists only if the functions covered at least half of the period, and then equals their length. -/
theorem extension_only_from_half (s e : Date) (r : Bool) (d : Nat) (h : 0 < reportExtension s e r d) :
    2 * d ≥ spanDays s e ∧ reportExtension s e r d = d := by
  unfold reportExtension at *
  by_cases hc : (r && decide (2 * d ≥ spanDays s e)) = true
  · rw [if_pos hc]
    simp [Bool.and_eq_true] at hc
    exact ⟨hc.2, rfl⟩
  · rw [if_neg hc] at h
    exact absurd h (Nat.lt_irrefl 0)

/-- With a two-year nomination (730 days), 365 days of public-interest functions extend the deadline, 364 do not. -/
theorem extension_half_boundary :
    reportExtension ⟨2025, 1, 1⟩ ⟨2027, 1, 1⟩ true 365 = 365 ∧ reportExtension ⟨2025, 1, 1⟩ ⟨2027, 1, 1⟩ true 364 = 0 := by decide

/-- Source: Lei 19/1980 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Definitive nomination of catedráticos and associados needs a
favourable deliberation by the majority of the professores catedráticos in effective service (only catedráticos vote). -/
def definitiveNominationGranted (favourCatedraticos catedraticosInService : Nat) : Bool :=
  absoluteMajority favourCatedraticos catedraticosInService

/-- Source: Lei 19/1980 [anexo] art. 21 n.º 2 (vigor 1900-01-01). The council sends the Ministry the final report within the
eight days after the deliberation. -/
def finalReportDeadline (deliberation : Date) : Date := Date.addDays deliberation 8

/-- Source: Lei 19/1980 [anexo] art. 21 n.º 3 (vigor 1900-01-01). The conclusions of the report are published together with
the dispatch of nomination only if the decision is favourable. -/
def conclusionsPublished (decisionFavourable : Bool) : Bool := decisionFavourable

/-- A tie is not a majority: with 6 catedráticos, 3 votes do not grant the nomination, 4 do. -/
theorem nomination_tie_fails : definitiveNominationGranted 3 6 = false ∧ definitiveNominationGranted 4 6 = true := by decide

/-- Source: Lei 19/1980 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Definitive nomination takes effect from the day after the
end of the previous nomination. -/
def definitiveNominationEffectiveFrom (previousEnd : Date) : Date := Date.addDays previousEnd 1

/-- What follows a refusal of definitive nomination. -/
inductive DenialConsequence
  | newTermSameLength (years : Nat)
  | notifyAndAppeal
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [anexo] art. 22 n.º 2 e 3 (vigor 1900-01-01). First refusal: a new period of the same length as the
previous nomination; refusal at the end of the second nomination: notification and appeal to the Minister. -/
def denialConsequence (denialsSoFar previousTermYears : Nat) : DenialConsequence :=
  if denialsSoFar ≤ 1 then .newTermSameLength previousTermYears else .notifyAndAppeal

/-- Source: Lei 19/1980 [anexo] art. 22 n.º 3 (vigor 1900-01-01). The notification of the second refusal must be given at
least 30 days before the end of the nomination. -/
def secondDenialNotificationDeadline (termEnd : Date) : Date := subDays termEnd 30

/-- Source: Lei 19/1980 [anexo] art. 22 n.º 3 e 4 (vigor 1900-01-01). The Minister decides the appeal on the opinion of a
jury (as in arts. 45 and 46 of the amended text, depending on the category); if the jury confirms the deliberation the
teacher is placed in the Direcção-Geral de Recrutamento e Formação for transfer to a compatible post, keeping the
salary. If the jury does not confirm it, the text says nothing here. -/
def placedInDirectorate (juryConfirmsDeliberation : Bool) : Bool := juryConfirmsDeliberation

/-- For a nomination ending on 2026-09-30, the report is due by 2026-07-02 and the notification of a second refusal by
2026-08-31: the notification date falls after the report date, so the sequence report, opinion (30 days), deliberation fits. -/
theorem report_then_notification :
    subDays ⟨2026, 9, 30⟩ 90 = ⟨2026, 7, 2⟩ ∧ secondDenialNotificationDeadline ⟨2026, 9, 30⟩ = ⟨2026, 8, 31⟩ := by decide

/-- Counting two successive nominations, a professor catedrático can be refused definitive nomination only after 4 years,
an associado only after 10. -/
theorem years_before_final_denial :
    (initialNominationYears .catedratico false).map (2 * ·) = some 4 ∧
    (initialNominationYears .associado false).map (2 * ·) = some 10 := by decide

/-! ## Anexo arts. 24 to 28 -/

/-- Source: Lei 19/1980 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Even when definitively appointed, catedráticos and associados
present a curricular report at least 30 days before the end of each following quinquennium. -/
def quinquennialReportDeadline (quinquenniumEnd : Date) : Date := subDays quinquenniumEnd 30

/-- Source: Lei 19/1980 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Professores auxiliares are provisionally appointed by a
contract of one quinquennium (five years). -/
def auxiliarProvisionalContractYears : Nat := 5

/-- Source: Lei 19/1980 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Definitive nomination of an auxiliar: deliberation of the
scientific council, following the procedure of art. 20 adapted. -/
def auxiliarDefinitiveNomination (councilFavourable art20ProcedureFollowed : Bool) : Bool :=
  councilFavourable && art20ProcedureFollowed

/-- Source: Lei 19/1980 [anexo] art. 25 n.º 3 (vigor 1900-01-01). A former assistente not definitively nominated as auxiliar is
placed as in art. 22 n.º 4 if he asks within three months (counted from the decision, which is an input). -/
def auxiliarPlacementRight (wasAssistente notNominated : Bool) (decision request : Date) : Bool :=
  wasAssistente && notNominated && decide (request ≤ addMonths decision 3)

/-- Source: Lei 19/1980 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Assistentes are appointed for six years, extendable by one
biénio: 6 years, 8 with the extension. -/
def assistenteContractYears (extended : Bool) : Nat := if extended then 8 else 6

/-- Source: Lei 19/1980 [anexo] art. 26 n.º 2 (vigor 1900-01-01). The extension may be authorised only on a reasoned proposal
of the council, based on the report of the responsible professor, and only if the dissertation is in an advanced phase. -/
def extensionAuthorised (reasonedCouncilProposal professorReport dissertationAdvanced : Bool) : Bool :=
  reasonedCouncilProposal && professorReport && dissertationAdvanced

/-- Source: Lei 19/1980 [anexo] art. 26 n.º 3 (vigor 1900-01-01). When the doctoral tests have been requested the contract
is extended until they are held; otherwise the contract ends at its term (with or without the n.º 2 extension). -/
def contractEndsAtTests (testsRequested : Bool) : Bool := !testsRequested

/-- Source: Lei 19/1980 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Once the tests are passed, or equivalence to the doctorate is
declared, an assistente who opts for the full-time regime is at once contracted as professor auxiliar. -/
def becomesAuxiliar (passedTestsOrEquivalence optsFullTime : Bool) : Bool := passedTestsOrEquivalence && optsFullTime

/-- Source: Lei 19/1980 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Last day to apply for the dispensation: six months before
the end of the academic year. -/
def dispensationRequestDeadline (academicYearEnd : Date) : Date := subMonths academicYearEnd 6

/-- Source: Lei 19/1980 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Right of an assistente, on the Rector's decision, to be
dispensed from teaching to prepare the doctorate: request in time, within the periods of art. 26 n.º 1, at least two years
completed in the category, and a total dispensation of at most three years (36 months, counting the months already used). -/
def dispensationRight (requestDate academicYearEnd : Date) (withinContractPeriod : Bool) (yearsInCategory : Nat)
    (monthsAlreadyDispensed monthsRequested : Nat) : Bool :=
  decide (requestDate ≤ dispensationRequestDeadline academicYearEnd) && withinContractPeriod &&
    decide (yearsInCategory ≥ 2) && decide (monthsAlreadyDispensed + monthsRequested ≤ 36)

/-- Source: Lei 19/1980 [anexo] art. 27 n.º 2 e 4 (vigor 1900-01-01). The dispensation is granted in equal periods and is
renewed only on the council's reasoned information and a report on the progress of the dissertation at the end of each
period. -/
def dispensationRenewed (councilInformationFavourable progressReportPresented : Bool) : Bool :=
  councilInformationFavourable && progressReportPresented

/-- Doctoral tests requested but not passed (`failed`), not requested, or passed. -/
inductive DoctoralStatus
  | notRequested | failed | passed
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [anexo] art. 28 n.º 1 a 4 (vigor 1900-01-01). Guarantee of integration in the carreira técnica superior
at the same salary level, on request: for assistentes who did not request the tests (n.º 1) or failed them (n.º 2);
not for those dispensed for more than one year (more than 12 months) who did not request or failed, unless they meanwhile
disclosed works of scientific or pedagogical value (n.º 3); and, for five years after the end of the term, also for those
who stayed bound to the school full time (n.º 4). `yearsSinceTermEnd = 0` means the request is made at the end of the term. -/
def integrationGuaranteed (requested : Bool) (status : DoctoralStatus) (monthsDispensed : Nat) (valuableWorkDisclosed : Bool)
    (yearsSinceTermEnd : Nat) (stayedFullTime : Bool) : Bool :=
  requested && decide (status ≠ .passed) &&
    (decide (monthsDispensed ≤ 12) || valuableWorkDisclosed) &&
    (decide (yearsSinceTermEnd = 0) || (decide (yearsSinceTermEnd ≤ 5) && stayedFullTime))

/-- A dispensed assistente (more than a year) who failed the tests and disclosed nothing has no guarantee; with one year
or less the same assistente does. -/
theorem integration_exception_n3 :
    integrationGuaranteed true .failed 13 false 0 false = false ∧
    integrationGuaranteed true .failed 12 false 0 false = true ∧
    integrationGuaranteed true .failed 13 true 0 false = true := by decide

/-- The late claim (n.º 4) needs full-time attachment and at most five years; the exception of n.º 3 still applies. -/
theorem integration_late_claim :
    integrationGuaranteed true .notRequested 0 false 5 true = true ∧
    integrationGuaranteed true .notRequested 0 false 6 true = false ∧
    integrationGuaranteed true .notRequested 0 false 3 false = false ∧
    integrationGuaranteed true .notRequested 24 false 3 true = false := by decide

/-- A dispensation of the maximum three years always fits inside the six-year contract after the two years of service the
right requires (and inside the eight with an extension). -/
theorem dispensation_fits_contract : 24 + 36 ≤ 12 * assistenteContractYears false := by decide

/-- An application on 31 March for an academic year ending 30 September is in time; on 1 April it is not. -/
theorem dispensation_deadline_example :
    dispensationRight ⟨2026, 3, 30⟩ ⟨2026, 9, 30⟩ true 2 0 36 = true ∧
    dispensationRight ⟨2026, 4, 1⟩ ⟨2026, 9, 30⟩ true 2 0 36 = false ∧
    dispensationRight ⟨2026, 3, 30⟩ ⟨2026, 9, 30⟩ true 1 0 36 = false ∧
    dispensationRight ⟨2026, 3, 30⟩ ⟨2026, 9, 30⟩ true 3 12 25 = false := by decide

/-! ## Anexo arts. 30 to 36 -/

/-- Source: Lei 19/1980 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Visiting professors are contracted for fixed periods of at
most one year (12 months). -/
def visitingContractValid (months : Nat) : Bool := decide (0 < months) && decide (months ≤ 12)

/-- Source: Lei 19/1980 [anexo] art. 30 n.º 2 (vigor 1900-01-01). The annual contract is renewable for equal periods on a
favourable opinion of the council and only if the professor serves full time. -/
def visitingRenewalAllowed (favourableOpinion fullTime : Bool) : Bool := favourableOpinion && fullTime

/-- Source: Lei 19/1980 [anexo] art. 32 n.º 1 e 2 (vigor 1900-01-01). Length in years of the `k`-th contract of an assistente
convidado (k = 0 for the first): one year, then renewals of three years, each depending on a favourable council deliberation. -/
def assistenteConvidadoContractYears (k : Nat) : Nat := if k = 0 then 1 else 3

/-- Source: Lei 19/1980 [anexo] art. 32 n.º 1 e 2 (vigor 1900-01-01). A renewal needs the favourable deliberation of the
scientific council. -/
def assistenteConvidadoRenewalAllowed (councilFavourable : Bool) : Bool := councilFavourable

/-- Source: Lei 19/1980 [anexo] art. 32 n.º 3 (vigor 1900-01-01). An assistente convidado with the doctorate or equivalent
who asks for it is treated as in art. 26 n.º 4 (contracted as auxiliar, with the same full-time condition). -/
def convidadoBecomesAuxiliar (hasDoctorateOrEquivalent requested optsFullTime : Bool) : Bool :=
  hasDoctorateOrEquivalent && requested && becomesAuxiliar true optsFullTime

/-- Source: Lei 19/1980 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Length in years of the `k`-th contract of a leitor: one
year for the first, three for the renewals. -/
def leitorContractYears (k : Nat) : Nat := if k = 0 then 1 else 3

/-- Source: Lei 19/1980 [anexo] art. 33 n.º 2 (vigor 1900-01-01). The council gives its opinions on the service rendered by
60 days before the end of the initial contract; the contract is renewed only for the favourable ones. -/
def leitorOpinionDeadline (initialContractEnd : Date) : Date := subDays initialContractEnd 60

/-- Source: Lei 19/1980 [anexo] art. 33 n.º 1 e 2 (vigor 1900-01-01). The initial contract of a leitor is renewed for three years
only after a favourable opinion. -/
def leitorRenewalAllowed (favourableOpinion : Bool) : Bool := favourableOpinion

/-- Source: Lei 19/1980 [anexo] art. 34 n.º 1 (vigor 1900-01-01). The staff contracted beyond the quadro, according to the
needs of the school and the available budget: all the categories listed except catedráticos and associados. -/
def contractedBeyondQuadro (p : Post) : Bool :=
  match p with
  | .catedratico | .associado => false
  | _ => true

/-- Source: Lei 19/1980 [anexo] art. 34 n.º 3 (vigor 1900-01-01). Pay is due from the day of effective start of functions. -/
def payDueFrom (effectiveStart : Date) : Date := effectiveStart

/-- Source: Lei 19/1980 [anexo] art. 34 n.º 4 (vigor 1900-01-01). When the contract is not authorised or the Tribunal de Contas
refuses the visa, nothing paid for service up to the date of the communication must be returned (for later service the text
says nothing). -/
def repaymentExcluded (serviceDay communication : Date) : Bool := decide (serviceDay ≤ communication)

/-- Source: Lei 19/1980 [anexo] art. 34 n.º 5 (vigor 1900-01-01). Contracts of professores convidados may be for one year or
for shorter periods (months), when justified. -/
def invitedProfessorShortContract (months : Nat) (justified : Bool) : Bool :=
  decide (0 < months) && decide (months ≤ 12) && justified

/-- Source: Lei 19/1980 [anexo] art. 34 n.º 6 (vigor 1900-01-01). Professores convidados and assistentes convidados who live
permanently abroad are entitled to the travel payment and the displacement subsidy of art. 74 n.º 4. -/
def travelEntitlement (p : Post) (residentAbroad : Bool) : Bool :=
  (p == .catedraticoConvidado || p == .associadoConvidado || p == .auxiliarConvidado || p == .assistenteConvidado) &&
    residentAbroad

/-- Source: Lei 19/1980 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Last day to present the documents to regularise the
appointment: 90 days after the effective start. -/
def documentsDeadline (effectiveStart : Date) : Date := Date.addDays effectiveStart 90

/-- Source: Lei 19/1980 [anexo] art. 35 n.º 2 (vigor 1900-01-01). A disciplinary proceeding must be instituted when the
documents are not presented by the deadline (`none` = never presented) and no weighty reason is invoked. -/
def disciplinaryRequired (effectiveStart : Date) (submitted : Option Date) (weightyReasonInvoked : Bool) : Bool :=
  !weightyReasonInvoked &&
    (match submitted with
     | some d => decide (documentsDeadline effectiveStart < d)
     | none => true)

/-- Grounds of rescission listed in art. 36. -/
inductive RescissionGround
  | denunciation (notice termEnd : Date)
  | priorNoticeByContracted (noticeDays : Nat)
  | mutualAgreement
  | disciplinaryDecision
  deriving Repr

/-- Source: Lei 19/1980 [anexo] art. 36 (vigor 1900-01-01). The contracts can be rescinded only on these grounds: a)
denunciation by either party up to 30 days before the end of the term; b) 60 days' notice by the contracted person;
c) mutual agreement at any time; d) final decision in disciplinary proceedings. -/
def rescissionAllowed (g : RescissionGround) : Bool :=
  match g with
  | .denunciation notice termEnd => decide (notice ≤ subDays termEnd 30)
  | .priorNoticeByContracted d => decide (d ≥ 60)
  | .mutualAgreement => true
  | .disciplinaryDecision => true

/-- The contracted person can always leave with 60 days' notice, whatever the term; the institution has no such way out:
its only unilateral grounds are denunciation before the end of the term and discipline. -/
theorem contracted_notice_always (d : Nat) (h : 60 ≤ d) : rescissionAllowed (.priorNoticeByContracted d) = true := by
  simp [rescissionAllowed, h]

/-- Documents presented on day 90 are in time; on day 91 they are late (for a start on 2026-01-01). -/
theorem documents_boundary :
    disciplinaryRequired ⟨2026, 1, 1⟩ (some ⟨2026, 4, 1⟩) false = false ∧
    disciplinaryRequired ⟨2026, 1, 1⟩ (some ⟨2026, 4, 2⟩) false = true ∧
    disciplinaryRequired ⟨2026, 1, 1⟩ none true = false := by decide

/-- A leitor's first contract renewed once runs 4 years, an assistente convidado's 4 as well. -/
theorem first_renewal_total : leitorContractYears 0 + leitorContractYears 1 = 4 ∧
    assistenteConvidadoContractYears 0 + assistenteConvidadoContractYears 1 = 4 := by decide

/-! ## Decreto art. 1 (text of the amended articles) -/

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 71 n.º 1) (vigor 1900-01-01). Weekly hours of lessons or seminars of
a full-time teacher, fixed by the scientific council between a minimum of six and a maximum of nine. -/
def weeklyTeachingHoursOk (hours : Nat) : Bool := decide (6 ≤ hours) && decide (hours ≤ 9)

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 71 n.º 4) (vigor 1900-01-01). Monitors teach at most six hours a week. -/
def monitorHoursOk (hours : Nat) : Bool := decide (hours ≤ 6)

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 74 n.º 2) (vigor 1900-01-01). The supplementary remuneration of art. 70
n.º 1 is 35 % of the salary of the respective letter (exact, in units of 10⁻⁵ cent, see `Law.scaled`). -/
def complementaryRemuneration (salaryOfLetter : Cents) : Int := scaled salaryOfLetter 35000

/-- Who the exclusive-dedication subsidy is for. -/
inductive DedicationGroup
  | professorsAndVisiting  -- n.º 1
  | assistants             -- n.º 2: assistentes and assistentes estagiários
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 70 n.º 1 e 2) (vigor 1900-01-01). Right to the supplementary subsidy
(professors and visiting professors, who must also be full time) or to the training-research subsidy (assistentes and
estagiários) when the person declares to renounce any other remunerated function or activity. -/
def exclusiveDedicationSubsidy (g : DedicationGroup) (fullTime declaredRenunciation : Bool) : Bool :=
  match g with
  | .professorsAndVisiting => fullTime && declaredRenunciation
  | .assistants => declaredRenunciation

/-- Kinds of income a teacher may receive. -/
inductive Income
  | copyright | lecturesAndShortCourses | otherRemunerated
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 70 n.º 3 e 4) (vigor 1900-01-01). The commitment is broken by any
income other than copyright and conferences, lectures, short courses and similar activities. -/
def commitmentBroken (incomes : List Income) : Bool := incomes.any (· == .otherRemunerated)

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 70 n.º 3) (vigor 1900-01-01). Breaking the commitment means repaying the
subsidy received in that year; disciplinary liability is separate (`commitmentBroken`). -/
def subsidyToRepay (incomes : List Income) (subsidyReceivedThatYear : Cents) : Cents :=
  if commitmentBroken incomes then subsidyReceivedThatYear else 0

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 68 n.º 4) (vigor 1900-01-01). Full-time teachers may not receive other
remuneration for the functions of the first chapter, on pain of disciplinary proceedings. -/
def disciplinaryForOtherPay (fullTime receivesOtherPayForThoseFunctions : Bool) : Bool :=
  fullTime && receivesOtherPayForThoseFunctions

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 13 n.º 2 e 3) (vigor 1900-01-01). Admission to the contest for assistentes
estagiários: graduates with at least final grade "Bom" (not required in a new contest for vacancies left unfilled); the
notice must be published in two national daily newspapers and in the Diário da República. -/
def estagiarioAdmission (graduate finalGradeAtLeastBom isNewContestForUnfilled : Bool) : Bool :=
  graduate && (finalGradeAtLeastBom || isNewContestForUnfilled)

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 13 n.º 2) (vigor 1900-01-01). The notice is validly published in two
national daily newspapers and in the Diário da República. -/
def estagiarioNoticeValid (dailyNewspapers : Nat) (inDiarioDaRepublica : Bool) : Bool :=
  decide (dailyNewspapers ≥ 2) && inDiarioDaRepublica

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 48 n.º 1) (vigor 1900-01-01). First meeting of the jury within the 30
days after the publication. -/
def firstJuryMeetingDeadline (publication : Date) : Date := Date.addDays publication 30

/-! ### Transitional curriculum assessment (amended arts. 87 to 90), a finding -/

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 90 n.º 1) (vigor 1900-01-01). Time limit of 30 days to present five
copies of the curriculum at the rectory (`start` is the trigger, which the text does not state). -/
def curriculumSubmissionDeadline (start : Date) : Date := Date.addDays start 30

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 90 n.º 4) (vigor 1900-01-01). The councils give their opinions within 60
days from the end of the submission period. -/
def councilOpinionDeadline (submissionEnd : Date) : Date := Date.addDays submissionEnd 60

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 90 n.º 5) (vigor 1900-01-01). The Rector appoints the jury within 30 days
from the end of the submission period. -/
def juryAppointmentDeadline (submissionEnd : Date) : Date := Date.addDays submissionEnd 30

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 87 n.º 2) (vigor 1900-01-01). After a negative opinion the interested
party has 30 days from the written notification to ask the Rector for a jury. -/
def juryRequestDeadline (notification : Date) : Date := Date.addDays notification 30

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 87 n.º 3) (vigor 1900-01-01). For those excluded in public contests the
council asks for the jury directly, within eight days from the end of the submission period. -/
def councilJuryRequestDeadline (submissionEnd : Date) : Date := Date.addDays submissionEnd 8

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 90 n.º 5) (vigor 1900-01-01). The jury has three to five specialists. -/
def juryCompositionValid (members : Nat) : Bool := decide (3 ≤ members) && decide (members ≤ 5)

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 90 n.º 8) (vigor 1900-01-01). The jury gives its reasoned opinion within
30 days from the publication of the dispatch naming it. -/
def juryOpinionDeadline (dispatchPublication : Date) : Date := Date.addDays dispatchPublication 30

/-- Rank among the professor categories. -/
inductive Rank
  | auxiliar | associado | catedratico
  deriving DecidableEq, Repr

/-- Numeric order of the ranks. -/
def Rank.level : Rank → Nat
  | .auxiliar => 1 | .associado => 2 | .catedratico => 3

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 90 n.º 2) (vigor 1900-01-01). In the council meetings on curricula only
professors of a category equal or higher than the interested party may speak. -/
def mayPronounce (voter interested : Rank) : Bool := decide (interested.level ≤ voter.level)

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 88 n.º 2) (vigor 1900-01-01). For the purposes of art. 40, associados are
credited with the days served as auxiliar (or equiparado) from the date of the doctorate: the part of the service after
that date. -/
def creditedDays (serviceStart serviceEnd doctorate : Date) : Nat :=
  serviceEnd.toDays - max serviceStart.toDays doctorate.toDays

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 91 n.º 2) (vigor 1900-01-01). Current assistentes with eight years of
effective service as university teachers may ask for the extension of their contract by two more biénios (up to four years). -/
def extraExtensionYears (effectiveYears : Nat) (requested : Bool) : Nat :=
  if decide (effectiveYears ≥ 8) && requested then 4 else 0

/-- Outcomes for the current equiparados and auxiliares without doctorate. -/
inductive AuxiliarOutcome
  | definitiveAuxiliar | invitedAuxiliar
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 95 n.º 1 e 3) (vigor 1900-01-01). Current auxiliares and equiparados
without the doctorate: those who were first-assistants are appointed definitively as auxiliares; the others are contracted as
auxiliares convidados. -/
def nonDoctorateAuxiliarOutcome (wasFirstAssistant : Bool) : AuxiliarOutcome :=
  if wasFirstAssistant then .definitiveAuxiliar else .invitedAuxiliar

/-- Outcomes for the current equiparados to assistentes. -/
inductive EquiparadoOutcome
  | assistenteConvidado | assistente
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 96 n.º 1) (vigor 1900-01-01). Equiparados to assistentes become assistentes
convidados or, if the council deliberates on their request, assistentes, provided they have the conditions for the doctorate,
opt for full time and have at least two years of service. -/
def equiparadoToAssistente (requested councilDeliberates conditionsForDoctorate optsFullTime : Bool) (yearsService : Nat) :
    EquiparadoOutcome :=
  if requested && councilDeliberates && conditionsForDoctorate && optsFullTime && decide (yearsService ≥ 2)
  then .assistente else .assistenteConvidado

/-- Outcomes for approved candidates with a doctorate process under way. -/
inductive DoctorateProcessOutcome
  | auxiliar | arts88to90Regime
  deriving DecidableEq, Repr

/-- Source: Lei 19/1980 [decreto] art. 1 (amended art. 99 n.º 1) (vigor 1900-01-01). Approved candidates of doctorate processes
under way become professores auxiliares, unless they already have at least five years of effective service in a university,
in which case the regime of the curriculum assessment applies. -/
def doctorateProcessOutcome (yearsUniversityService : Nat) : DoctorateProcessOutcome :=
  if yearsUniversityService ≥ 5 then .arts88to90Regime else .auxiliar

/-- The weekly hours of a full-time teacher (6 to 9) and of a monitor (at most 6) overlap in exactly one value, 6. -/
theorem teaching_hours_overlap (h : Nat) : (weeklyTeachingHoursOk h = true ∧ monitorHoursOk h = true) ↔ h = 6 := by
  simp [weeklyTeachingHoursOk, monitorHoursOk]
  omega

/-- Copyright and lectures never break the commitment, and then nothing is repaid. -/
theorem exempt_income_no_repayment (n : Nat) (s : Cents) :
    subsidyToRepay (List.replicate n .copyright ++ List.replicate n .lecturesAndShortCourses) s = 0 := by
  simp [subsidyToRepay, commitmentBroken, List.any_append, List.any_replicate]

/-- Any other remunerated activity makes the whole year's subsidy repayable. -/
theorem other_income_repays (l : List Income) (s : Cents) (h : Income.otherRemunerated ∈ l) :
    subsidyToRepay l s = s := by
  have hb : commitmentBroken l = true := by
    simp only [commitmentBroken, List.any_eq_true]
    exact ⟨_, h, by decide⟩
  simp [subsidyToRepay, hb]

/-- The 35 % supplement is never larger than the salary of the letter (salaries are not negative). -/
theorem complementary_below_salary (v : Cents) (h : 0 ≤ v) : complementaryRemuneration v ≤ scaled v 100000 := by
  unfold complementaryRemuneration scaled
  exact Int.mul_le_mul_of_nonneg_left (by decide) h

/-- Not a finding for the law in force: arts. 87 to 90 of DL 448/1979, which the annex of Lei
19/1980 reproduces, were revoked by art. 20 of DL 205/2009 from 2009-09-01. In the revoked text, on
the literal reading of art. 90 n.ºs 4 and 5, the council has up to 60 days after the end of the
submission period to give a negative opinion (art. 90 n.º 4), after which the interested party may
ask the Rector for a jury (art. 87 n.º 2, 30 days), but the same Rector must appoint "os júris
mencionados nos artigos 87.º, 88.º e 89.º" within 30 days of the end of the submission period (art.
90 n.º 5). Times are offsets in days from the end of the submission period: there are lawful
sequences in which the request comes after the day (30) by which the jury must already have been
appointed. Reading art. 90 n.º 5, for the juries of art. 87 n.º 2, as running from the request
removes the conflict. -/
theorem jury_deadline_can_precede_request :
    ∃ opinion request : Nat, opinion ≤ 60 ∧ opinion ≤ request ∧ request ≤ opinion + 30 ∧ 30 < request := by
  exact ⟨60, 60, by omega, by omega, by omega, by omega⟩

/-- Moreover for every opinion given after day 30, no lawful request can meet the jury-appointment deadline. -/
theorem late_opinion_misses_jury_deadline (opinion request : Nat) (h1 : 30 < opinion) (h2 : opinion ≤ 60)
    (h3 : opinion ≤ request) : 30 < request := by
  omega

end Law.Acts.Lei_19_1980.P001
