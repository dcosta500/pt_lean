import Law.Common

/-!
# Portaria 253/2014 (Regulamento do 3.º Concurso de Recrutamento e Seleção de Juízes de Paz), part 7

## Articles formalized
Decreto: 1 (one-year deadline to open the competition).
Anexo: 4 (30-day application period), 6 (special admission requirements, assessed at the end of the application
period), 8 (15-day verification, extendable by at most 15 days on a reasoned request; 10-day appeal; 15-day reply),
9 (two phases; four sequential and eliminatory procedures; 15-day start; exemptions from the knowledge test),
10 (curricular evaluation 0-20, below 10 excluded; 10-day complaint), 11 (convocation to the knowledge test of the
non-exempt among the best hundred; 10-day notice; 0-20, below 10 excluded), 12 (convocation to the psychological
test; Favorável / Não favorável), 13 (interview 0-20, below 10 eliminatory), 14 (appeal and reply deadlines; final
scale 10-20), 15 (training: best forty; below 10 not approved; 15-day transmission), 16 (90-day traineeship and the
10 / 5 / 15-day steps), 17 (15 / 10 / 15-day final decision steps), 18 (10-day appeal of the homologation; 10-day
hearing of affected candidates).
Triaged: none.

## Modelling choices and readings
* Periods are counted as whole days elapsed after the trigger (`Nat`); the calendar rule (working or calendar days,
  suspension) is not stated in these articles and is not modelled. "No prazo de k dias" is read as `elapsed ≤ k`;
  "antecedência mínima de k dias" as `notice ≥ k`.
* 1 n.º 2: "até ao prazo máximo de um ano a contar da data de publicação" (published 2014-12-02) is read as ending on
  2015-12-02 inclusive. The deadline is spent; it is kept because the article states a dated rule.
* 6 n.º 1 c) "idade superior a 30 anos" is read on completed years: `age > 30` (so a candidate aged 30 and some
  months does not qualify). The general requirements for public functions and the n.º 1 f) undertaking are `Bool`
  inputs. All requirements are evaluated at the end of the application period (n.º 2): `Candidate` is a snapshot at
  that date.
* 8 n.º 2: the extension needs a reasoned request of the jury president (`Bool` input); its length is at most 15.
* 9 n.º 6: the six exempt categories are an inductive type; a candidate is exempt if any one applies.
* 11 n.º 1 / 12 n.º 1: "os cem mais bem classificados na avaliação curricular" is a `Bool` input (`top100`), since
  tie handling is not stated. Same for "até ao número máximo de quarenta" in 15 n.º 1 (`rank ≤ 40`, 1-based).
* The final-classification formula of 14 n.º 5 is not given in these articles; `weighted_mean_in_scale` shows that
  any non-negative weighted mean of surviving 0-20 scores (each ≥ 10) lands in the 10-20 scale.

## Theorems
* `psych_requires_top100`: whatever the path (exempt or not), reaching the psychological test requires being among
  the best hundred in the curricular evaluation (11 n.º 1 and 12 n.º 1 agree).
* `exempt_skips_knowledge`: an exempt candidate is never convoked to the knowledge test, yet still reaches the
  psychological test if in the top hundred with a passing curricular mark.
* `knowledge_pass_iff_not_excluded`: 11 n.º 5 (exclusion below 10) and 12 n.º 1 (convocation at 10 or more) are
  complementary — no gap or overlap at exactly 10.
* `verification_max_30`: the admission check of 8 n.º 1-2 can take at most 30 days.
* `weighted_mean_in_scale`: see above.
* `phase2_max_days`: from the end of the traineeship to the jury's receipt of the opinion is at most 30 days
  (16 n.º 2-3).

## Notes (not findings)
* 9 n.º 4 counts from the "afixação da lista final de candidatos admitidos", while 8 n.º 6 provides for its
  publication on the Internet site; read as the same act.
* 10 n.º 4, 11 n.º 6, 12 n.º 6, 13 n.º 4, 14 n.º 4 name the "Portal Citius", the site of 4 n.º 2; consistent.
* A candidate with curricular mark ≥ 10 but outside the best hundred is neither excluded under 10 n.º 3 nor convoked
  further; this is the evident selection effect of 11 n.º 1, not a gap.

## Findings
None.

## Left out
Competences and organisation (4 n.º 1, 4 n.º 3, 4 n.º 5 costs, 11 n.º 2-4, 12 n.º 2-4, 15 n.º 2, 18 n.º 5),
the content of the evaluation criteria (10 n.º 2, 13 n.º 2) beyond the 0-20 scale.
-/

namespace Law.Acts.Portaria_253_2014.P007

open Law

/-! ## Art. 1 — deadline to open the competition -/

/-- Source: Portaria 253/2014 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Publication date of the portaria (DR 233/2014, 2014-12-02). -/
def publicationDate : Date := ⟨2014, 12, 2⟩

/-- Source: Portaria 253/2014 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Last day to open the competition: one year from publication. -/
def openingDeadline : Date := ⟨publicationDate.y + 1, publicationDate.m, publicationDate.d⟩

/-- Source: Portaria 253/2014 [decreto] art. 1 n.º 2 (vigor 1900-01-01). The competition is opened in time iff opened on or before the deadline. -/
def openedInTime (opening : Date) : Bool := decide (opening ≤ openingDeadline)

/-! ## Art. 4 — application period -/

/-- Source: Portaria 253/2014 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Application period: 30 days from publication of the notice on the Portal Citius. -/
def applicationDays : Nat := 30

/-- Source: Portaria 253/2014 [anexo] art. 4 n.º 2 (vigor 1900-01-01); art. 4 n.º 4. An application is timely iff filed within 30 days after the notice published on the Portal Citius. -/
def applicationTimely (daysAfterNotice : Nat) : Bool := daysAfterNotice ≤ applicationDays

/-! ## Art. 6 — admission requirements -/

/-- Candidate snapshot at the end of the application period (art. 6 n.º 2). -/
structure Candidate where
  generalPublicRequirements : Bool   -- requisitos gerais de admissão e provimento em funções públicas
  portugueseNational : Bool
  lawDegree : Bool                    -- licenciatura em Direito
  age : Nat                           -- completed years
  fullCivilPoliticalRights : Bool
  convictedOrIndictedIntentionalCrime : Bool
  undertakesToCeaseOrRequestAuthorization : Bool
  deriving Repr

/-- Source: Portaria 253/2014 [anexo] art. 6 n.º 1 c) (vigor 1900-01-01). Minimum age: strictly over 30 years. -/
def minAgeExclusive : Nat := 30

/-- Source: Portaria 253/2014 [anexo] art. 6 n.º 1 a)-f) (vigor 1900-01-01); art. 6 n.º 2. Admission requirements, all to be met by the end of the application period. -/
def admissible (c : Candidate) : Bool :=
  c.generalPublicRequirements && c.portugueseNational && c.lawDegree && decide (c.age > minAgeExclusive)
    && c.fullCivilPoliticalRights && !c.convictedOrIndictedIntentionalCrime
    && c.undertakesToCeaseOrRequestAuthorization

theorem age_30_not_admissible (c : Candidate) (h : c.age ≤ 30) : admissible c = false := by
  have : decide (c.age > minAgeExclusive) = false := by
    simp [minAgeExclusive]; omega
  simp [admissible, this]

/-! ## Art. 8 — admission and exclusion -/

/-- Source: Portaria 253/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Jury's deadline to verify admission requirements after the application period. -/
def verificationDays : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Maximum extension of the verification deadline. -/
def maxVerificationExtension : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01); art. 8 n.º 2. Effective verification deadline: 15 days plus an extension of at most 15, only on a reasoned request of the jury president to the Director-General. -/
def verificationDeadline (reasonedRequest : Bool) (extension : Nat) : Nat :=
  if reasonedRequest then verificationDays + min extension maxVerificationExtension else verificationDays

theorem verification_max_30 (r : Bool) (e : Nat) : verificationDeadline r e ≤ 30 := by
  unfold verificationDeadline verificationDays maxVerificationExtension
  cases r <;> simp <;> omega

/-- Source: Portaria 253/2014 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Appeal against the admission list to the Director-General: 10 days. -/
def admissionAppealDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Jury's deadline to pronounce on appeals: 15 days. -/
def admissionAppealReplyDays : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 8 n.º 4 (vigor 1900-01-01). An appeal against the admission list is timely iff filed within 10 days. -/
def admissionAppealTimely (elapsed : Nat) : Bool := elapsed ≤ admissionAppealDays

/-! ## Art. 9 — organisation; exemptions from the knowledge test -/

/-- Source: Portaria 253/2014 [anexo] art. 9 n.º 2 (vigor 1900-01-01); n.º 1, n.º 5. The selection procedures of the 1st phase, in their sequential order, followed by the 2nd phase. -/
inductive Stage where
  | curricular | knowledge | psychological | interview | training | traineeship
  deriving DecidableEq, Repr

/-- Source: Portaria 253/2014 [anexo] art. 9 n.º 1 (vigor 1900-01-01); n.º 2, n.º 5. Phase of each stage (1 or 2). -/
def Stage.phase : Stage → Nat
  | .curricular | .knowledge | .psychological | .interview => 1
  | .training | .traineeship => 2

/-- Source: Portaria 253/2014 [anexo] art. 9 n.º 6 a)-f) (vigor 1900-01-01). Categories exempt from the knowledge test. -/
inductive ExemptCategory where
  | judicialOrPublicProsecutionMagistrate   -- a)
  | formerJudgeOfLaw                        -- b)
  | publicProsecutionRepresentative         -- c)
  | universityLecturerMastersOrPhDLaw       -- d)
  | formerBarLeadership                     -- e)
  | formerSuperiorCouncilMember             -- f)
  deriving DecidableEq, Repr

/-- Source: Portaria 253/2014 [anexo] art. 9 n.º 6 (vigor 1900-01-01). A candidate is exempt from the knowledge test iff in at least one category. -/
def exemptFromKnowledge (cats : List ExemptCategory) : Bool := !cats.isEmpty

/-- Source: Portaria 253/2014 [anexo] art. 9 n.º 4 (vigor 1900-01-01). The 1st-phase procedures start at most 15 days after the final admission list. -/
def startWithinDays : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Timely start of the selection procedures. -/
def startTimely (elapsed : Nat) : Bool := elapsed ≤ startWithinDays

/-! ## Arts. 10-13 — the four sequential, eliminatory procedures -/

/-- Source: Portaria 253/2014 [anexo] art. 10 n.º 3 (vigor 1900-01-01); art. 11 n.º 5, art. 13 n.º 3, art. 15 n.º 3. Pass mark on the 0-20 scale. -/
def passMark : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Curricular evaluation 0-20; below 10 excluded. -/
def curricularPass (score : Nat) : Bool := decide (score ≤ 20) && decide (score ≥ passMark)

/-- Source: Portaria 253/2014 [anexo] art. 10 n.º 4 (vigor 1900-01-01); art. 11 n.º 6, art. 12 n.º 6, art. 13 n.º 4. Complaint to the jury against a phase list, and the jury's reply: 10 days each. -/
def phaseComplaintDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 11 n.º 1 (vigor 1900-01-01); art. 12 n.º 1, art. 13 n.º 1. Minimum convocation notice for the knowledge, psychological and interview tests: 10 days. -/
def minNoticeDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 11 n.º 1 (vigor 1900-01-01). A convocation is valid iff given at least 10 days in advance. -/
def noticeValid (noticeDays : Nat) : Bool := noticeDays ≥ minNoticeDays

/-- Source: Portaria 253/2014 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Convoked to the knowledge test: passed the curricular evaluation, among the best hundred, and not exempt under art. 9 n.º 6. -/
def convokedKnowledge (curricular : Nat) (top100 : Bool) (cats : List ExemptCategory) : Bool :=
  curricularPass curricular && top100 && !exemptFromKnowledge cats

/-- Source: Portaria 253/2014 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Knowledge test 0-20; below 10 excluded. -/
def knowledgeExcluded (score : Nat) : Bool := decide (score < passMark)

/-- Source: Portaria 253/2014 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Convoked to the psychological test: knowledge mark ≥ 10 (after being convoked to it), or exempt and among the best hundred with a passing curricular mark. -/
def convokedPsych (curricular : Nat) (top100 : Bool) (cats : List ExemptCategory) (knowledge : Option Nat) :
    Bool :=
  (convokedKnowledge curricular top100 cats &&
      match knowledge with | some k => decide (k ≥ passMark) | none => false)
    || (curricularPass curricular && top100 && exemptFromKnowledge cats)

/-- Source: Portaria 253/2014 [anexo] art. 12 n.º 3 (vigor 1900-01-01); n.º 5. Result of the psychological test. -/
inductive PsychResult where
  | favoravel | naoFavoravel
  deriving DecidableEq, Repr

/-- Source: Portaria 253/2014 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Excluded iff "Não favorável". -/
def psychPass : PsychResult → Bool
  | .favoravel => true
  | .naoFavoravel => false

/-- Source: Portaria 253/2014 [anexo] art. 13 n.º 1 (vigor 1900-01-01); n.º 3. Interview, for those who passed the earlier tests; 0-20, below 10 eliminatory. -/
def interviewPass (score : Nat) : Bool := decide (score ≤ 20) && decide (score ≥ passMark)

/-- Source: Portaria 253/2014 [anexo] art. 9 n.º 3 (vigor 1900-01-01); arts. 10-13. Sequential, eliminatory 1st phase: approved iff every stage reached is passed. -/
def phase1Approved (curricular : Nat) (top100 : Bool) (cats : List ExemptCategory) (knowledge : Option Nat)
    (psych : PsychResult) (interview : Nat) : Bool :=
  convokedPsych curricular top100 cats knowledge && psychPass psych && interviewPass interview

theorem psych_requires_top100 (c : Nat) (cats : List ExemptCategory) (k : Option Nat) :
    convokedPsych c false cats k = false := by
  simp [convokedPsych, convokedKnowledge]

theorem exempt_skips_knowledge (c : Nat) (t : Bool) (x : ExemptCategory) (rest : List ExemptCategory)
    (k : Option Nat) :
    convokedKnowledge c t (x :: rest) = false ∧
      convokedPsych c t (x :: rest) k = (curricularPass c && t) := by
  simp [convokedKnowledge, convokedPsych, exemptFromKnowledge]

theorem knowledge_pass_iff_not_excluded (k : Nat) :
    decide (k ≥ passMark) = !knowledgeExcluded k := by
  unfold knowledgeExcluded passMark
  by_cases h : k < 10 <;> simp [h] <;> omega

/-! ## Art. 14 — final list of the 1st phase -/

/-- Source: Portaria 253/2014 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Appeal against the provisional final list: 10 days from its publication. -/
def finalListAppealDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Jury's reply to appeals: 15 days. -/
def finalListReplyDays : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Publication of the definitive list: within 10 days of the end of the reply period. -/
def definitiveListPublicationDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 14 n.º 5 (vigor 1900-01-01). Final classification scale 10-20. -/
def inFinalScale (x : Nat) : Bool := decide (10 ≤ x) && decide (x ≤ 20)

theorem weighted_mean_in_scale (w₁ w₂ w₃ s₁ s₂ s₃ : Nat)
    (h₁ : 10 ≤ s₁ ∧ s₁ ≤ 20) (h₂ : 10 ≤ s₂ ∧ s₂ ≤ 20) (h₃ : 10 ≤ s₃ ∧ s₃ ≤ 20) :
    10 * (w₁ + w₂ + w₃) ≤ w₁ * s₁ + w₂ * s₂ + w₃ * s₃ ∧
      w₁ * s₁ + w₂ * s₂ + w₃ * s₃ ≤ 20 * (w₁ + w₂ + w₃) := by
  have a1 := Nat.mul_le_mul_left w₁ h₁.1
  have a2 := Nat.mul_le_mul_left w₂ h₂.1
  have a3 := Nat.mul_le_mul_left w₃ h₃.1
  have b1 := Nat.mul_le_mul_left w₁ h₁.2
  have b2 := Nat.mul_le_mul_left w₂ h₂.2
  have b3 := Nat.mul_le_mul_left w₃ h₃.2
  constructor
  · rw [Nat.mul_add, Nat.mul_add, Nat.mul_comm 10 w₁, Nat.mul_comm 10 w₂, Nat.mul_comm 10 w₃]; omega
  · rw [Nat.mul_add, Nat.mul_add, Nat.mul_comm 20 w₁, Nat.mul_comm 20 w₂, Nat.mul_comm 20 w₃]; omega

/-! ## Art. 15 — specific training -/

/-- Source: Portaria 253/2014 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Maximum number of trainees: forty. -/
def maxTrainees : Nat := 40

/-- Source: Portaria 253/2014 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Admitted to training iff on the definitive list with 1-based rank at most 40 (descending order). -/
def admittedToTraining (onDefinitiveList : Bool) (rank : Nat) : Bool :=
  onDefinitiveList && decide (1 ≤ rank) && decide (rank ≤ maxTrainees)

/-- Source: Portaria 253/2014 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Training evaluation 0-20; below 10 not approved. -/
def trainingApproved (score : Nat) : Bool := decide (score ≤ 20) && decide (score ≥ passMark)

/-- Source: Portaria 253/2014 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Transmission of training results to the jury: 15 days after the end of training. -/
def trainingResultsDays : Nat := 15

/-! ## Art. 16 — traineeship -/

/-- Source: Portaria 253/2014 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Traineeship with a justice of the peace: 90 days, for those approved in training. -/
def traineeshipDays : Nat := 90

/-- Source: Portaria 253/2014 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Trainer's reasoned report: within 10 days after the traineeship. -/
def trainerReportDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Candidate's reply to the report: 5 days. -/
def candidateReplyDays : Nat := 5

/-- Source: Portaria 253/2014 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Opinion of the Conselho dos Julgados de Paz: 15 days, then sent at once to the jury. -/
def councilOpinionDays : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 16 n.º 2 (vigor 1900-01-01); n.º 3. Maximum time from the end of the traineeship to the council's opinion. -/
def phase2PostTraineeshipMax : Nat := trainerReportDays + candidateReplyDays + councilOpinionDays

theorem phase2_max_days : phase2PostTraineeshipMax = 30 := rfl

/-! ## Art. 17 — final decision -/

/-- Source: Portaria 253/2014 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Proposed decision on final classification: at most 15 days after both phases. -/
def proposalDays : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Hearing of the interested parties: 10 days, in writing. -/
def hearingDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Final classification after the hearing: 15 days. -/
def finalClassificationDays : Nat := 15

/-- Source: Portaria 253/2014 [anexo] art. 17 n.º 1-3 (vigor 1900-01-01). Maximum length of the final-decision step. -/
def finalDecisionMax : Nat := proposalDays + hearingDays + finalClassificationDays

/-! ## Art. 18 — homologation -/

/-- Source: Portaria 253/2014 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Appeal of the homologation to the member of Government for justice: 10 days from publication. -/
def homologationAppealDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Candidates possibly affected by the appeal may respond within 10 days. -/
def affectedResponseDays : Nat := 10

/-- Source: Portaria 253/2014 [anexo] art. 18 n.º 3 (vigor 1900-01-01). An appeal of the homologation is timely iff within 10 days of publication of the homologated list. -/
def homologationAppealTimely (elapsed : Nat) : Bool := elapsed ≤ homologationAppealDays

end Law.Acts.Portaria_253_2014.P007
