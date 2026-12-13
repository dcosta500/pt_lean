import Law.Common
import Law.Prazos.Counting

/-!
# Lei 2/2004 — Estatuto do pessoal dirigente (scope, kinds of post, recruitment, commission, cessation, substitution)

## Articles formalized (`Lei 2/2004 [decreto]`)
1, 2, 9, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 26-A, 27.
Triaged (see `results/triage/Lei_2_2004_001.jsonl`): 7 (competences listed, no decidable condition) and 33 (support
staff, the supplement is fixed by another act).

## Modelling choices and readings
* Periods in "dias" are taken as numbers of elapsed days supplied by the caller; the law has no counting rule here, so
  the choice between civil and administrative counting is left outside. "No prazo de N dias" is `elapsed ≤ N`;
  "com a antecedência mínima de N dias" is `N ≤ advance`; "por mais de N dias" is `N < days`.
* Judgment matters ("competência técnica, aptidão, experiência", "fundamentação", the grounds of 25 n.º 1 e)) are `Bool`
  inputs.
* A "grau" is a `Nat`; superior posts have grau 1 or 2 (art. 2 n.º 2), intermediate ones any grau ≥ 1.
* 18 n.º 5/6: an alteration of the competence profile without express reasons is neither a) nor b); it is read as
  falling under n.º 6 (tacit homologation of the Commission's proposal).
* 19 n.º 13: the ban runs from the convocation/demission until the parliamentary investiture, the investiture day
  itself being free.
* 26 n.º 2/3: the indemnity is the monthly difference between base remuneration of the post and of the category of
  origin, times the months left of the commission, capped at the annual difference including the holiday and Christmas
  subsidies, read as 14 monthly payments.
* 27 n.º 3: "passados 90 dias" is read as 90 elapsed days (`90 ≤ elapsed`).

## Findings
None.

## Left out
Art. 1 n.ºs 1-4, 6, 7 (who designates, adaptation by regional or local act), 2 n.º 5-6, 9 n.º 4, 17 n.º 2-3, 18 n.º 2-4 and 7
(who conducts the procedure and what the Commission defines), 19 n.º 2, 3, 7, 16-21 (publication in the DR, non-suspensive
effect, no hearing), 21 n.º 2, 5, 8, 10-16, 26 n.º 6, 27 n.º 2, 6-8.
-/

namespace Law.Acts.Lei_2_2004.P001

open Law Law.Prazos

/-! ## Art. 1 — scope -/

/-- The categories of post of art. 1 n.º 5 to which the statute does not apply. -/
structure ExcludedPost where
  /-- a) bodies and services supporting the President of the Republic, the Assembleia da República and the courts -/
  apoioOrgaosSoberania : Bool
  /-- b) armed forces, security forces and services, internal security bodies, SIRP, GNS, the prison-system service -/
  seguranca : Bool
  /-- c) management bodies of schools -/
  escolas : Bool
  /-- d) management bodies of public administrative health establishments -/
  saude : Bool
  /-- e) Ministry of Foreign Affairs post that must be filled by (or was filled by) diplomatic-career staff, or is in
  the external services -/
  negociosEstrangeiros : Bool
  /-- f) posts integrated in careers -/
  integradosEmCarreiras : Bool

/-- Source: Lei 2/2004 [decreto] art. 1 n.º 5 (vigor 2013-08-30). The statute does not apply to a post in any of the
categories a) to f). -/
def ExcludedPost.excluded (p : ExcludedPost) : Bool :=
  p.apoioOrgaosSoberania || p.seguranca || p.escolas || p.saude || p.negociosEstrangeiros || p.integradosEmCarreiras

/-- Source: Lei 2/2004 [decreto] art. 1 n.º 5 (vigor 2013-08-30). The statute applies to a post of the central, local or
regional administration unless it falls in n.º 5. -/
def applies (isAdministrationPost : Bool) (p : ExcludedPost) : Bool :=
  isAdministrationPost && !p.excluded

/-- Years of the commission of a post filled by designation without concurso under art. 1 n.º 6 and n.º 7. -/
def designatedCommissionYears : Nat := 3

/-- Source: Lei 2/2004 [decreto] art. 1 n.º 8 (vigor 2013-08-30). Designation under n.º 6 or n.º 7: no concurso, a
commission of three years, renewable for an equal period (one renewal of three years; arts. 18-19 apply with
adaptations). Returns the total years if renewed. -/
def designatedTotalYears (renewed : Bool) : Nat :=
  if renewed then designatedCommissionYears + designatedCommissionYears else designatedCommissionYears

/-! ## Art. 2 — kinds of post -/

/-- The titles named in art. 2 n.º 3 and n.º 4. -/
inductive Title
  | directorGeral | secretarioGeral | inspectorGeral | presidente
  | subdirectorGeral | secretarioGeralAdjunto | subinspectorGeral | vicePresidente
  | directorServicos | chefeDivisao
  deriving DecidableEq, Repr

/-- Superior or intermediate direction. -/
inductive Level | superior | intermedia
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 2 n.º 3 and n.º 4 (vigor 2011-12-23). The level and grau of the titles the law
names ("designadamente": other titles may also qualify, these are the ones it fixes). -/
def Title.qualification : Title → Level × Nat
  | .directorGeral | .secretarioGeral | .inspectorGeral | .presidente => (.superior, 1)
  | .subdirectorGeral | .secretarioGeralAdjunto | .subinspectorGeral | .vicePresidente => (.superior, 2)
  | .directorServicos => (.intermedia, 1)
  | .chefeDivisao => (.intermedia, 2)

/-- Source: Lei 2/2004 [decreto] art. 2 n.º 2 (vigor 2011-12-23). A valid classification: superior posts have two grau
(1 or 2), intermediate posts any grau from 1. -/
def validQualification (l : Level) (g : Nat) : Bool :=
  match l with
  | .superior => g == 1 || g == 2
  | .intermedia => 1 ≤ g

/-- Every title named in art. 2 n.º 3-4 has a valid classification under n.º 2. -/
theorem named_titles_valid (t : Title) : validQualification t.qualification.1 t.qualification.2 = true := by
  cases t <;> decide

/-! ## Art. 9 — delegation -/

/-- Who delegates or receives. -/
inductive Holder | membroGoverno | superior1 | superior2 | intermedia | outroTrabalhador
  deriving DecidableEq, Repr

/-- What is delegated. -/
inductive Delegated
  /-- competences relating to the attributions of the service -/
  | atribuicoes
  /-- the delegator's own competences -/
  | propria
  /-- signature of correspondence or of paperwork merely for instruction of files -/
  | assinatura
  deriving DecidableEq, Repr

/-- Whether a holder is a dirigente (any level and grau). -/
def Holder.isDirigente : Holder → Bool
  | .superior1 | .superior2 | .intermedia => true
  | _ => false

/-- Source: Lei 2/2004 [decreto] art. 9 n.º 1, 2 and 3 (vigor 2011-12-23). Delegation that this article allows: members
of the Government to grau-1 superior holders (competences on the attributions); grau-1 superior holders to every level
and grau of dirigentes (own competences); signature of correspondence and instruction paperwork to any public employee
(delegator not restricted). Delegations allowed by other laws are outside this predicate. -/
def mayDelegate (from_ to : Holder) (what : Delegated) : Bool :=
  match what with
  | .atribuicoes => from_ == .membroGoverno && to == .superior1
  | .propria => from_ == .superior1 && to.isDirigente
  | .assinatura => true

/-- A grau-2 superior holder cannot receive a delegation of the Government's attributions under art. 9 n.º 1. -/
theorem no_government_delegation_below_grau1 :
    mayDelegate .membroGoverno .superior2 .atribuicoes = false ∧
    mayDelegate .membroGoverno .intermedia .atribuicoes = false := by decide

/-! ## Art. 17 — incompatibilities -/

/-- Source: Lei 2/2004 [decreto] art. 17 n.º 1 (vigor 2011-12-23). A holder of a superior post may take part in the
governing bodies of a legal person only if it is non-profit (and the law otherwise permits). -/
def mayJoinCorporateBody (nonProfit permittedByLaw : Bool) : Bool := nonProfit && permittedByLaw

/-- Source: Lei 2/2004 [decreto] art. 17 n.º 4 and n.º 5 (vigor 2011-12-23). A person who held a superior post (or was a
member of a government cabinet) is barred from the post of inspector-geral or subinspector-geral (or equivalents) in the
sector of their former activity or advice for three years from cessation; the bar does not stop a return to the
activity held when they took office. `appointment` is the date of the new designation. -/
def barredFromInspection (ceased appointment : Date) (sameSector returnsToPriorActivity : Bool) : Bool :=
  sameSector && !returnsToPriorActivity && decide (appointment.toDays < (addMonths ceased 36).toDays)

/-- Source: Lei 2/2004 [decreto] art. 17 n.º 6 (vigor 2011-12-23). Violation of art. 17 is a ground for ending the
commission. -/
def violationEndsCommission (violated : Bool) : Bool := violated

/-- A return to the prior activity is never barred by n.º 4. -/
theorem return_to_prior_not_barred (c a : Date) (s : Bool) : barredFromInspection c a s true = false := by
  simp [barredFromInspection]

/-- The bar lifts at the third anniversary of the cessation (on the day itself it no longer applies). -/
theorem bar_ends_after_three_years (c : Date) : barredFromInspection c (addMonths c 36) true false = false := by
  simp [barredFromInspection]

/-! ## Art. 18 — recruitment for superior posts -/

/-- Source: Lei 2/2004 [decreto] art. 18 n.º 1 (vigor 2015-10-01). Years since the licenciatura was concluded, counted at
the opening of the concurso, required for a superior post: 10 for grau 1, 8 for grau 2. -/
def degreeYearsRequired (grau : Nat) : Nat := if grau == 1 then 10 else 8

/-- Source: Lei 2/2004 [decreto] art. 18 n.º 1 (vigor 2015-10-01). A candidate to a superior post of the given grau: a
licenciatura concluded at least `degreeYearsRequired` years before the opening, and (judgment inputs) technical
competence, aptitude, experience and adequate training. -/
def eligibleSuperior (grau : Nat) (yearsSinceDegree : Nat) (competent : Bool) : Bool :=
  decide (degreeYearsRequired grau ≤ yearsSinceDegree) && competent

/-- The grau-1 requirement is longer than the grau-2 one. -/
theorem grau1_stricter : degreeYearsRequired 1 = 10 ∧ degreeYearsRequired 2 = 8 := by decide

/-- What the member of the Government did with the proposed competence profile. -/
inductive ProfileAction
  /-- a) homologates -/
  | homologates
  /-- b) alters, with express reasons -/
  | altersFundamented
  /-- an alteration without express reasons (neither a) nor b)) -/
  | altersUnfundamented
  deriving DecidableEq, Repr

/-- Outcome for the profile. -/
inductive ProfileOutcome | homologated | altered | tacitlyHomologated
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 18 n.º 5 and n.º 6 (vigor 2015-10-01). Within 20 days of the presentation of the
proposal the member of the Government either homologates it or alters it with express reasons; otherwise (no action
within 20 days, or an alteration without reasons) the proposal is tacitly homologated. `response` is the days elapsed
when the action was taken, with the action. -/
def profileOutcome : Option (Nat × ProfileAction) → ProfileOutcome
  | some (d, .homologates) => if d ≤ 20 then .homologated else .tacitlyHomologated
  | some (d, .altersFundamented) => if d ≤ 20 then .altered else .tacitlyHomologated
  | some (_, .altersUnfundamented) => .tacitlyHomologated
  | none => .tacitlyHomologated

/-- The profile is altered only by a reasoned alteration within 20 days. -/
theorem altered_iff (r : Option (Nat × ProfileAction)) :
    profileOutcome r = .altered ↔ ∃ d, r = some (d, .altersFundamented) ∧ d ≤ 20 := by
  rcases r with _ | ⟨d, a⟩
  · simp [profileOutcome]
  · cases a <;> by_cases h : d ≤ 20 <;> simp [profileOutcome, h]

/-! ## Art. 19 — selection and appointment for superior posts -/

/-- Days of publicity of the concurso (art. 19 n.º 1). -/
def superiorPublicityDays : Nat := 10

/-- The publicity given to a concurso for a superior post. -/
structure SuperiorPublicity where
  bep : Bool
  governmentPlatform : Bool
  otherPlatforms : Nat
  days : Nat
  indicatesRequirementsProfileMethods : Bool
  avaliacaoCurricular : Bool
  entrevista : Bool

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 1 (vigor 2015-10-01). The concurso is published on the BEP, the government's
electronic platform and at least two other platforms for 10 days, with the requirements, profile and methods, and always
uses curriculum evaluation and an evaluation interview. -/
def SuperiorPublicity.valid (p : SuperiorPublicity) : Bool :=
  p.bep && p.governmentPlatform && decide (2 ≤ p.otherPlatforms) && decide (superiorPublicityDays ≤ p.days) &&
    p.indicatesRequirementsProfileMethods && p.avaliacaoCurricular && p.entrevista

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 4 and n.º 5 (vigor 2015-10-01). A holder of the post immediately below, in
office in the service at the publication date and meeting art. 18, is automatically on the list of candidates, unless
they asked the jury, before the interview, to be excluded. -/
def automaticCandidate (inOfficeAtPublication meetsArt18 askedExclusionBeforeInterview : Bool) : Bool :=
  inOfficeAtPublication && meetsArt18 && !askedExclusionBeforeInterview

/-- Members of the jury of art. 19 n.º 6: the President of the Commission (or designee), a permanent member, a
non-permanent member and a co-opted expert. -/
def superiorJurySize : Nat := 4

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 6 a) (vigor 2015-10-01). The jury is chaired by the president of the
Commission, who has the casting vote: `yes` and `no` count the votes; on a tie the chair's vote decides. -/
def juryDecides (yes no : Nat) (chairYes : Bool) : Bool :=
  if yes = no then chairYes else decide (no < yes)

/-- With the four members the jury always reaches a decision, and the casting vote matters exactly on a 2-2 tie. -/
theorem jury_always_decides (yes no : Nat) (_h : yes + no = superiorJurySize) (c : Bool) :
    (juryDecides yes no c = true ∨ juryDecides yes no c = false) ∧
    (yes ≠ no → juryDecides yes no c = decide (no < yes)) := by
  refine ⟨by cases juryDecides yes no c <;> simp, fun h' => by simp [juryDecides, h']⟩

/-- The tie is possible with four members. -/
theorem tie_possible : ∃ yes no, yes + no = superiorJurySize ∧ yes = no := ⟨2, 2, by decide, rfl⟩

/-- Number of candidates in the jury's proposal of designation (art. 19 n.º 8). -/
def proposalSize : Nat := 3

/-- What the member of the Government may do when the concurso does not give three candidates (n.º 9). -/
inductive Next | designateFromProposal | repeatNotice | recruitByChoice
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 8, n.º 9 and n.º 11 (vigor 2015-10-01). The jury proposes three candidates.
If there are not enough candidates, or the concurso is deserted, the notice is repeated; if the same happens again the
member of the Government may recruit by choice among those who meet the profile (after a non-binding evaluation by the
Commission). `repeated` says whether the notice was already repeated. -/
def nextStep (candidates : Nat) (repeated : Bool) : Next :=
  if proposalSize ≤ candidates then .designateFromProposal
  else if repeated then .recruitByChoice else .repeatNotice

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 10 and n.º 11 (vigor 2015-10-01). If, within 20 days of the proposal being
presented, candidates drop out, the jury may be asked for others; if it cannot, n.º 9 applies. -/
def withdrawalReplacement (daysSinceProposal : Nat) (withdrawals : Bool) (juryCanReplace : Bool) : Option Bool :=
  if withdrawals && daysSinceProposal ≤ 20 then some juryCanReplace else none

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 12 (vigor 2015-10-01). The post is filled by despacho within 45 days of
receiving the proposal(s), by commission of 5 years, renewable once by an equal period without concurso. -/
def superiorDespachoInTime (daysSinceProposal : Nat) : Bool := daysSinceProposal ≤ 45

/-- Years of the commission for superior posts. -/
def superiorCommissionYears : Nat := 5

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 14 (vigor 2015-10-01). The commission with its renewals may not exceed 10
consecutive years in total; the same holder cannot be appointed to the same post of the service again before 5 years. -/
def commissionWithinCap (totalConsecutiveYears : Nat) : Bool := decide (totalConsecutiveYears ≤ 10)

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 14 (vigor 2015-10-01). Re-appointment to the same post of the same service
is allowed only after 5 years. -/
def mayReappoint (yearsSinceEnd : Nat) : Bool := decide (5 ≤ yearsSinceEnd)

/-- Five-year terms fit the ten-year cap exactly twice: the first appointment and one renewal. -/
theorem at_most_two_terms (n : Nat) : commissionWithinCap (n * superiorCommissionYears) = true ↔ n ≤ 2 := by
  simp [commissionWithinCap, superiorCommissionYears]; omega

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 13 (vigor 2015-10-01). No designation to a superior post between the
convocation of elections to the Assembleia da República (or the Government's demission) and the investiture of the new
Government. `investiture = none` means not yet invested. -/
def designationBarred (designation start : Date) (investiture : Option Date) : Bool :=
  decide (start.toDays ≤ designation.toDays) &&
    match investiture with
    | none => true
    | some i => decide (designation.toDays < i.toDays)

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 15 (vigor 2015-10-01). The appointment takes effect on the date of the
despacho unless another date is expressly fixed. -/
def effectiveDate (despacho : Date) (fixed : Option Date) : Date := fixed.getD despacho

/-! ## Art. 20 — intermediate posts: recruitment area -/

/-- Source: Lei 2/2004 [decreto] art. 20 n.º 1 (vigor 2011-12-23). Years of experience in functions needing a licenciatura:
6 for grau 1 and 4 for grau 2. -/
def intermediateExperienceYears (grau : Nat) : Nat := if grau == 1 then 6 else 4

/-- Source: Lei 2/2004 [decreto] art. 20 n.º 1 (vigor 2011-12-23). A candidate to an intermediate post of grau 1 or 2: a
public employee under a contract or designation of indefinite term, a licenciado, with the years of experience of the
grau, and (judgment input) technical competence and aptitude. -/
def eligibleIntermediate (grau : Nat) (publicEmployeeIndefinite licenciado : Bool) (experienceYears : Nat)
    (competent : Bool) : Bool :=
  publicEmployeeIndefinite && licenciado && decide (intermediateExperienceYears grau ≤ experienceYears) && competent

/-- Source: Lei 2/2004 [decreto] art. 20 n.º 5 (vigor 2011-12-23). A person without a public bond may be recruited, in a
subsequent concurso, only if the first was deserted or no candidate could be designated (art. 21 n.º 7), the candidate is a
licenciado meeting the n.º 1 requirements, and a) the service asked with reasons, b) the annual quota allows it, c) the
member of the Government responsible for public administration authorised. -/
def externalIntermediateRecruitment (firstDesertedOrNoneDesignable licenciadoMeetsN1 requestedWithReasons withinQuota
    authorised : Bool) : Bool :=
  firstDesertedOrNoneDesignable && licenciadoMeetsN1 && requestedWithReasons && withinQuota && authorised

/-! ## Art. 21 — intermediate posts: selection and appointment -/

/-- Days of publicity of a concurso for an intermediate post (art. 21 n.º 1). -/
def intermediatePublicityDays : Nat := 10

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 1 (vigor 2011-12-23). The concurso is published on the BEP for 10 days with
the requirements, the profile, the jury and the methods, which necessarily include a final phase of public interviews. -/
def intermediatePublicityValid (onBep : Bool) (days : Nat) (indications : Bool) (publicInterviews : Bool) : Bool :=
  onBep && decide (intermediatePublicityDays ≤ days) && indications && publicInterviews

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 3 and n.º 4 (vigor 2011-12-23). Composition of the jury. For grau 1 and 2
(n.º 3): the superior-1 holder (or designee) presiding, a dirigente of equal or higher level and grau from another
service, and an expert designated by a higher-education establishment or a public professional association. For grau 3
and below (n.º 4): the superior-1 holder (or designee) presiding and two dirigentes of equal or higher level and grau,
one from the service and one from another. The booleans say whether each member requirement is met. -/
def juryValid (grau : Nat) (presidedBySuperior1 externalDirigenteOk expertOk internalDirigenteOk : Bool) : Bool :=
  if grau ≤ 2 then presidedBySuperior1 && externalDirigenteOk && expertOk
  else presidedBySuperior1 && internalDirigenteOk && externalDirigenteOk

/-- Number of members of the jury (art. 21 n.º 3 and n.º 4): three in both cases. -/
def intermediateJurySize : Nat := 3

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 6 and n.º 7 (vigor 2011-12-23). The jury proposes one candidate, with reasons,
without ranking the others; it may also find that no candidate qualifies. -/
def juryProposalValid (proposed : Nat) (reasons : Bool) (ranksOthers : Bool) : Bool :=
  decide (proposed ≤ 1) && (decide (proposed = 0) || reasons) && !ranksOthers

/-- Years of the commission of an intermediate post (art. 21 n.º 9). -/
def intermediateCommissionYears : Nat := 3

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 9 and n.º 10 (vigor 2011-12-23). Intermediate posts are filled by despacho of
the head of the service, for three years, renewable for equal periods (no cap in this article); effect from the despacho
date unless another is fixed. -/
def intermediateEffectiveDate (despacho : Date) (fixed : Option Date) : Date := fixed.getD despacho

/-! ## Arts. 22, 23, 24 — renewal -/

/-- Source: Lei 2/2004 [decreto] art. 22 n.º 1 and art. 23 n.º 1 (vigor 2011-12-23 and 2009-01-01). The holder informs the
competent member of the Government (superior posts) or the head of service (intermediate posts) of the end of the
commission at least 90 days before it ends, `advance` days. -/
def renewalNoticeOk (advance : Nat) : Bool := decide (90 ≤ advance)

/-- Source: Lei 2/2004 [decreto] art. 22 n.º 3 (vigor 2011-12-23). Renewal of a superior commission depends on the results
shown; with the report required by n.º 2. -/
def superiorRenewalAllowed (resultsSatisfactory reportDelivered : Bool) : Bool := resultsSatisfactory && reportDelivered

/-- Source: Lei 2/2004 [decreto] art. 23 n.º 2 and n.º 3 (vigor 2009-01-01). Renewal of an intermediate commission depends
on analysis of performance and results, with an activity report; for grau 2 or below the information is confirmed by the
hierarchical superior. -/
def intermediateRenewalAllowed (grau : Nat) (analysisFavourable reportDelivered confirmedBySuperior : Bool) : Bool :=
  analysisFavourable && reportDelivered && (decide (grau < 2) || confirmedBySuperior)

/-- Source: Lei 2/2004 [decreto] art. 24 n.º 1 (vigor 2011-12-23). The decision on renewal is communicated in writing at
least 60 days before the end of the commission; when it is not renewed the communication comes with the order to open the
concurso. -/
def renewalDecisionOk (advance : Nat) (renewed orderToOpenConcurso : Bool) : Bool :=
  decide (60 ≤ advance) && (renewed || orderToOpenConcurso)

/-- Source: Lei 2/2004 [decreto] art. 24 n.º 4 (vigor 2011-12-23). Gestão corrente after a non-renewal lasts at most 90
days. -/
def gestaoCorrenteOk (days : Nat) : Bool := decide (days ≤ 90)

/-! ## Art. 25 — cessation -/

/-- Facts that may end a commission. -/
structure Cessation where
  /-- a) the commission has ended (decision of art. 24 n.º 1 taken) -/
  termReached : Bool
  /-- b) taking office and exercising another post, outside suspension or permitted accumulation -/
  otherPost : Bool
  suspensionOrAccumulation : Bool
  /-- c) extinction or reorganisation of the unit, unless the commission is expressly kept in the successor -/
  unitReorganised : Bool
  keptInSuccessor : Bool
  /-- d) cases of art. 16 n.º 7, art. 17 n.º 6 and art. 29 n.º 3 of Lei 12-A/2008 -/
  referredCases : Bool
  /-- e) despacho with reasons on one of the grounds i) to iv) -/
  despachoGround : Bool
  despachoFundamented : Bool
  /-- n.º 2: the dirigente was heard on the reasons -/
  heard : Bool
  /-- f) disciplinary sanction applied -/
  disciplinary : Bool
  /-- g) non-attendance for an imputable cause, or failure, in the course of art. 12 n.º 1 -/
  courseFailure : Bool
  /-- i) request filed at least 60 days ahead and not refused within 30 days of its entry -/
  requestAdvance : Option Nat
  refusalWithin30 : Bool

/-- Source: Lei 2/2004 [decreto] art. 25 n.º 1 and n.º 2 (vigor 2011-12-23). The commission ends on any of: a) its term; b)
taking office and exercising another post (unless suspension or permitted accumulation); c) extinction or reorganisation
of the unit unless the commission is kept in the successor; d) the cases cross-referred; e) a reasoned despacho on one of
four grounds, which requires the dirigente's prior hearing (n.º 2); f) a disciplinary sanction; g) failure in the course
of art. 12; i) a request filed 60 days ahead and not refused within 30 days of its entry. -/
def Cessation.ends (c : Cessation) : Bool :=
  c.termReached
  || (c.otherPost && !c.suspensionOrAccumulation)
  || (c.unitReorganised && !c.keptInSuccessor)
  || c.referredCases
  || (c.despachoGround && c.despachoFundamented && c.heard)
  || c.disciplinary
  || c.courseFailure
  || (match c.requestAdvance with
      | some n => decide (60 ≤ n) && !c.refusalWithin30
      | none => false)

/-- Source: Lei 2/2004 [decreto] art. 25 n.º 1 i) (vigor 2011-12-23). A request to end the commission, filed with at least
60 days of advance, is deemed granted if no refusal follows within 30 days of its entry. `refusalAfter` is the day on
which a refusal was issued, if any. -/
def requestDeemedGranted (advance : Nat) (refusalAfter : Option Nat) : Bool :=
  decide (60 ≤ advance) && (match refusalAfter with | some d => decide (30 < d) | none => true)

/-- A despacho without the prior hearing never ends the commission by itself. -/
theorem despacho_needs_hearing (c : Cessation) (h : c.heard = false) (a : c.termReached = false)
    (b : c.otherPost = false) (d : c.unitReorganised = false) (e : c.referredCases = false)
    (f : c.disciplinary = false) (g : c.courseFailure = false) (i : c.requestAdvance = none) :
    c.ends = false := by
  simp [Cessation.ends, h, a, b, d, e, f, g, i]

/-! ## Art. 26 — indemnity -/

/-- Why the commission ended. -/
inductive EndReason | reorganisation | newManagementOrientation | other
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 1 and n.º 4 (vigor 2011-12-23). The right to an indemnity exists when the
commission ended by extinction or reorganisation of the unit, or by the need for a new management orientation, the
dirigente has at least 12 consecutive months in office, and the end is not immediately followed by a new post of direction
of equal or higher level, or another public post of equal or higher remuneration level. -/
def indemnityRight (reason : EndReason) (monthsInOffice : Nat) (followedImmediatelyByEquivalent : Bool) : Bool :=
  (reason == .reorganisation || reason == .newManagementOrientation) && decide (12 ≤ monthsInOffice) &&
    !followedImmediatelyByEquivalent

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 2 and n.º 3 (vigor 2011-12-23). Indemnity in cents: the monthly difference
between the base remuneration of the post and that of the category of origin (never negative), times the months left to
the end of the commission, capped at the annual difference including the holiday and Christmas subsidies (14 payments). -/
def indemnity (basePost baseOrigin : Cents) (monthsLeft : Nat) : Cents :=
  let diff := max 0 (basePost - baseOrigin)
  min (diff * monthsLeft) (diff * 14)

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 1 to n.º 4 (vigor 2011-12-23). Amount owed: zero unless the right exists. -/
def indemnityDue (reason : EndReason) (monthsInOffice : Nat) (followedImmediatelyByEquivalent : Bool)
    (basePost baseOrigin : Cents) (monthsLeft : Nat) : Cents :=
  if indemnityRight reason monthsInOffice followedImmediatelyByEquivalent then indemnity basePost baseOrigin monthsLeft else 0

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 5 (vigor 2011-12-23). If, within the period the indemnity covers, a function of
n.º 4 is taken up, the dirigente repays the difference between the months compensated and the months up to the new
designation, at the monthly difference. -/
def repayment (basePost baseOrigin : Cents) (monthsCompensated monthsUntilNew : Nat) : Cents :=
  max 0 (basePost - baseOrigin) * ((monthsCompensated : Int) - monthsUntilNew |> max 0)

/-- The indemnity never exceeds the annual difference (14 monthly differences). -/
theorem indemnity_le_annual (a b : Cents) (m : Nat) : indemnity a b m ≤ max 0 (a - b) * 14 := by
  unfold indemnity; simp only; exact Int.min_le_right _ _

/-- The cap binds exactly when at least 14 months are left (with a positive difference). -/
theorem cap_binds_iff (a b : Int) (m : Nat) (h : 0 < a - b) :
    indemnity a b m = (a - b) * 14 ↔ 14 ≤ m := by
  have hm : max 0 (a - b) = a - b := Int.max_eq_right (by omega)
  have key : ∀ k : Int, 0 < k → (min (k * m) (k * 14) = k * 14 ↔ 14 ≤ m) := by
    intro k hk
    rw [Int.min_def]
    constructor
    · intro e
      refine Classical.byContradiction fun hc => ?_
      have h14 : (m : Int) < 14 := by omega
      have := Int.mul_lt_mul_of_pos_left h14 hk
      split at e <;> omega
    · intro hc
      have h14 : (14 : Int) ≤ m := by omega
      have := Int.mul_le_mul_of_nonneg_left h14 (Int.le_of_lt hk)
      split <;> omega
  unfold indemnity
  simp only [hm]
  exact key _ h

/-- Full repayment of the compensated months is due if the new function starts at once. -/
theorem repayment_full (a b : Cents) (m : Nat) : repayment a b m 0 = max 0 (a - b) * m := by
  simp [repayment]

/-! ## Art. 26-A — suspension -/

/-- Source: Lei 2/2004 [decreto] art. 26-A n.º 1 (vigor 2011-12-23). The commission of a grau-2 superior holder or of an
intermediate holder is suspended when designated for a cabinet of a member of the Government (or equivalent) or in
substitution. -/
def suspends (level : Level) (grau : Nat) (cabinetOrEquivalent inSubstitution : Bool) : Bool :=
  ((level == .superior && grau == 2) || level == .intermedia) && (cabinetOrEquivalent || inSubstitution)

/-- Source: Lei 2/2004 [decreto] art. 26-A n.º 2 (vigor 2011-12-23). The suspension lasts four years (48 months) or as
long as the other post or function lasts, if shorter. -/
def suspensionMonths (otherFunctionMonths : Nat) : Nat := min 48 otherFunctionMonths

/-- The suspension never exceeds four years. -/
theorem suspension_le_four_years (n : Nat) : suspensionMonths n ≤ 48 := Nat.min_le_left _ _

/-- A grau-1 superior holder is never suspended by this article. -/
theorem grau1_superior_not_suspended (a b : Bool) : suspends .superior 1 a b = false := by simp [suspends]

/-! ## Art. 27 — designation in substitution -/

/-- Source: Lei 2/2004 [decreto] art. 27 n.º 1 and n.º 2 (vigor 2015-10-01). A post may be held in substitution when the
holder's absence or impediment is expected to last more than 60 days, or when the post is vacant; the substitute must meet
all the legal requirements of the post except the concurso. -/
def mayDesignateSubstitute (vacant : Bool) (absentOrImpeded : Bool) (expectedDays : Nat) (meetsRequirementsExceptConcurso : Bool) :
    Bool :=
  (vacant || (absentOrImpeded && decide (60 < expectedDays))) && meetsRequirementsExceptConcurso

/-- Source: Lei 2/2004 [decreto] art. 27 n.º 5 (vigor 2015-10-01). The 45-day period of n.º 4 is interrupted from the
convocation of elections or the Government's demission and resumes at the investiture, so only the days outside that
interval count. -/
def effectiveDays (elapsed pausedDays : Nat) : Nat := elapsed - pausedDays

/-- Source: Lei 2/2004 [decreto] art. 27 n.º 3, n.º 4 and n.º 6 (vigor 2015-10-01). The substitution ends when the holder
resumes; or 90 days after the vacancy, unless a procedure to name a new holder is under way; in that case it ends
imperatively if the competent member of the Government has not designated within 45 days (counted without the pause of n.º 5)
after the jury's proposal of art. 19 n.º 8; or at any time by decision of the competent entity or at the substitute's
request once granted. `daysSinceProposal = none` if the jury has not yet delivered its proposal. -/
def substitutionEnds (holderResumed : Bool) (vacancy : Bool) (daysSinceVacancy : Nat) (procedureUnderway : Bool)
    (daysSinceProposal : Option Nat) (designated : Bool) (endedByEntityOrGrantedRequest : Bool) : Bool :=
  holderResumed
  || (vacancy && decide (90 ≤ daysSinceVacancy) && !procedureUnderway)
  || (vacancy && decide (90 ≤ daysSinceVacancy) && procedureUnderway && !designated &&
        (match daysSinceProposal with | some d => decide (45 < d) | none => false))
  || endedByEntityOrGrantedRequest

/-- While a procedure is under way and the jury has not yet proposed, a substitution in a vacancy does not end merely by
passing 90 days. -/
theorem substitution_vs_gestao_corrente (d : Nat) :
    substitutionEnds false true d true none false false = false := by
  simp [substitutionEnds]

/-- Once the 45 days have run (without pause) after the proposal and no designation was made, the substitution in a vacancy
ends, whatever its age past the 90 days. -/
theorem substitution_ends_after_45 (d dd : Nat) (h : 90 ≤ d) (h2 : 45 < dd) :
    substitutionEnds false true d true (some dd) false false = true := by
  simp [substitutionEnds, h, h2]

end Law.Acts.Lei_2_2004.P001
