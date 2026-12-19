import Law.Common

/-!
# DL 289/1991: recognition of higher-education diplomas of European citizens (regulated professions)

## Articles formalized
* 1 (âmbito): EU/EEA nationals holding an art. 3 diploma who want to exercise a regulated profession in Portugal,
  as self-employed or employed.
* 3 (diploma): the three cumulative requirements of n.º 1 (3-year post-secondary cycle, professional qualification,
  training preponderantly in the Community or 3 years of certified experience for third-country diplomas) and the
  equivalent documents of n.º 2.
* 4 (requerentes): the two alternative routes (diploma required by a member state; two years of full-time
  practice within the 10 preceding years in a non-regulating state plus art. 3 titles) and the n.º 2 equivalent.
* 6 (idoneidade): when proof is due, which documents suffice, the 90-day freshness limit, and the sworn declaration
  that may replace the criminal record.
* 7 (decisão): the three outcomes, the obligations of a conditional grant (stage/test capped at three years), the
  closed list of refusal grounds, the four-month deadline from the end of the instruction, and appeal.
* 8 (experiência profissional): when experience must be proved (shortfall of at least one year) and its cap
  (twice the missing study/supervised-training period, the missing assisted-practice period, never four years).
* 9 (estágio de adaptação / prova de aptidão): when either may be imposed, the three-year cap, the applicant's right
  to choose and when it ceases.
* 11 (prestação de serviços): the prior declaration, the 12-month freshness of its attestations, automatic
  registration with the professional association from acceptance, at no extra cost and without delay.
* 14 n.º 2 a) (autoridades competentes): the authority's duty to require idoneity certificates issued no more than
  three months before. The rest of art. 14 (who decides; translations; stage rules; aptitude tests; recognition;
  information; authenticity checks) is competence with no decidable condition and is cited only through n.º 2 a).

## Modelling choices and readings
* Durations of training and practice are in whole months; "três anos" = 36 months, "dois anos" = 24, "um ano" = 12,
  "quatro anos" = 48. Calendar months for deadlines use `addMonths` with end-of-month clamping.
* Facts left to judgment or to other acts ("substancialmente diferentes", "conhecimento preciso do direito positivo
  português", "manifesta inviabilidade" grounds, whether the profession requires idoneity) are `Bool` inputs.
* 6 n.º 3: "não poderão ter sido emitidos há mais de 90 dias" is measured at the date the documents are joined to the
  request (n.º 2 "junção ao pedido"); a document issued exactly 90 days before still counts.
* 7 n.º 6 speaks of a "tácito" refusal without saying here when it arises; it is read as the four-month deadline
  of n.º 5 passing without decision (flag-free, but stated as a reading).
* 8 n.º 2: when the missing period mixes study/supervised training (a)) and assisted practice (b)), the cap is read
  as the sum of the per-kind caps, then limited by c) (48 months).
* 8 n.º 1 and 9 n.º 1 refer to the training "atestada nos termos das alíneas a) e b) do n.º 1 do artigo 4.º"; those
  alíneas are alternative routes, not durations; read as the training of whichever route the applicant uses.
* 7 n.º 3 allows only "uma das obrigações": `conditionalObligation` returns one, so experience and stage/test are
  never imposed together even when arts. 8 and 9 are both triggered (the text does not say which wins: a `Bool`).

## Findings
* `freshness_rules_conflict`: art. 6 n.º 3 (documents not older than 90 days are "prova bastante") and art. 14 n.º 2
  a) (the authority must require certificates "passados há não mais de três meses") give different answers on
  concrete dates in both directions: a certificate issued on 2025-02-01 and joined on 2025-05-02 is within 90 days
  but older than three months; one issued on 2025-05-31 and joined on 2025-08-31 (92 days) is within three months
  but older than 90 days. Reading: both freshness rules apply to the same certificates of art. 6 n.os 1-2.

## Notes (not findings)
* Art. 3 n.º 1 (vigor 1900-01-01, original text) speaks of "Estado membro das Comunidades Europeias" while arts. 1
  and 4 (1999 wording) cover EEA citizens; the diploma test is encoded with a generic "issuing state is a covered
  state" input.
* Art. 3 n.º 1 a) "daqule ciclo" is a typo in the DB text.
* Art. 7 n.º 3 b) and art. 9 n.º 1 repeat the same three-year cap on the adaptation stage (`stage_caps_agree`).
* Arts. 2, 5, 13 and 16, cited by the batch, are not read here; their content is not used.
-/

namespace Law.Acts.DL_289_1991.P007

open Law

/-! ### Calendar helpers -/

/-- Calendar-month addition with end-of-month clamping. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let s := (t.m - 1) + k
  let y := t.y + s / 12
  let m := s % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ### Art. 1: scope -/

/-- Employment form of the activity; both are covered. -/
inductive WorkForm | independent | employee
  deriving DecidableEq, Repr

/-- Source: DL 289/1991 [corpo] art. 1 (vigor 1999-10-18). The act applies to EU/EEA nationals ("cidadãos europeus")
holding an art. 3 diploma who want to exercise in Portugal, self-employed or employed, a regulated-profession activity. -/
def inScope (euOrEeaNational holdsArt3Diploma inPortugal regulatedProfession : Bool) (_form : WorkForm) : Bool :=
  euOrEeaNational && holdsArt3Diploma && inPortugal && regulatedProfession

/-! ### Art. 3: diploma -/

structure DiplomaFacts where
  /-- issued by a competent entity of a member state -/
  issuedByCompetentMemberState : Bool
  /-- completed with success a post-secondary cycle at a higher-education establishment -/
  higherEducationCycle : Bool
  cycleMonths : Nat
  /-- complementary professional training required in addition to the cycle -/
  complementRequired : Bool
  complementDone : Bool
  /-- has the professional qualification required in that member state -/
  qualifiedInIssuingState : Bool
  /-- training acquired preponderantly in the Community -/
  trainedInCommunity : Bool
  /-- the diploma was obtained in a third country -/
  obtainedInThirdCountry : Bool
  /-- months of professional experience certified by the recognising member state -/
  certifiedExperienceMonths : Nat
  deriving Repr

/-- Source: DL 289/1991 [corpo] art. 3 n.º 1 (vigor 1900-01-01). A diploma: issued by a competent member-state entity
and, cumulatively, a) a post-secondary higher-education cycle of at least three years plus any required complement,
b) the professional qualification of that state, c) training preponderantly in the Community or, for a third-country
diploma, three years of experience certified by the recognising state. -/
def isDiploma (f : DiplomaFacts) : Bool :=
  f.issuedByCompetentMemberState
  && (f.higherEducationCycle && decide (36 ≤ f.cycleMonths) && (!f.complementRequired || f.complementDone))
  && f.qualifiedInIssuingState
  && (f.trainedInCommunity || (f.obtainedInThirdCountry && decide (36 ≤ f.certifiedExperienceMonths)))

/-- Source: DL 289/1991 [corpo] art. 3 n.º 2 (vigor 1900-01-01). A document is equivalent to a diploma when, issued as
in the body of n.º 1, it a) sanctions Community training recognised as of equivalent level by the issuing state and
b) confers there the same rights of access to or exercise of a regulated profession. -/
def isEquivalentDiploma (issuedByCompetentMemberState communityTrainingRecognisedEquivalent sameRights : Bool) :
    Bool :=
  issuedByCompetentMemberState && communityTrainingRecognisedEquivalent && sameRights

/-- Source: DL 289/1991 [corpo] art. 3 n.º 1 (vigor 1900-01-01). A third-country diploma without Community training
needs the full three years of certified experience: 35 months never suffice. -/
theorem thirdCountry_needs_36 (f : DiplomaFacts) (h : f.trainedInCommunity = false)
    (hm : f.certifiedExperienceMonths < 36) : isDiploma f = false := by
  unfold isDiploma
  simp [h, Nat.not_le.mpr hm]

/-! ### Art. 4: applicants -/

structure Applicant where
  europeanCitizen : Bool
  /-- route a): holds the diploma a member state requires for the profession, or exercised there with a diploma
  obtained in another member state -/
  holdsRequiredDiploma : Bool
  /-- route b): months of full-time exercise within the 10 preceding years in a state not regulating it -/
  fullTimeMonthsInLast10Years : Nat
  practiceStateRegulates : Bool
  /-- one or several training titles satisfying art. 3 -/
  titlesSatisfyArt3 : Bool
  /-- n.º 2: other title(s) sanctioning Community training, recognised as equivalent, with notification made to
  the other member states and the Commission -/
  equivalentTitleNotified : Bool
  deriving Repr

/-- Source: DL 289/1991 [corpo] art. 4 n.º 1 a) (vigor 1999-10-18). Route a): the member-state diploma. -/
def routeA (a : Applicant) : Bool := a.holdsRequiredDiploma

/-- Source: DL 289/1991 [corpo] art. 4 n.º 1 b) e n.º 2 (vigor 1999-10-18). Route b): two years of full-time exercise
within the 10 preceding years in a non-regulating member state plus art. 3 titles (or the n.º 2 equivalent). -/
def routeB (a : Applicant) : Bool :=
  decide (24 ≤ a.fullTimeMonthsInLast10Years) && !a.practiceStateRegulates
  && (a.titlesSatisfyArt3 || a.equivalentTitleNotified)

/-- Source: DL 289/1991 [corpo] art. 4 n.º 1 (vigor 1999-10-18). A European citizen may apply on either route. -/
def mayApply (a : Applicant) : Bool := a.europeanCitizen && (routeA a || routeB a)

/-- Practice in a state that regulates the profession never opens route b), however long. -/
theorem regulated_state_closes_routeB (a : Applicant) (h : a.practiceStateRegulates = true) : routeB a = false := by
  simp [routeB, h]

/-! ### Art. 6: idoneity -/

structure IdoneityFile where
  /-- Portuguese rules on access/exercise require proof of idoneity (n.º 1) -/
  required : Bool
  /-- the requirement covers physical/mental health -/
  healthRequired : Bool
  /-- the requirement covers honorability / good conduct -/
  conductRequired : Bool
  /-- health document (or certificate) issue date, if any -/
  healthDoc : Option Date
  /-- criminal record or equivalent issue date, if any -/
  criminalRecord : Option Date
  /-- the state of provenance neither requires nor issues a document of the n.º 2 b) kind -/
  provenanceIssuesNoRecord : Bool
  /-- attestation of a sworn declaration before a qualified authority of that state, issue date, if any -/
  swornAttestation : Option Date
  deriving Repr

/-- Source: DL 289/1991 [corpo] art. 6 n.º 3 (vigor 1999-10-18). The documents of n.º 2 may not have been issued more
than 90 days before they are joined to the request. -/
def fresh90 (issued joined : Date) : Bool :=
  decide (issued.toDays ≤ joined.toDays) && decide (joined.toDays ≤ issued.toDays + 90)

/-- Source: DL 289/1991 [corpo] art. 6 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 1999-10-18). Idoneity is proved when not
required, or when every required item has a fresh document: health document for health; criminal record for
conduct, or, if the state of provenance issues no such document, the attestation of a sworn declaration. -/
def idoneityProved (f : IdoneityFile) (joined : Date) : Bool :=
  let ok : Option Date → Bool := fun o => match o with
    | some d => fresh90 d joined
    | none => false
  !f.required ||
    ((!f.healthRequired || ok f.healthDoc)
     && (!f.conductRequired || ok f.criminalRecord || (f.provenanceIssuesNoRecord && ok f.swornAttestation)))

/-- The sworn declaration is a substitute only when the state of provenance issues no record. -/
theorem sworn_only_as_substitute (f : IdoneityFile) (j : Date) (hr : f.required = true)
    (hc : f.conductRequired = true) (hn : f.criminalRecord = none) (hp : f.provenanceIssuesNoRecord = false) :
    idoneityProved f j = false := by
  simp [idoneityProved, hr, hc, hn, hp]

/-! ### Art. 14 n.º 2 a): the authority's three-month freshness rule -/

/-- Source: DL 289/1991 [corpo] art. 14 n.º 2 a) (vigor 1999-10-18). Where idoneity proof is due, the authority must
require that the certificates of art. 6 n.os 1 and 2 were issued no more than three months before. -/
def fresh3Months (issued joined : Date) : Bool :=
  decide (issued ≤ joined) && decide (joined ≤ addMonths issued 3)

/-- Finding: the 90-day rule of art. 6 n.º 3 and the three-month rule of art. 14 n.º 2 a) disagree in both
directions. -/
theorem freshness_rules_conflict :
    (fresh90 ⟨2025, 2, 1⟩ ⟨2025, 5, 2⟩ = true ∧ fresh3Months ⟨2025, 2, 1⟩ ⟨2025, 5, 2⟩ = false) ∧
    (fresh90 ⟨2025, 5, 31⟩ ⟨2025, 8, 31⟩ = false ∧ fresh3Months ⟨2025, 5, 31⟩ ⟨2025, 8, 31⟩ = true) := by
  decide

/-! ### Art. 7: decision -/

inductive Decision | grant | conditionalGrant | refusal
  deriving DecidableEq, Repr

inductive Obligation | proveExperience | adaptationStage (months : Nat) | aptitudeTest
  deriving DecidableEq, Repr

/-- Source: DL 289/1991 [corpo] art. 7 n.º 3 (vigor 1999-10-18). A conditional grant imposes one obligation:
proof of experience, or an adaptation stage of at most three years, or an aptitude test. -/
def obligationValid : Obligation → Bool
  | .proveExperience => true
  | .adaptationStage m => decide (m ≤ 36)
  | .aptitudeTest => true

/-- Manifest-inviability grounds of art. 7 n.º 4. -/
structure RefusalGrounds where
  /-- a) profession not among those regulated under art. 2 -/
  professionNotListed : Bool
  /-- b) qualification and training do not meet art. 3 -/
  failsArt3 : Bool
  /-- c) not within art. 4 -/
  failsArt4 : Bool
  /-- d) not within the art. 1 scope -/
  outsideArt1 : Bool
  deriving Repr

/-- Source: DL 289/1991 [corpo] art. 7 n.º 4 (vigor 1999-10-18). Refusal is admissible only on manifest
inviability, i.e. one of the four listed grounds. -/
def refusalAdmissible (g : RefusalGrounds) : Bool :=
  g.professionNotListed || g.failsArt3 || g.failsArt4 || g.outsideArt1

/-- Source: DL 289/1991 [corpo] art. 7 n.º 1 e n.º 4 (vigor 1999-10-18). A decision is lawful in form when it is a
grant, a conditional grant with one valid obligation, or a refusal on a listed ground. -/
def decisionLawful (d : Decision) (obl : Option Obligation) (g : RefusalGrounds) : Bool :=
  match d, obl with
  | .grant, none => true
  | .conditionalGrant, some o => obligationValid o
  | .refusal, none => refusalAdmissible g
  | _, _ => false

/-- Source: DL 289/1991 [corpo] art. 7 n.º 5 (vigor 1999-10-18). The decision is due within four months of the
date the instruction of the request is concluded. -/
def decisionDeadline (instructionEnd : Date) : Date := addMonths instructionEnd 4

/-- Source: DL 289/1991 [corpo] art. 7 n.º 2, n.º 5 e n.º 6 (vigor 1999-10-18). Court appeal lies against an
express refusal or a tacit one (read: no decision by the n.º 5 deadline); a grant gives immediate access. -/
def appealable (decided : Option Decision) (instructionEnd today : Date) : Bool :=
  match decided with
  | some .refusal => true
  | some _ => false
  | none => decide (decisionDeadline instructionEnd < today)

/-- Refusal of an applicant who meets arts. 1, 3 and 4 and seeks a listed profession is never lawful. -/
theorem refusal_unlawful_when_eligible (g : RefusalGrounds) (h1 : g.professionNotListed = false)
    (h2 : g.failsArt3 = false) (h3 : g.failsArt4 = false) (h4 : g.outsideArt1 = false) :
    decisionLawful .refusal none g = false := by
  simp [decisionLawful, refusalAdmissible, h1, h2, h3, h4]

example : decisionDeadline ⟨2025, 10, 31⟩ = ⟨2026, 2, 28⟩ := by decide

/-! ### Art. 8: professional experience -/

/-- Source: DL 289/1991 [corpo] art. 8 n.º 1 (vigor 1999-10-18). Experience must be proved when the applicant's
training is at least one year shorter than the Portuguese requirement. -/
def experienceRequired (trainingMonths requiredMonthsPT : Nat) : Bool :=
  decide (trainingMonths + 12 ≤ requiredMonthsPT)

/-- Source: DL 289/1991 [corpo] art. 8 n.º 2 (vigor 1999-10-18). Maximum experience that may be demanded: twice the
missing study / supervised-training period (a)), plus the missing assisted-practice period (b)), never over four
years (c)). -/
def maxExperienceMonths (missingStudyOrSupervised missingAssistedPractice : Nat) : Nat :=
  min 48 (2 * missingStudyOrSupervised + missingAssistedPractice)

/-- Source: DL 289/1991 [corpo] art. 8 n.º 3 (vigor 1999-10-18). For holders of an art. 3 n.º 2 equivalent document,
the training duration counted is that of the post-secondary cycle of art. 3 n.º 1 a) recognised as equivalent. -/
def countedTrainingMonths (equivalentDocument : Bool) (declaredMonths recognisedCycleMonths : Nat) : Nat :=
  if equivalentDocument then recognisedCycleMonths else declaredMonths

/-- Cliff: an 11-month shortfall allows no experience demand at all; a 12-month one in studies allows up to 24. -/
theorem experience_cliff :
    experienceRequired 25 36 = false ∧ experienceRequired 24 36 = true ∧ maxExperienceMonths 12 0 = 24 := by
  decide

/-- The four-year ceiling binds whatever is missing. -/
theorem experience_cap (a b : Nat) : maxExperienceMonths a b ≤ 48 := Nat.min_le_left _ _

/-! ### Art. 9: adaptation stage and aptitude test -/

/-- Source: DL 289/1991 [corpo] art. 9 n.º 1 (vigor 1999-10-18). A stage or test may be imposed when a) the training
covers substantially different matters, or (b) on route a), c) on route b)) the Portuguese profession includes
regulated activities absent in the origin state, marked by specific training on matters substantially different from
those of the diploma or titles presented. The two alíneas differ only in which document is compared, so one input
covers both routes. -/
def stageOrTestAdmissible (subjectsSubstantiallyDifferent extraActivitiesWithSpecificTraining : Bool) : Bool :=
  subjectsSubstantiallyDifferent || extraActivitiesWithSpecificTraining

/-- Source: DL 289/1991 [corpo] art. 9 n.º 1 (vigor 1999-10-18). The adaptation stage lasts at most three years. -/
def stageDurationOk (months : Nat) : Bool := decide (months ≤ 36)

inductive Chooser | applicant | authority
  deriving DecidableEq, Repr

/-- Source: DL 289/1991 [corpo] art. 9 n.º 2 e n.º 3 (vigor 1999-10-18). The applicant chooses between stage and test,
unless the profession requires precise knowledge of Portuguese positive law or the art. 16 regulation exceptionally
says so; then one of them is imposed. -/
def whoChooses (needsPreciseKnowledgePTLaw regulationExcepts : Bool) : Chooser :=
  if needsPreciseKnowledgePTLaw || regulationExcepts then .authority else .applicant

/-- Source: DL 289/1991 [corpo] art. 7 n.º 3 (vigor 1999-10-18). The single obligation of a conditional grant when
art. 8 and/or art. 9 apply; when both apply the text does not say which wins (`preferExperience`). -/
def conditionalObligation (art8 art9 preferExperience : Bool) (stageOrTest : Obligation) : Option Obligation :=
  if art8 && (!art9 || preferExperience) then some .proveExperience
  else if art9 then some stageOrTest
  else none

/-- The stage caps of art. 7 n.º 3 b) and art. 9 n.º 1 agree. -/
theorem stage_caps_agree (m : Nat) : obligationValid (.adaptationStage m) = stageDurationOk m := rfl

/-! ### Art. 11: provision of services -/

/-- Source: DL 289/1991 [corpo] art. 11 n.º 1 e n.º 2 (vigor 1900-01-01). Services may start only after a declaration
with attestations that the person a) lawfully exercises in the member state of establishment and b) holds the
required diploma(s), each issued no more than 12 months before. -/
def declarationValid (lawfulInHomeState holdsDiplomas : Bool) (attestationsIssued : List Date) (filed : Date) : Bool :=
  lawfulInHomeState && holdsDiplomas && !attestationsIssued.isEmpty
  && attestationsIssued.all (fun d => decide (d ≤ filed) && decide (filed ≤ addMonths d 12))

/-- Source: DL 289/1991 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Where domestic law so requires, the provider is
automatically registered with the professional association from the date the declaration is accepted, while active
in Portugal. -/
def autoRegisteredOn (domesticLawRequires : Bool) (accepted : Option Date) (stillActive : Bool) (day : Date) : Bool :=
  match accepted with
  | some a => domesticLawRequires && stillActive && decide (a ≤ day)
  | none => false

/-- Source: DL 289/1991 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The registration may not delay the services nor add
costs: the lawful extra fee and delay are zero. -/
def registrationBurdenLawful (extraFeeCents : Cents) (delayDays : Nat) : Bool :=
  extraFeeCents == 0 && delayDays == 0

/-- No registration before the declaration has been accepted. -/
theorem no_registration_without_acceptance (r s : Bool) (d : Date) : autoRegisteredOn r none s d = false := rfl

end Law.Acts.DL_289_1991.P007
