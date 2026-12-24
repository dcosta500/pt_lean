import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 299/2016 (recruitment procedures of the prison guard corps, DGRSP), part 7

## Articles formalized
Corpo: 9 (psychological assessment: secrecy, 18-month validity and reuse), 10 (curricular assessment weights
10/65/10/15 %), 12 (scales, Apto/Não apto, interview levels 20/16/12/8/4, exclusion below 9,5, physical tests
one by one, 30 % minimum weights, call to the course), 13 (publication channels and their timing), 15 (jury
composition), 16 (jury competence; the 3 working-day deadline of n.º 2 h)), 17 (jury deliberation: all present,
majority, nominal vote), 19 (10 working-day application period), 21 (documents by recruitment type, exclusion,
supplementary period, false documents, 5 working-day issue deadline, dating requirements), 22 (10/15 working-day
verification, next step), 25 (notification of excluded candidates, 10 working-day hearing, notification forms),
26 (start of the hearing period by form, 10/15 working-day decision, justification duty), 27 (5 working-day
convocation, conditional participation), 29 (final weighted mean, 10 working-day list), 31 (homologation
deadline and competent authority), 33 (call to the course, 20 % surplus for chefe/comissário courses),
34 (recruitment order, 15 % allocation quota, placement preference), 37 (recruitment reserve, 18 months,
reserve-only procedures), 38 (destruction/restitution of documents).
Triaged: none.

## Modelling choices and readings
* Scores are in hundredths of a valor (0..2000), as arts. 12 n.º 2, 3, 6 grade "até às centésimas"; 9,5 valores
  is `950`. Weights are whole percentages. The rounding of a weighted mean to the hundredth is not stated: we
  floor (`/ 100`) and say so.
* Working-day periods are counted with an input calendar `isWorkingDay`; the trigger day is
  excluded, and the period ends on its last working day. An act is timely from the trigger up to
  that day.
* 9 n.º 7 and 37 n.º 2: "18 meses contados da data da homologação" ends on the same day 18 months later (clamped
  to the month end), inclusive (`addMonths`).
* 12 n.º 9: "valoração positiva" in each physical test is read as at least 9,5 valores, the pass mark of n.º 8.
* 12 n.º 10 applies to those of the three methods that the procedure actually uses (art. 4 never combines all
  three: read from art. 4 in this session).
* 13 n.º 1 b): the BEP form must be available no later than the first working day after the DR publication;
  c): the website extract must be available on the DR publication date at the latest.
* 15 n.º 8: "alargado para quatro" is read as exactly four vogais; n.º 4 "sempre que possível" is a `Bool` input.
* 17: every member votes yes/no (nominal vote, all present); adopted iff more than half vote yes.
* 21: the exclusion rule is read through n.º 5 (only missing documents that prevent admission or evaluation
  exclude), together with the n.º 6 supplementary period and the n.º 7 false-document rule.
* 26 n.º 1 b): the three-day postal dilation is in calendar days.
* 26 n.º 4: the justification duty is read as attaching to whichever decision period (n.º 2 or n.º 3) applies.
* 27 n.º 1 gives no trigger for the 5 working days; it is an input (`admissionDate`).
* 33 n.º 2 and 34 n.º 2: the surplus/quota is a whole number of people with `100 * x ≤ p * base`.
* 38: in a litigated procedure, execution of the judicial decision is a further condition on top of n.º 1.

## Notes (not findings)
* 10 n.º 2 says the elements considered include "obrigatoriamente" the four listed, but their weights already
  total 100 %, so any other element gets weight 0 (`curricular_no_room_for_other_elements`).
* 10 n.º 2 b): with 65 % on experience, a candidate needs at least 3,85 in experience to reach 9,5 overall even
  with 20 in everything else (`curricular_pass_needs_experience`).
* 21 n.º 1 and 2 require the documents "sob pena de exclusão" while n.º 5 excludes only when the lack prevents
  admission or evaluation; the two readings differ for a non-blocking missing document
  (`art21_readings_differ`). n.º 5 is read as the governing rule.
* 26 n.º 4 says "Findo o prazo referido no número anterior" (n.º 3, the >150 case); n.º 3 itself is phrased as a
  modification of the n.º 2 period, so it is read as covering both. Literal reading differs only for ≤150
  interested parties (`art26_justification_readings_differ`).
* 12 n.º 7: the levels Reduzido (8) and Insuficiente (4) always exclude under n.º 8 (`interview_pass_iff`).
* 9 n.º 7 and 37 n.º 2 use the same 18-month window from homologation (`psych_validity_eq_reserve_window`).

## Findings
None.

## Left out
Art. 9 n.º 1-5 (purpose, competent entity by reference to Portaria 83-A/2009, multimethod approach, content of
the individual file), 13 n.º 2-4 (optional extra channels, content of extracts), 15 n.º 5-7 (replacement of the
jury), 16 n.º 1 and 2 a)-g) (list of competences), 17 n.º 2-4, 31 n.º 6 (publicity of the list), 34 n.º 4
(reference to art. 32).
-/

namespace Law.Acts.Portaria_299_2016.P007

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- `act` is not before `trigger`, nor after the last of the `k` working days that follow it. -/
def withinWD (isWorkingDay : Date → Bool) (trigger act : Date) (k : Nat) : Bool :=
  decide (trigger ≤ act) && dentroDeDiasUteis (porData isWorkingDay) trigger k act

/-- The five lengths used below (1, 3, 5, 10 and 15 working days) all end on a Friday here, and
Saturday is late. -/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [⟨2026, 1, 9⟩, ⟨2026, 1, 10⟩].map (withinWD util ⟨2026, 1, 8⟩ · 1) = [true, false] ∧
    [⟨2026, 1, 9⟩, ⟨2026, 1, 10⟩].map (withinWD util ⟨2026, 1, 6⟩ · 3) = [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (withinWD util ⟨2026, 1, 9⟩ · 5) = [true, false] ∧
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (withinWD util ⟨2026, 1, 9⟩ · 10) = [true, false] ∧
    [⟨2026, 1, 30⟩, ⟨2026, 1, 31⟩].map (withinWD util ⟨2026, 1, 9⟩ · 15) = [true, false] := by
  decide +kernel

/-- Same day `k` months later, clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Pass mark of 9,5 valores in hundredths. -/
def passMark : Nat := 950

/-! ## Art. 9 — psychological assessment -/

/-- Who receives elements of a psychological assessment. -/
inductive Recipient where
  | candidate | otherPerson
  deriving DecidableEq, Repr

/-- Source: Portaria 299/2016 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Disclosure to anyone but the candidate
breaches secrecy and makes its author disciplinarily liable. -/
def secrecyBreach : Recipient → Bool
  | .candidate => false
  | .otherPerson => true

/-- Source: Portaria 299/2016 [corpo] art. 9 n.º 7 (vigor 1900-01-01). Last day of validity of an approved
psychological assessment: 18 months from homologation of the final list. -/
def psychValidityEnd (homologation : Date) : Date := addMonths homologation 18

/-- Source: Portaria 299/2016 [corpo] art. 9 n.º 7 (vigor 1900-01-01). The result may be reused in another DGRSP
procedure for identical posts, only for approved candidates and within the validity. -/
def psychResultReusable (approved identicalPosts byDGRSP : Bool) (homologation use : Date) : Bool :=
  approved && identicalPosts && byDGRSP && decide (homologation ≤ use) &&
    decide (use ≤ psychValidityEnd homologation)

/-! ## Art. 10 and art. 12 n.º 6 — curricular assessment -/

/-- Scores (hundredths, 0..2000) of the four mandatory elements of art. 10 n.º 2. -/
structure CurricularScores where
  habilitacao : Nat
  experiencia : Nat
  avaliacaoDesempenho : Nat
  formacao : Nat
  deriving Repr

/-- Source: Portaria 299/2016 [corpo] art. 10 n.º 2 a)-d) (vigor 2026-02-01). Weights in percent: academic
qualification 10, experience 65, performance appraisal 10, training 15. -/
def curricularWeights : List Nat := [10, 65, 10, 15]

/-- Source: Portaria 299/2016 [corpo] art. 12 n.º 6 (vigor 2026-02-01). Curricular score = weighted arithmetic
mean of the elements, 0..20 to the hundredth (floored), with the art. 10 n.º 2 weights. -/
def curricularScore (s : CurricularScores) : Nat :=
  (10 * s.habilitacao + 65 * s.experiencia + 10 * s.avaliacaoDesempenho + 15 * s.formacao) / 100

theorem curricular_no_room_for_other_elements : curricularWeights.sum = 100 := by decide

theorem curricularScore_le_20 (s : CurricularScores) (h1 : s.habilitacao ≤ 2000) (h2 : s.experiencia ≤ 2000)
    (h3 : s.avaliacaoDesempenho ≤ 2000) (h4 : s.formacao ≤ 2000) : curricularScore s ≤ 2000 := by
  unfold curricularScore; omega

/-- Passing the curricular assessment (≥ 9,5) needs at least 3,85 in experience, whatever the other scores. -/
theorem curricular_pass_needs_experience (s : CurricularScores) (h1 : s.habilitacao ≤ 2000)
    (h3 : s.avaliacaoDesempenho ≤ 2000) (h4 : s.formacao ≤ 2000)
    (hp : passMark ≤ curricularScore s) : 385 ≤ s.experiencia := by
  unfold curricularScore passMark at *; omega

/-! ## Art. 12 — scales and exclusion -/

/-- Result of a selection method: a quantitative score (hundredths) or Apto / Não apto. -/
inductive MethodResult where
  | quant (h : Nat)
  | apto
  | naoApto
  deriving DecidableEq, Repr

/-- Interview levels of art. 12 n.º 7. -/
inductive InterviewLevel where
  | elevado | bom | suficiente | reduzido | insuficiente
  deriving DecidableEq, Repr

/-- Source: Portaria 299/2016 [corpo] art. 12 n.º 7 (vigor 2026-02-01). Interview levels map to 20, 16, 12, 8 and
4 valores. -/
def interviewScore : InterviewLevel → Nat
  | .elevado => 2000
  | .bom => 1600
  | .suficiente => 1200
  | .reduzido => 800
  | .insuficiente => 400

/-- Selection methods of the portaria. -/
inductive Method where
  | conhecimentos | fisicas | medico | psicologica | curricular | entrevistaProfissional
  | entrevistaCompetencias
  deriving DecidableEq, Repr

/-- Source: Portaria 299/2016 [corpo] art. 12 n.º 2-5 (vigor 2026-02-01). Medical and psychological assessments
are Apto/Não apto; the others are quantitative on 0..20. -/
def isQualitative : Method → Bool
  | .medico | .psicologica => true
  | _ => false

/-- Source: Portaria 299/2016 [corpo] art. 12 n.º 8 (vigor 2026-02-01). Exclusion after a method: Não apto, or
below 9,5 valores; the next method is then not applied. -/
def excludedBy : MethodResult → Bool
  | .quant h => decide (h < passMark)
  | .apto => false
  | .naoApto => true

/-- Source: Portaria 299/2016 [corpo] art. 12 n.º 9 (vigor 2026-02-01). Physical tests are passed only with the
overall pass of n.º 8 and a positive score (read: ≥ 9,5) in every individual test. -/
def physicalApproved (overall : Nat) (tests : List Nat) : Bool :=
  decide (passMark ≤ overall) && tests.all (fun t => decide (passMark ≤ t))

/-- Source: Portaria 299/2016 [corpo] art. 12 n.º 10 (vigor 2026-02-01). Final weights (percent, summing to 100):
knowledge tests, curricular assessment and professional interview each at least 30 % when used. -/
def finalWeightsValid (weights : List (Method × Nat)) : Bool :=
  (weights.map Prod.snd).sum == 100 &&
    weights.all (fun (m, w) =>
      match m with
      | .conhecimentos | .curricular | .entrevistaProfissional => decide (30 ≤ w)
      | _ => true)

theorem interview_pass_iff (l : InterviewLevel) :
    excludedBy (.quant (interviewScore l)) = false ↔
      (l = .elevado ∨ l = .bom ∨ l = .suficiente) := by
  cases l <;> decide

/-- A strong physical overall score does not compensate one failed individual test. -/
theorem physical_one_failure_fails (overall : Nat) (tests : List Nat) (t : Nat) (ht : t < passMark) :
    physicalApproved overall (t :: tests) = false := by
  simp [physicalApproved, List.all_cons]; omega

/-- If the three 30 %-floor methods are all used, any other quantitative method weighs at most 10 %. -/
theorem other_weight_le_10 (wc wcur we wo : Nat)
    (h : finalWeightsValid [(.conhecimentos, wc), (.curricular, wcur), (.entrevistaProfissional, we),
      (.fisicas, wo)] = true) : wo ≤ 10 := by
  simp [finalWeightsValid] at h; omega

/-! ## Art. 13 — publication -/

/-- Dates on which each mandatory publication is made / available. -/
structure Publication where
  diarioRepublica : Date
  bep : Date
  sitioDGRSP : Date
  jornal : Date
  deriving Repr

/-- Source: Portaria 299/2016 [corpo] art. 13 n.º 1 a)-d) (vigor 1900-01-01). Integral DR publication; BEP form
available by the first working day after it; DGRSP website extract from the DR date; national newspaper extract
within 3 working days of the DR publication. -/
def publicationCompliant (isWorkingDay : Date → Bool) (p : Publication) : Bool :=
  withinWD isWorkingDay p.diarioRepublica p.bep 1 &&
    decide (p.sitioDGRSP ≤ p.diarioRepublica) &&
    withinWD isWorkingDay p.diarioRepublica p.jornal 3

/-! ## Art. 15 and 17 — jury -/

/-- A jury member, with the attributes art. 15 tests. -/
structure Member where
  trainedForPost : Bool
  humanResources : Bool
  lowerComplexityCareer : Bool
  dirigente : Bool
  deriving Repr

/-- A jury: president and vogais. -/
structure Jury where
  president : Member
  vogais : List Member
  deriving Repr

def Jury.members (j : Jury) : List Member := j.president :: j.vogais

/-- Source: Portaria 299/2016 [corpo] art. 15 n.º 1-4, 8 (vigor 1900-01-01). President plus two vogais (four when a
highly complex procedure is foreseen); one member trained or experienced in the post; no member in a lower
complexity career unless a dirigente; an HR member whenever possible. -/
def juryValid (highComplexity hrMemberPossible : Bool) (j : Jury) : Bool :=
  (j.vogais.length == 2 || (highComplexity && j.vogais.length == 4)) &&
    j.members.any (·.trainedForPost) &&
    j.members.all (fun m => !m.lowerComplexityCareer || m.dirigente) &&
    (!hrMemberPossible || j.members.any (·.humanResources))

/-- Source: Portaria 299/2016 [corpo] art. 17 n.º 1 (vigor 1900-01-01). A deliberation needs all members present
and is adopted by majority of the nominal votes. -/
def deliberationAdopted (allPresent : Bool) (votes : List Bool) : Bool :=
  allPresent && decide ((votes.filter id).length * 2 > votes.length)

/-- A valid jury has an odd number of members (3 or 5). -/
theorem jury_size_odd (hc hr : Bool) (j : Jury) (h : juryValid hc hr j = true) :
    j.members.length % 2 = 1 := by
  simp [juryValid, Jury.members] at h ⊢
  omega

/-- With all members of a valid jury voting, a vote never ties: either the motion or its rejection has a majority. -/
theorem no_tie (hc hr : Bool) (j : Jury) (h : juryValid hc hr j = true) (votes : List Bool)
    (hv : votes.length = j.members.length) :
    (votes.filter id).length * 2 ≠ votes.length := by
  have := jury_size_odd hc hr j h
  omega

/-! ## Art. 16 n.º 2 h) — access to documents -/

/-- Source: Portaria 299/2016 [corpo] art. 16 n.º 2 h) (vigor 1900-01-01). The jury gives access to minutes and
documents, or issues certificates, within 3 working days of the written request. -/
def accessTimely (isWorkingDay : Date → Bool) (request delivered : Date) : Bool :=
  withinWD isWorkingDay request delivered 3

/-! ## Art. 19 — application period -/

/-- Source: Portaria 299/2016 [corpo] art. 19 (vigor 2026-02-01). Applications within 10 working days of the DR
publication of the notice. -/
def applicationTimely (isWorkingDay : Date → Bool) (noticeDR submitted : Date) : Bool :=
  withinWD isWorkingDay noticeDR submitted 10

/-! ## Art. 21 — documents -/

/-- Recruitment types of art. 21: n.º 1 (admission to the guard CFI) and n.º 2 (guarda principal, chefe,
chefe principal, comissário). -/
inductive Recruitment where
  | guardaCFI | promotion
  deriving DecidableEq, Repr

/-- Documents listed in art. 21 n.º 1 and 2. -/
inductive Doc where
  | identificacao | habilitacoes12Ano | registoCriminal | deveresMilitares | situacaoMilitar
  | tempoServicoFA | atestadoMedico
  | curriculo | habilitacoes | comprovativosFormacao | declaracaoRH | declaracaoFuncoes
  deriving DecidableEq, Repr

/-- Candidate facts relevant to which documents are due. -/
structure Applicant where
  servedMilitary : Bool
  claimsMilitaryIncentive : Bool
  worksAtDGRSP : Bool
  deriving Repr

/-- Source: Portaria 299/2016 [corpo] art. 21 n.º 1-3 (vigor 2026-02-01). Documents the candidate must submit:
n.º 1 list for the CFI (e) only if served in the military, f) only if claiming the incentive scheme); n.º 2 list
for promotions, minus d) and e) for DGRSP staff, which the jury obtains officiously (n.º 3). -/
def requiredDocs : Recruitment → Applicant → List Doc
  | .guardaCFI, a =>
      [.identificacao, .habilitacoes12Ano, .registoCriminal, .deveresMilitares] ++
      (if a.servedMilitary then [.situacaoMilitar] else []) ++
      (if a.claimsMilitaryIncentive then [.tempoServicoFA] else []) ++ [.atestadoMedico]
  | .promotion, a =>
      [.curriculo, .habilitacoes, .comprovativosFormacao] ++
      (if a.worksAtDGRSP then [] else [.declaracaoRH, .declaracaoFuncoes]) ++ [.identificacao]

/-- Source: Portaria 299/2016 [corpo] art. 21 n.º 1 g) (vigor 2026-02-01). The medical certificate must be issued
within the application period (the 10 working days of art. 19). -/
def atestadoDateValid (isWorkingDay : Date → Bool) (noticeDR issued : Date) : Bool :=
  withinWD isWorkingDay noticeDR issued 10

/-- Source: Portaria 299/2016 [corpo] art. 21 n.º 2 d)-e) (vigor 2026-02-01). The HR and functions declarations
must bear a date later than the opening notice. -/
def declarationDateValid (notice dated : Date) : Bool := decide (notice < dated)

/-- Source: Portaria 299/2016 [corpo] art. 21 n.º 4 (vigor 2026-02-01). Services issue the requested documents
within 5 working days of the request. -/
def issueTimely (isWorkingDay : Date → Bool) (request issued : Date) : Bool :=
  withinWD isWorkingDay request issued 5

/-- Source: Portaria 299/2016 [corpo] art. 21 n.º 6 (vigor 2026-02-01). A supplementary period may be granted
only when the late submission is not due to the candidate's dolo or negligence. -/
def supplementaryPeriodAllowed (lateDueToDoloOrNegligence : Bool) : Bool := !lateDueToDoloOrNegligence

/-- Source: Portaria 299/2016 [corpo] art. 21 n.º 5-7 (vigor 2026-02-01). Exclusion: a false or falsified
document; or a missing document whose lack prevents admission or evaluation and was not delivered within a
supplementary period granted under n.º 6. -/
def excludedForDocuments (falseDocument missingBlocksAdmission supplementaryGranted deliveredInSupplementary
    : Bool) : Bool :=
  falseDocument || (missingBlocksAdmission && !(supplementaryGranted && deliveredInSupplementary))

/-- Literal reading of n.º 1-2 "sob pena de exclusão": any missing required document excludes. -/
def excludedLiteralN1N2 (anyMissing : Bool) : Bool := anyMissing

theorem art21_readings_differ :
    excludedLiteralN1N2 true = true ∧ excludedForDocuments false false false false = false := by decide

/-! ## Art. 22 — verification of applications -/

/-- Source: Portaria 299/2016 [corpo] art. 22 n.º 1-2 (vigor 2026-02-01). Verification within 10 working days
after the application deadline, 15 if more than 1000 applications. -/
def verificationDays (applications : Nat) : Nat := if applications > 1000 then 15 else 10

/-- Source: Portaria 299/2016 [corpo] art. 22 n.º 1-2 (vigor 2026-02-01). Verification is timely. -/
def verificationTimely (isWorkingDay : Date → Bool) (applications : Nat) (deadline done : Date) : Bool :=
  withinWD isWorkingDay deadline done (verificationDays applications)

/-- What follows the verification. -/
inductive AfterVerification where
  | notifyAndStartMethods  -- 22 n.º 3
  | exclusionHearing       -- 22 n.º 4 → art. 25
  deriving DecidableEq, Repr

/-- Source: Portaria 299/2016 [corpo] art. 22 n.º 3-4 (vigor 2026-02-01). With no exclusions, candidates are
notified within 5 working days and the methods start; otherwise art. 25 applies. -/
def afterVerification (anyExcluded : Bool) : AfterVerification :=
  if anyExcluded then .exclusionHearing else .notifyAndStartMethods

/-- Source: Portaria 299/2016 [corpo] art. 22 n.º 3 (vigor 2026-02-01). Notification when nobody is excluded:
within 5 working days of the end of the verification. -/
def noExclusionNotifyTimely (isWorkingDay : Date → Bool) (verificationEnd notified : Date) : Bool :=
  withinWD isWorkingDay verificationEnd notified 5

theorem verification_cliff : verificationDays 1000 = 10 ∧ verificationDays 1001 = 15 := by decide

/-! ## Art. 25 and 26 — exclusion, notification, hearing -/

/-- Notification forms of art. 25 n.º 2. -/
inductive NotificationForm where
  | email | oficioRegistado | pessoal | avisoDR
  deriving DecidableEq, Repr

/-- Source: Portaria 299/2016 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Excluded candidates are notified for the
hearing within 5 working days of the end of the art. 22 n.º 1 verification. -/
def exclusionNotifyTimely (isWorkingDay : Date → Bool) (verificationEnd notified : Date) : Bool :=
  withinWD isWorkingDay verificationEnd notified 5

/-- Source: Portaria 299/2016 [corpo] art. 26 n.º 1 a)-d) (vigor 2026-02-01). Start of the hearing period: e-mail
receipt; registration of the letter plus the 3-day postal dilation; personal notification; DR notice. -/
def hearingStart : NotificationForm → Date → Date
  | .email, d => d
  | .oficioRegistado, d => Date.addDays d 3
  | .pessoal, d => d
  | .avisoDR, d => d

/-- Source: Portaria 299/2016 [corpo] art. 25 n.º 1 (vigor 1900-01-01). The interested party has 10 working days,
counted from the art. 26 n.º 1 start, to make submissions. -/
def submissionTimely (isWorkingDay : Date → Bool) (form : NotificationForm) (notifDate submitted : Date) :
    Bool :=
  withinWD isWorkingDay (hearingStart form notifDate) submitted 10

/-- Source: Portaria 299/2016 [corpo] art. 26 n.º 2-3 (vigor 2026-02-01). The jury decides the issues raised within
10 working days, 15 when more than 150 interested parties were heard. -/
def hearingDecisionDays (heard : Nat) : Nat := if heard > 150 then 15 else 10

/-- Source: Portaria 299/2016 [corpo] art. 26 n.º 4 (vigor 2026-02-01). When the decision period lapses without a
deliberation the jury must justify the omission in writing (read: for either period). -/
def justificationRequired (isWorkingDay : Date → Bool) (heard : Nat) (hearingEnd : Date)
    (decidedBy : Option Date) (today : Date) : Bool :=
  match decidedBy with
  | some d => !withinWD isWorkingDay hearingEnd d (hearingDecisionDays heard)
  | none => decide (hearingEnd ≤ today) &&
      !dentroDeDiasUteis (porData isWorkingDay) hearingEnd (hearingDecisionDays heard) today

/-- Hearing ended on Friday, 9 January 2026, with no deliberation: the jury must justify the
omission from Saturday the 24th. -/
example : [23, 24].map (fun d => justificationRequired (fun t => decide (t.weekday < 5)) 100
    ⟨2026, 1, 9⟩ none ⟨2026, 1, d⟩) = [false, true] := by decide +kernel

/-- Literal reading of 26 n.º 4 ("prazo referido no número anterior" = n.º 3 only): duty only above 150. -/
def justificationRequiredLiteral (isWorkingDay : Date → Bool) (heard : Nat) (hearingEnd : Date)
    (decidedBy : Option Date) (today : Date) : Bool :=
  decide (heard > 150) && justificationRequired isWorkingDay heard hearingEnd decidedBy today

theorem art26_justification_readings_differ :
    justificationRequired (fun _ => true) 100 ⟨2026, 1, 1⟩ none ⟨2026, 3, 1⟩ = true ∧
    justificationRequiredLiteral (fun _ => true) 100 ⟨2026, 1, 1⟩ none ⟨2026, 3, 1⟩ = false := by
  decide

/-! ## Art. 27 — start of the selection methods -/

/-- Source: Portaria 299/2016 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Admitted candidates are convoked within 5
working days, by an art. 25 n.º 2 form, with place, date and time. -/
def convocationValid (isWorkingDay : Date → Bool) (admissionDate convoked : Date)
    (statesPlaceDateTime : Bool) : Bool :=
  withinWD isWorkingDay admissionDate convoked 5 && statesPlaceDateTime

/-- Source: Portaria 299/2016 [corpo] art. 27 n.º 2 (vigor 1900-01-01). A candidate excluded or failed may be
called conditionally to the next methods only if a hierarchical appeal was lodged. -/
def conditionalCallPermitted (excludedOrFailed appealLodged : Bool) : Bool :=
  excludedOrFailed && appealLodged

/-! ## Art. 29 — final ranking -/

/-- Source: Portaria 299/2016 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Final score = weighted arithmetic mean
(weights in percent) of the quantitative scores (hundredths), floored to the hundredth. -/
def finalScore (scores : List (Nat × Nat)) : Nat :=
  (scores.map (fun p => p.1 * p.2)).sum / 100

/-- Source: Portaria 299/2016 [corpo] art. 29 n.º 2 (vigor 1900-01-01). The final list is drawn up within 10
working days of the last selection method. -/
def finalListTimely (isWorkingDay : Date → Bool) (lastMethod list : Date) : Bool :=
  withinWD isWorkingDay lastMethod list 10

theorem weighted_sum_ge (l : List (Nat × Nat)) (h : ∀ p ∈ l, passMark ≤ p.2) :
    passMark * (l.map Prod.fst).sum ≤ (l.map (fun p => p.1 * p.2)).sum := by
  induction l with
  | nil => simp
  | cons p t ih =>
    obtain ⟨w, s⟩ := p
    have hs : passMark ≤ s := h (w, s) (by simp)
    have iht := ih (fun q hq => h q (by simp [hq]))
    simp only [List.map_cons, List.sum_cons]
    have : passMark * w ≤ w * s := by
      rw [Nat.mul_comm]; exact Nat.mul_le_mul_left w hs
    rw [Nat.mul_add]; omega

/-- Every candidate who passed every method (each ≥ 9,5) ends with a final score of at least 9,5. -/
theorem approved_final_ge_pass (l : List (Nat × Nat)) (hw : (l.map Prod.fst).sum = 100)
    (h : ∀ p ∈ l, passMark ≤ p.2) : passMark ≤ finalScore l := by
  have := weighted_sum_ge l h
  rw [hw] at this
  unfold finalScore
  unfold passMark at *
  omega

/-! ## Art. 31 — homologation -/

/-- Who homologates the final list. -/
inductive Authority where
  | diretorGeral | membroGovernoJustica
  deriving DecidableEq, Repr

/-- Source: Portaria 299/2016 [corpo] art. 31 n.º 2-3 (vigor 2026-02-01). The director-general homologates, unless
he sits on the jury, in which case the government member for justice does. -/
def homologationAuthority (dgOnJury : Bool) : Authority :=
  if dgOnJury then .membroGovernoJustica else .diretorGeral

/-- Source: Portaria 299/2016 [corpo] art. 31 n.º 2 (vigor 2026-02-01). The list is submitted for homologation
within 5 working days of the end of the hearing. -/
def homologationSubmissionTimely (isWorkingDay : Date → Bool) (hearingEnd submitted : Date) : Bool :=
  withinWD isWorkingDay hearingEnd submitted 5

/-- Source: Portaria 299/2016 [corpo] art. 31 n.º 4-5 (vigor 2026-02-01). Every candidate, including those excluded
during the methods, is notified of the homologation, by an art. 25 n.º 2 form. -/
def notifiedOfHomologation (_excludedDuringMethods : Bool) (_form : NotificationForm) : Bool := true

/-! ## Art. 12 n.º 11 and 33 — call to the course -/

/-- Courses that allow a surplus call. -/
inductive Course where
  | cfiGuarda | chefe | comissario
  deriving DecidableEq, Repr

/-- Source: Portaria 299/2016 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Surplus admissible above the posts put to
competition: only for chefe and comissário courses, by despacho, at most 20 % of the posts. -/
def surplusAllowed (c : Course) (despacho : Bool) (posts surplus : Nat) : Bool :=
  surplus == 0 || (c != .cfiGuarda && despacho && decide (100 * surplus ≤ 20 * posts))

/-- Source: Portaria 299/2016 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Number of approved candidates called, in
order of the final list, up to the vacancies (plus any admissible n.º 2 surplus). Also art. 12 n.º 11. -/
def calledToCourse (approved vacancies surplus : Nat) : Nat := min approved (vacancies + surplus)

/-- Fewer than 5 posts: no surplus is possible. -/
theorem no_surplus_below_5 (c : Course) (d : Bool) (posts surplus : Nat) (hp : posts < 5)
    (h : surplusAllowed c d posts surplus = true) : surplus = 0 := by
  rcases Nat.eq_zero_or_pos surplus with h0 | hpos
  · exact h0
  · have hne : surplus ≠ 0 := by omega
    simp [surplusAllowed, hne] at h
    have := h.2
    omega

/-! ## Art. 34 — recruitment -/

/-- Source: Portaria 299/2016 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Allocation quota for high-complexity
prisons: at most 15 % of the vacancies, set by despacho. -/
def quotaValid (despacho : Bool) (vacancies quota : Nat) : Bool :=
  quota == 0 || (despacho && decide (100 * quota ≤ 15 * vacancies))

/-- Source: Portaria 299/2016 [corpo] art. 34 n.º 3 (vigor 1900-01-01). First placement as chefe principal (SVS
head) or comissário follows the candidate's preference, unless the DG decides otherwise in a reasoned act in the
special interest of the service. -/
def placementFollowsPreference (specialInterest reasonedActDG : Bool) : Bool :=
  !(specialInterest && reasonedActDG)

/-- Source: Portaria 299/2016 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Recruitment by decreasing final ranking:
candidate `a` (higher score) is recruited no later than `b`. -/
def recruitedBefore (scoreA scoreB : Nat) : Bool := decide (scoreB ≤ scoreA)

theorem no_quota_below_7 (d : Bool) (v q : Nat) (hv : v < 7) (h : quotaValid d v q = true) : q = 0 := by
  rcases Nat.eq_zero_or_pos q with h0 | hpos
  · exact h0
  · have hne : q ≠ 0 := by omega
    simp [quotaValid, hne] at h
    have := h.2
    omega

/-! ## Art. 37 — recruitment reserve -/

/-- Source: Portaria 299/2016 [corpo] art. 37 n.º 1 (vigor 1900-01-01). An internal reserve is always constituted
when the homologated list has more approved candidates than vacancies. -/
def reserveConstituted (approved vacancies : Nat) : Bool := decide (approved > vacancies)

/-- Source: Portaria 299/2016 [corpo] art. 37 n.º 2 (vigor 1900-01-01). The reserve is used for identical posts
needed within 18 months of homologation. -/
def reserveUsable (approved vacancies : Nat) (identicalPosts : Bool) (homologation need : Date) : Bool :=
  reserveConstituted approved vacancies && identicalPosts && decide (homologation ≤ need) &&
    decide (need ≤ addMonths homologation 18)

/-- Source: Portaria 299/2016 [corpo] art. 37 n.º 3-4 (vigor 1900-01-01). A reserve-only procedure may be opened
by the DG only when no candidates remain in a reserve constituted under n.º 1 and 2. -/
def reserveOnlyProcedureAllowed (candidatesInLiveReserve : Nat) : Bool := candidatesInLiveReserve == 0

theorem psych_validity_eq_reserve_window (approved vacancies : Nat) (h : approved > vacancies)
    (hom use : Date) :
    reserveUsable approved vacancies true hom use = psychResultReusable true true true hom use := by
  simp [reserveUsable, psychResultReusable, reserveConstituted, psychValidityEnd, h]

/-! ## Art. 38 — documents -/

/-- Source: Portaria 299/2016 [corpo] art. 38 n.º 1-2 (vigor 1900-01-01). Documents are destroyed when restitution
was not requested within one year of the end of the procedure; if the procedure was litigated, only after the
judicial decision has been executed. -/
def mayDestroy (procedureEnd today : Date) (restitutionRequested litigated decisionExecuted : Bool) : Bool :=
  (!litigated || decisionExecuted) && !restitutionRequested && decide (addMonths procedureEnd 12 < today)

/-- Source: Portaria 299/2016 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Restitution of documents of a litigated
procedure only after execution of the judicial decision. -/
def mayRestitute (litigated decisionExecuted : Bool) : Bool := !litigated || decisionExecuted

end Law.Acts.Portaria_299_2016.P007
