import Law.Common

/-!
# Decreto Legislativo Regional n.º 2/2005/A (pessoal dirigente, Açores) — batch 007

## Articles formalized
Context `corpo`: 2, 3, 3-B, 4, 5, 5-A, 6, 7, 11. Nothing triaged
(`results/triage/DLR_2_2005_A_007.jsonl` is empty).

## Modelling choices and readings
* Art. 2: the lists are open ("designadamente"); only the named posts are classified. N.º 5 (an inspector regional
  outside the 1.º grau by its organic diploma) is an input; such a post leaves the 1.º grau of direção superior.
* Art. 3 n.º 4 and art. 6 n.º 7 (no designations between dissolution/convocation and parliamentary confirmation) are
  modelled on a three-state political calendar; theorem `blackout_art3_eq_art6` shows the two windows coincide.
* Day periods (art. 4 n.º 6, art. 5 n.º 1, 8, 10, art. 7 n.º 4) are counts of days given by the caller; the act does
  not say whether they are calendar or working days (the CPA counting rule is not encoded).
* Art. 5 n.º 5: "nos 180 dias anteriores à abertura" is read with `Date.toDays`: substitution service ending on a day
  `e` with `opening.toDays - e.toDays ≤ 180` (or still ongoing) counts.
* Art. 5 vs art. 5-A: the DB notes say DLR 20/2026/A (art. 8 and 11) rewrote art. 3–5 and revoked art. 5-A with
  effect from the entry into force of the 2027 Azores budget, applying only to procedures started after that date.
  Both jury compositions are encoded, selected by `JuryRegime` from the procedure start and that entry-into-force
  date (an input). So the two juries do not conflict (theorem `jury_president_differs`).
* Art. 6: pay is an index of the "regime geral"; the money value of an index point is a parameter.
* Art. 7 n.º 4 "a comunicar ao interessado no prazo máximo de 60 dias antes do seu termo" has two readings: (A) the
  communication must come at least 60 days before the term; (B) it may come at most 60 days before the term. Both are
  encoded; `coord_notice_readings_differ` gives the cases where they disagree. Without an express confirmation the
  functions cease in either reading.
* Art. 7 n.º 7: supplement = 10 % (10 000 milli-percent) of the base pay of the original category, via `Law.scaled`.
* Art. 11 n.º 2: whether the official held a dirigente post for "pelo menos, três anos seguidos" before Lei 2/2004
  entered into force is a `Bool` input (that date was not read here).

## Notes (not findings)
* Art. 5 n.º 9 "aplica-se o disposto no n.º 6" when the jury cannot replace a candidate who withdrew: n.º 6 is the
  jury's proposal step; read literally the jury makes a new proposal. Encoded as such (`afterWithdrawal`).
* Art. 2 n.º 3 maps Lei 2/2004 titles to regional ones; n.º 4 repeats the subdirector mapping for organic diplomas.

## Findings
* Art. 5 n.º 10: the 20-day deadline to appoint runs "a contar da data do recebimento das propostas de designação
  referidas no n.º 5 ou no n.º 7". In this wording (DLR 20/2026/A) n.º 5 is the rule on substitution
  experience and contains no proposal; the jury's "proposta de designação" is in n.º 6. Only the
  reference is wrong: the 20 days do apply to the proposal of n.º 6, the ordinary one, as in the
  parallel rule of Lei 2/2004 art. 19 n.º 12, which names the number of the jury's proposal (n.º 8).
  `appointment_deadline_literal_misses_n6` shows what the letter alone would leave out.

## Left out
Art. 3 n.º 9, art. 5 n.º 2, 4, 12–17, art. 6 n.º 4–6, art. 7 n.º 3, 5, art. 11 n.º 1:
descriptive tasks, publication and procedural effects with no decidable condition beyond what is encoded.
-/

namespace Law.Acts.DLR_2_2005_A.P007

open Law

/-! ## Art. 2 — Cargos dirigentes -/

inductive Post where
  | directorRegional | secretarioGeral | inspectorRegional | presidente
  | subdirectorRegional | vicePresidente | vogalDirecao
  | directorServicos | chefeDivisao
  deriving DecidableEq, Repr

inductive Category where
  | superior1 | superior2 | intermediate1 | intermediate2 | otherDirigente
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 2 n.º 1, 2, 5 (vigor 2009-10-15). Category of each named post; an inspector
regional not placed in the 1.º grau by its organic diploma falls in the other dirigente posts. -/
def category (inspectorInSuperior1 : Bool) : Post → Category
  | .directorRegional | .secretarioGeral | .presidente => .superior1
  | .inspectorRegional => if inspectorInSuperior1 then .superior1 else .otherDirigente
  | .subdirectorRegional | .vicePresidente | .vogalDirecao => .superior2
  | .directorServicos => .intermediate1
  | .chefeDivisao => .intermediate2

inductive NationalTitle where
  | directorGeral | inspectorGeral | subdirectorGeral
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 2 n.º 3, 4 (vigor 2009-10-15). Lei 2/2004 references to director-geral,
inspector-geral and subdirector-geral apply to director regional, inspector regional and subdirector regional. -/
def regionalEquivalent : NationalTitle → Post
  | .directorGeral => .directorRegional
  | .inspectorGeral => .inspectorRegional
  | .subdirectorGeral => .subdirectorRegional

/-- The mapping keeps director-geral and subdirector-geral at different grades, but inspector-geral lands in the
1.º grau only when the organic diploma places the inspector regional there. -/
theorem inspector_mapping_depends_on_organic_law :
    category true (regionalEquivalent .inspectorGeral) = .superior1 ∧
    category false (regionalEquivalent .inspectorGeral) = .otherDirigente := by decide

/-! ## Art. 3 — Direção superior -/

/-- Political calendar for the designation blackout. -/
inductive PoliticalState where
  | normal                      -- government in full functions
  | dissolvedOrElectionsCalled  -- after convocation of elections or dismissal of the Government
  | awaitingConfirmation        -- new Government appointed, not yet confirmed by Parliament
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 3 n.º 4 (vigor 1900-01-01). No designations for direção superior between the
convocation of elections or the dismissal of the Government and the parliamentary confirmation of the new one. -/
def superiorBlackout : PoliticalState → Bool
  | .normal => false
  | _ => true

/-- Source: DLR 2/2005/A [corpo] art. 3 n.º 1 (vigor 1900-01-01). Recruitment by choice among licensed persons,
whether or not bound to the public administration, with adequate competence, aptitude, experience and training. -/
def superiorEligible (licenciado adequateProfile : Bool) : Bool := licenciado && adequateProfile

inductive Appointer where
  | jointPresidentAndMember   -- despacho conjunto do Presidente do Governo e do membro competente
  | member                    -- despacho do membro do Governo competente
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 3 n.º 3 (vigor 1900-01-01). Who appoints: 1.º grau by joint despacho of the
President and the competent member, 2.º grau by the competent member; comissão for the mandate of the Government. -/
def superiorAppointer (firstGrade : Bool) : Appointer :=
  if firstGrade then .jointPresidentAndMember else .member

/-- Source: DLR 2/2005/A [corpo] art. 3 n.º 3, 4 (vigor 1900-01-01). A designation for direção superior is valid when
the person is eligible and it is not made inside the blackout. -/
def superiorDesignationValid (s : PoliticalState) (licenciado adequateProfile : Bool) : Bool :=
  superiorEligible licenciado adequateProfile && !superiorBlackout s

/-- Source: DLR 2/2005/A [corpo] art. 3 n.º 8 (vigor 1900-01-01). Effects from the date of the despacho unless
another date is expressly fixed. -/
def superiorEffectDate (despacho : Date) (fixed : Option Date) : Date := fixed.getD despacho

inductive Interim where
  | gestaoCorrenteOrSubstituicao
  | none
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 3 n.º 10 (vigor 1900-01-01). When the comissão ends with the term of the
Government members' mandate, functions continue in current management or substitution until a new holder. -/
def superiorInterim (endedByMandateTerm newHolderDesignated : Bool) : Interim :=
  if endedByMandateTerm && !newHolderDesignated then .gestaoCorrenteOrSubstituicao else .none

/-! ## Art. 3-B — Apoio de secretariado -/

/-- Source: DLR 2/2005/A [corpo] art. 3-B (vigor 2009-10-15). Maximum number of secretarial workers who may support a
post: one for direção superior de 1.º grau, none otherwise. -/
def maxSecretaries : Category → Nat
  | .superior1 => 1
  | _ => 0

/-! ## Art. 4 — Recrutamento para a direção intermédia -/

structure IntermediateCandidate where
  publicEmploymentIndefinite : Bool  -- vínculo de emprego público por tempo indeterminado
  licenciado : Bool
  competenceAndAptitude : Bool       -- judgment
  qualifyingYears : Nat              -- years under public employment in posts requiring a licenciatura
  extinctSpecialCareerTechnician : Bool  -- técnico superior of an extinct special career of the service (n.º 2)
  deriving Repr

/-- Source: DLR 2/2005/A [corpo] art. 4 n.º 1 (vigor 1900-01-01). Years of qualifying experience required: four for
the 1.º grau, two for the 2.º grau. -/
def requiredYears (firstGrade : Bool) : Nat := if firstGrade then 4 else 2

/-- Source: DLR 2/2005/A [corpo] art. 4 n.º 1, 2 (vigor 1900-01-01). Eligibility for direção intermédia; where the
organic law expressly provides, a técnico superior of an extinct special career qualifies without a degree. -/
def intermediateEligible (firstGrade organicLawAllowsN2 : Bool) (c : IntermediateCandidate) : Bool :=
  c.publicEmploymentIndefinite && c.competenceAndAptitude &&
  decide (requiredYears firstGrade ≤ c.qualifyingYears) &&
  (c.licenciado || (organicLawAllowsN2 && c.extinctSpecialCareerTechnician))

/-- Eligibility for the 1.º grau implies eligibility for the 2.º grau. -/
theorem intermediate_first_implies_second (o : Bool) (c : IntermediateCandidate)
    (h : intermediateEligible true o c = true) : intermediateEligible false o c = true := by
  simp only [intermediateEligible, requiredYears, Bool.and_eq_true, decide_eq_true_eq, if_true,
    Bool.false_eq_true, if_false] at *
  exact ⟨⟨h.1.1, by omega⟩, h.2⟩

inductive ProfileOutcome where
  | homologated | altered | tacitlyHomologated | pending
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 4 n.º 6, 7 (vigor 1900-01-01). Within 20 days of the CReSAPRA proposal the
member homologates it or alters it with express reasons; otherwise it is tacitly homologated. `act` is the member's
act and the day (counted from the proposal) on which it was taken. -/
def profileOutcome (daysElapsed : Nat) (act : Option (Bool × Nat)) : ProfileOutcome :=
  match act with
  | some (alter, day) =>
      if day ≤ 20 then (if alter then .altered else .homologated)
      else .tacitlyHomologated
  | none => if daysElapsed ≤ 20 then .pending else .tacitlyHomologated

/-- An alteration taken after day 20 has no effect: the profile is tacitly homologated. -/
theorem late_alteration_ineffective (n day : Nat) (h : 20 < day) :
    profileOutcome n (some (true, day)) = .tacitlyHomologated := by
  simp [profileOutcome, Nat.not_le.mpr h]

/-! ## Art. 5 — Seleção e provimento da direção intermédia -/

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 1 (vigor 1900-01-01). The notice is published for 10 days, always with
curricular evaluation and interview. -/
def noticeValid (daysPublished : Nat) (curricular interview : Bool) : Bool :=
  decide (10 ≤ daysPublished) && curricular && interview

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 5 (vigor 1900-01-01). Substitution in the post being filled, held now or
within the 180 days before the opening, may not be an autonomous valuation factor. `substEnd = none` means ongoing. -/
def substitutionExperienceBarred (heldInSubstitution : Bool) (substEnd : Option Date) (opening : Date) : Bool :=
  heldInSubstitution &&
  match substEnd with
  | none => true
  | some e => decide (opening.toDays ≤ e.toDays + 180)

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 8 (vigor 1900-01-01). If the proposed candidate withdraws within 20 days
of the proposal being presented, the member may ask the jury for another candidate. -/
def mayAskReplacement (withdrew : Bool) (withdrawalDay : Nat) : Bool := withdrew && decide (withdrawalDay ≤ 20)

inductive NextStep where
  | replacementCandidate | newProposal_n6 | none
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 8, 9 (vigor 1900-01-01). After a withdrawal within 20 days: the jury
names another candidate if it can; otherwise n.º 6 applies (literal reading: a new proposal by the jury). -/
def afterWithdrawal (withdrew : Bool) (withdrawalDay : Nat) (memberAsks juryCanReplace : Bool) : NextStep :=
  if mayAskReplacement withdrew withdrawalDay && memberAsks then
    (if juryCanReplace then .replacementCandidate else .newProposal_n6)
  else .none

inductive FailureStep where
  | proceed | repeatNotice | choiceWithCReSAPRAEvaluation
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 7 (vigor 1900-01-01). No proposal or a deserted procedure: repeat the
notice; on the same result after the repetition, the member may recruit by choice among people with the profile. -/
def onFailure (noProposalOrDeserted alreadyRepeated : Bool) : FailureStep :=
  if !noProposalOrDeserted then .proceed
  else if alreadyRepeated then .choiceWithCReSAPRAEvaluation else .repeatNotice

/-- Where a designation proposal may come from in art. 5. -/
inductive ProposalSource where
  | juryProposal_n6       -- the jury's proposal (n.º 6)
  | choiceAfterRepeat_n7  -- the route of n.º 7
  deriving DecidableEq, Repr

/-- Paragraph number at which each proposal is found in the current text of art. 5. -/
def paragraphOf : ProposalSource → Nat
  | .juryProposal_n6 => 6
  | .choiceAfterRepeat_n7 => 7

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 10 (vigor 1900-01-01). Literal reading: the 20-day appointment deadline
runs from receipt of the proposals "referidas no n.º 5 ou no n.º 7". Returns the deadline (days) if it applies. -/
def appointmentDeadlineLiteral (p : ProposalSource) : Option Nat :=
  if paragraphOf p = 5 ∨ paragraphOf p = 7 then some 20 else none

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 10 (vigor 1900-01-01). Corrected reading ("n.º 6 ou n.º 7"): the
20-day deadline applies to every proposal. -/
def appointmentDeadlineCorrected (_p : ProposalSource) : Option Nat := some 20

/-- Finding: the reference to n.º 5 misses the jury proposal, which is in n.º 6. The error is in the
reference only; the 20-day deadline applies to that proposal (`appointmentDeadlineCorrected`). -/
theorem appointment_deadline_literal_misses_n6 :
    appointmentDeadlineLiteral .juryProposal_n6 = none ∧
    appointmentDeadlineCorrected .juryProposal_n6 = some 20 ∧
    appointmentDeadlineLiteral .choiceAfterRepeat_n7 = some 20 := by decide

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 10 (vigor 1900-01-01). Comissão de serviço of three years, renewable for
equal periods: end of the comissão after `renewals` renewals, in years from the start. -/
def intermediateComissaoYears (renewals : Nat) : Nat := 3 * (renewals + 1)

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 11 (vigor 1900-01-01). Effects from the despacho unless another date is
expressly fixed. -/
def intermediateEffectDate (despacho : Date) (fixed : Option Date) : Date := fixed.getD despacho

/-! ## Art. 5 n.º 3 and art. 5-A — the jury (two regimes) -/

inductive JuryRegime where
  | legacy5A     -- art. 5-A, for procedures started before the 2027 budget enters into force
  | cresapra5n3  -- art. 5 n.º 3 as amended by DLR 20/2026/A
  deriving DecidableEq, Repr

/-- Regime by procedure start, given the entry into force of the 2027 Azores budget (DB note on art. 5 and 5-A). -/
def juryRegime (procedureStart budget2027InForce : Date) : JuryRegime :=
  if budget2027InForce < procedureStart then .cresapra5n3 else .legacy5A

inductive JuryMember where
  | cresapraPresident | cresapraPermanentVogal | cresapraNonPermanentVogal
  | serviceSuperiorHead | chefeGabinete | peerDirigente | recognisedExpert
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 5-A n.º 1, 2 (vigor 1900-01-01). Legacy jury: president is the service's
direção superior head (or the chefe de gabinete for posts directly under the member), a dirigente of equal or higher
level, and an expert. -/
def jury5A (directlyUnderMember : Bool) : List JuryMember :=
  [if directlyUnderMember then .chefeGabinete else .serviceSuperiorHead, .peerDirigente, .recognisedExpert]

/-- Source: DLR 2/2005/A [corpo] art. 5 n.º 3 (vigor 1900-01-01). CReSAPRA jury: its president (casting vote), a
permanent vogal and a non-permanent vogal from another service of the same department. -/
def jury5n3 : List JuryMember :=
  [.cresapraPresident, .cresapraPermanentVogal, .cresapraNonPermanentVogal]

/-- Jury of a procedure, by regime. -/
def jury (r : JuryRegime) (directlyUnderMember : Bool) : List JuryMember :=
  match r with
  | .legacy5A => jury5A directlyUnderMember
  | .cresapra5n3 => jury5n3

/-- The two regimes never share a president nor any member: the transition fully replaces the jury. -/
theorem jury_president_differs (b : Bool) :
    (jury .legacy5A b).head? ≠ (jury .cresapra5n3 b).head? ∧
    ∀ m, m ∈ jury .legacy5A b → m ∉ jury .cresapra5n3 b := by
  cases b <;> decide

/-! ## Art. 6 — Cargos de direção específica -/

inductive SpecificRoute where
  | firstGradeGeneral   -- n.º 2 a): licenciatura or other higher course
  | firstGradeIsland    -- n.º 3: Santa Maria, São Jorge, Graciosa, Flores, técnico-profissional level
  | secondGrade         -- n.º 2 b)
  deriving DecidableEq, Repr

inductive Island where
  | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr

/-- Source: DLR 2/2005/A [corpo] art. 6 n.º 3 (vigor 1900-01-01). Islands where the 1.º grau may be filled at
técnico-profissional level. -/
def islandExceptionApplies : Island → Bool
  | .santaMaria | .saoJorge | .graciosa | .flores => true
  | _ => false

/-- Source: DLR 2/2005/A [corpo] art. 6 n.º 2, 3 (vigor 1900-01-01). Pay index of the regime geral by route:
830, 560 (island exception) and 510. -/
def specificIndex : SpecificRoute → Nat
  | .firstGradeGeneral => 830
  | .firstGradeIsland => 560
  | .secondGrade => 510

/-- Source: DLR 2/2005/A [corpo] art. 6 n.º 2, 3 (vigor 1900-01-01). Route allowed: 1.º grau with a higher degree,
or on the four islands with técnico-profissional qualifications; 2.º grau with qualifications for the técnica,
técnico-profissional or administrativa careers. Recognised merit is a judgment input. -/
def specificRouteAllowed (r : SpecificRoute) (island : Island) (merit higherDegree tecProfLevel entryQualif : Bool) :
    Bool :=
  merit &&
  match r with
  | .firstGradeGeneral => higherDegree
  | .firstGradeIsland => islandExceptionApplies island && tecProfLevel
  | .secondGrade => entryQualif

/-- Pay in money: index times the value of index point 100 / 100, the value being a parameter (cents). -/
def specificPay (pointValue : Cents) (r : SpecificRoute) : Cents := (specificIndex r : Int) * pointValue

/-- The island exception pays less than the general 1.º grau but more than the 2.º grau. -/
theorem island_index_between :
    specificIndex .secondGrade < specificIndex .firstGradeIsland ∧
    specificIndex .firstGradeIsland < specificIndex .firstGradeGeneral := by decide

/-- Source: DLR 2/2005/A [corpo] art. 6 n.º 7 (vigor 1900-01-01). No nominations after dismissal of the Government
or convocation of elections, nor before parliamentary confirmation of the newly appointed Government. -/
def specificBlackout : PoliticalState → Bool
  | .normal => false
  | .dissolvedOrElectionsCalled => true
  | .awaitingConfirmation => true

/-- The blackout of art. 6 n.º 7 is the same window as art. 3 n.º 4. -/
theorem blackout_art3_eq_art6 (s : PoliticalState) : specificBlackout s = superiorBlackout s := by
  cases s <;> rfl

/-- Source: DLR 2/2005/A [corpo] art. 6 n.º 8 (vigor 1900-01-01). Comissão de serviço for periods of three years. -/
def specificComissaoYears : Nat := 3

/-! ## Art. 7 — Funções de coordenação -/

/-- Source: DLR 2/2005/A [corpo] art. 7 n.º 1, 2 (vigor 1900-01-01). A coordinator may be designated only where the
organic law provides it, no direção post is justified, and the official is in a career of the sector with
qualifying experience (judgment inputs). -/
def coordinatorDesignable (organicProvides noDirectionPostJustified sectorCareer qualifyingExperience : Bool) : Bool :=
  organicProvides && noDirectionPostJustified && sectorCareer && qualifyingExperience

/-- Source: DLR 2/2005/A [corpo] art. 7 n.º 4 (vigor 1900-01-01). Reading A: the confirmation is communicated at
least 60 days before the term. `daysBeforeTerm` = days between communication and term. -/
def coordExtendedA (confirmed : Bool) (daysBeforeTerm : Nat) : Bool := confirmed && decide (60 ≤ daysBeforeTerm)

/-- Source: DLR 2/2005/A [corpo] art. 7 n.º 4 (vigor 1900-01-01). Reading B: the confirmation may be communicated at
most 60 days before the term. -/
def coordExtendedB (confirmed : Bool) (daysBeforeTerm : Nat) : Bool := confirmed && decide (daysBeforeTerm ≤ 60)

/-- Without express confirmation the functions cease under both readings; the readings agree only at exactly 60 days. -/
theorem coord_notice_readings_differ (d : Nat) :
    coordExtendedA false d = false ∧ coordExtendedB false d = false ∧
    (coordExtendedA true d = coordExtendedB true d ↔ d = 60) := by
  simp only [coordExtendedA, coordExtendedB, Bool.false_and, Bool.true_and, true_and]
  constructor
  · intro h
    by_cases h1 : 60 ≤ d <;> by_cases h2 : d ≤ 60 <;> simp_all <;> omega
  · intro h; subst h; decide

/-- Source: DLR 2/2005/A [corpo] art. 7 n.º 4 (vigor 1900-01-01). Each period of coordination lasts three years. -/
def coordPeriodYears : Nat := 3

/-- Source: DLR 2/2005/A [corpo] art. 7 n.º 6 (vigor 1900-01-01). Coordination does not confer exemption from
working hours. -/
def coordHourExemption : Bool := false

/-- Source: DLR 2/2005/A [corpo] art. 7 n.º 7 (vigor 1900-01-01). Supplement of 10 % of the base pay of the original
category (10 000 milli-percent), in units of 10⁻⁵ cent via `Law.scaled`. -/
def coordSupplement (basePay : Cents) : Int := scaled basePay 10000

/-- The supplement, scaled back to cents, never exceeds one tenth of the base pay. -/
theorem coordSupplement_tenth (b : Cents) (h : 0 ≤ b) : coordSupplement b = b * 10000 ∧ coordSupplement b ≤ b * 100000 := by
  unfold coordSupplement scaled; unfold Cents at *; constructor <;> omega

/-! ## Art. 11 — Formação específica supletiva -/

/-- Source: DLR 2/2005/A [corpo] art. 11 n.º 2, 3 (vigor 1900-01-01). The specific training of Lei 2/2004 art. 12 is
not a recruitment requirement for current dirigentes, for officials who before Lei 2/2004 entered into force held a
dirigente post for at least three consecutive years, or during the transitional period fixed by despacho. -/
def trainingRequired (currentDirigente threeYearsConsecutiveBeforeLaw inTransitionalPeriod : Bool) : Bool :=
  !(currentDirigente || threeYearsConsecutiveBeforeLaw || inTransitionalPeriod)

/-- Any one of the three grounds suffices to exempt. -/
theorem training_exempt_any (a b c : Bool) (h : a || b || c) : trainingRequired a b c = false := by
  simp [trainingRequired, h]

end Law.Acts.DLR_2_2005_A.P007
