import Law.Common

/-!
# DLR 26/2005/A (Azores): private education statute, articles 3 to 91 (batch 013)

## Articles formalized
* 3: the age bands of creche and jardim-de-infância, infantário as both valências, and the "ensino particular"
  test (private owner, collective teaching to more than five pupils or regular educational activities).
* 10: competent director by valência (CATL/creche → social security; the rest → education), the 90-day advance
  request, the 60-day decision deadline and the closed list of refusal grounds (n.º 4).
* 11: provisional vs definitive authorisation, one year renewable three times, closure afterwards.
* 14: transmission inter vivos / mortis causa, the 90-day deadline for heirs or legatees.
* 16: closure / substitution requests by 15 February for the following school year.
* 21: requirements of the technical-pedagogical director (qualification, two years' experience, professional
  education, pre-school educator) and the ban on accumulating directions.
* 24: minimum composition of the conselho pedagógico and the 30-day election window.
* 26: ordinary quarterly meetings, extraordinary convocation, majority with the president's casting vote.
* 32: five-school-year periods of paralelismo pedagógico, automatic extension unless notified 180 days before the
  term, the 15 April request date.
* 51: school social action only with contrato de associação, minus transport and fee exemption; 30-day form.
* 54: teacher eligibility (age 18, health, suitability, qualification, no inhibition).
* 58: 30 September annual list, 15 days after an in-year contract.
* 60: the 30-hour weekly cap on accumulation (reductions included), prior authorisation requested 15 days ahead.
* 63: conditions for counting private service in the public career (≥ 11 weekly hours across schools) and the
  15 September annual map.
* 64: disciplinary sanctions: warning, coima of 1 to 3 regional minimum wages, prohibition of 3 months to 3 years.
* 68: automatic renewal (except patrocínio and comparticipação especial) and the 30 November proposal date.
* 71: quarterly payments, the 31 March documents and withholding of payments.
* 72: obligations of contrato de associação, the order of enrolment preference and cessation three years after a
  public school becomes available (< 4 km for pre-school / 1st cycle; same concelho otherwise).
* 75: 30-day pupil list and its 30-day update, quarterly payments.
* 78: the State share of at least 50 % in patrocínio contracts.
* 80: special contributions: objectives and the 30 November request date.
* 82: 30-year assignment of publicly funded goods, authorisation for alienation and reversion of the public share.
* 83: eligibility of trainers in public professional schools (valid certificate, ≥ 22 weekly hours).
* 91: public procurement for recruitment when public funding exceeds 50 % of the budget.

## Modelling choices and readings
* Day-count deadlines are on day numbers (`Nat`, e.g. `Date.toDays`); fixed calendar dates use `Law.Date`.
* Judgments ("adequado", "idoneidade", "devidamente justificada") are `Bool` inputs.
* 3: ages in months. Age 36 months exactly is put in the jardim-de-infância band ("entre ... e os 3 anos" read as
  ending before the third birthday); the end of parental leave and the basic-education entry age are parameters.
* 16, 32 n.º 2, 68 n.º 4, 80 n.º 2: "até <dia> de cada ano" read inclusively. 16: the "ano escolar seguinte" is
  the school year that starts in the calendar year of the request.
* 26 n.º 2: "maioria" read as simple majority of votes cast; on a tie the president's vote decides.
* 32 n.º 1: school years are identified by their starting calendar year; the term date of each period is an input.
* 63 n.º 1 d): the 11 hours are summed over all private schools.
* 72 n.º 1 c): the preference criteria are applied lexicographically ("por esta ordem de preferência"), younger
  age last.
* 82 n.º 3: reversion = goods value × public share, exact in 10⁻⁵ cent (no rounding stated).
* Regional minimum wage (art. 64) is a parameter.

## Findings
* Art. 10 n.º 4 (depends on the reading) says the operating authorisation «só pode ser recusada com
  fundamento na inadequação das condições materiais ou pedagógicas», but art. 9 n.º 3 lists as
  «requisitos cumulativos para a concessão» also grounds that are neither material nor pedagogical,
  e.g. a) the judicial deprivation of the right to run a school and b) the adequacy of the offer to
  the needs of the social fabric. If n.º 4 is an exhaustive list of grounds, an applicant deprived
  of the right by a final court decision but with adequate premises and pedagogy cannot be refused
  (`art10_cannot_refuse_judicially_barred_applicant`). If n.º 4 only governs requests that already
  prove the requirements of art. 9, as art. 10 n.º 3 demands, a request without that proof is not
  granted and the defect disappears. `refusalLawful` encodes the first reading; no definition
  encodes the second.

## Notes (not findings)
* 64 n.º 4 orders a "processo disciplinar ... nos termos do artigo 116.º", while art. 116 prescribes a
  contra-ordenação procedure; "com as necessárias adaptações" absorbs this, so no rule changes.
* 10: if both deadlines are met the decision arrives at least 30 days before the intended start
  (`art10_decision_before_start`).
* 11: provisional authorisation lasts at most 4 years in total (`art11_provisional_max_four_years`).
* 24 n.º 2: elected members may be chosen up to 30 days after the start of activities, so the council can lawfully
  lack them in the first month.
* 51 n.º 1 excludes fee exemption, but association contracts already guarantee free teaching (art. 72 n.º 1 a));
  harmless.
* 63 n.º 1 c) excludes private service in accumulation with public service, which art. 60 permits: such service is
  never counted (`art63_accumulated_service_not_counted`).
* 72 n.º 2 a) has a cliff at exactly 4 km (`art72_four_km_cliff`); 91 n.º 3 at exactly 50 % (`art91_fifty_cliff`).

## Left out
3 a), c)-f), i)-l), o), p) beyond what the classification uses (pure definitions); 10 n.º 3 (documents); 21 n.º 1, 3,
6; 24 n.º 1 g); 26 n.º 3; 32 n.º 3-4; 51 n.º 2, 4; 54 n.º 5; 58 n.º 3; 60 n.º 1; 63 n.º 2 a), b), d), n.º 3-4;
64 n.º 1-2; 68 n.º 1, 3; 71 n.º 1 (amount by portaria under art. 67); 72 n.º 1 a), b), d), f), g) (Bool duties);
78 n.º 1 b)-e), n.º 2; 80 n.º 3-4; 83 n.º 1-4; 91 n.º 1-2 (selection criteria are judgment).
-/

namespace Law.Acts.DLR_26_2005_A.P013

open Law

/-- Inclusive "até <date>" test on calendar dates. -/
def onOrBefore (d limit : Date) : Bool := decide (d ≤ limit)

/-! ## Art. 3 — definitions -/

/-- Source: DLR 26/2005/A [corpo] art. 3 b) (vigor 2018-01-08). Creche age band: from the end of parental leave
to (before) 3 years, ages in months. -/
def crecheAge (leaveEndMonths ageMonths : Nat) : Bool :=
  leaveEndMonths ≤ ageMonths && ageMonths < 36

/-- Source: DLR 26/2005/A [corpo] art. 3 n) (vigor 2018-01-08). Jardim-de-infância age band: from 3 years to the
basic-education entry age. -/
def jardimAge (basicEntryMonths ageMonths : Nat) : Bool :=
  36 ≤ ageMonths && ageMonths < basicEntryMonths

/-- Source: DLR 26/2005/A [corpo] art. 3 g), m) (vigor 2018-01-08). An infantário runs creche and jardim at the
same time; a pre-school establishment is a jardim or an infantário. -/
structure Valencias where
  creche : Bool
  jardim : Bool

def Valencias.isInfantario (v : Valencias) : Bool := v.creche && v.jardim
def Valencias.isPreEscolar (v : Valencias) : Bool := v.jardim

/-- Source: DLR 26/2005/A [corpo] art. 3 h) (vigor 2018-01-08). "Estabelecimento de ensino particular": private
owner, collective teaching to more than five pupils or regular educational activities. -/
def ensinoParticular (privateOwner : Bool) (pupils : Nat) (regularEducationalActivities : Bool) : Bool :=
  privateOwner && (pupils > 5 || regularEducationalActivities)

/-- The creche and jardim bands never overlap, and with leave ending before 36 months and entry after, every age
in the interval falls in exactly one of them. -/
theorem art3_bands_partition (l e a : Nat) (hl : l ≤ a) (he : a < e) :
    (crecheAge l a || jardimAge e a) = true ∧ ¬ (crecheAge l a = true ∧ jardimAge e a = true) := by
  unfold crecheAge jardimAge
  by_cases h : a < 36 <;> simp_all <;> omega

/-- Five pupils taught collectively, without other regular activities, is not "ensino particular". -/
theorem art3_five_pupils_not_particular : ensinoParticular true 5 false = false := by decide

/-! ## Art. 10 — operating authorisation request -/

/-- Source: DLR 26/2005/A [corpo] art. 3 a), b), art. 10 n.º 1, n.º 2 (vigor 2013-08-23). The valências. -/
inductive Valencia | catl | creche | other
  deriving DecidableEq, Repr

inductive Director | solidarity | education
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 10 n.º 1, n.º 2 (vigor 2013-08-23). Competent regional director: social
security for art. 3 a) (CATL) and b) (creche), education for the rest. -/
def competentDirector : Valencia → Director
  | .catl | .creche => .solidarity
  | .other => .education

/-- Source: DLR 26/2005/A [corpo] art. 10 n.º 1, n.º 2 (vigor 2013-08-23). Request at least 90 days before the
intended start (day numbers). -/
def requestOnTime (requestDay startDay : Nat) : Bool := requestDay + 90 ≤ startDay

/-- Source: DLR 26/2005/A [corpo] art. 10 n.º 1, n.º 2 (vigor 2013-08-23). Decided and communicated within 60 days
of the request. -/
def decisionOnTime (requestDay decisionDay : Nat) : Bool := decisionDay ≤ requestDay + 60

/-- Source: DLR 26/2005/A [corpo] art. 10 n.º 4 (vigor 2013-08-23). Lawful refusal: only on inadequate material or
pedagogical conditions. Reads n.º 4 as exhaustive: other facts (e.g. art. 9 n.º 3 a)) are no
ground. -/
structure Application where
  materialAdequate : Bool
  pedagogicalAdequate : Bool
  judiciallyBarred : Bool

def refusalLawful (a : Application) : Bool := !a.materialAdequate || !a.pedagogicalAdequate

/-- Source: DLR 26/2005/A [corpo] art. 9 n.º 3 a) (vigor 1900-01-01). Cumulative requirement: the applicant is
not deprived of the right by a final judicial decision (only the part used for the finding). -/
def art9Requirement_a (a : Application) : Bool := !a.judiciallyBarred

theorem art10_decision_before_start (r d s : Nat)
    (h1 : requestOnTime r s = true) (h2 : decisionOnTime r d = true) : d + 30 ≤ s := by
  simp [requestOnTime, decisionOnTime] at *; omega

/-- Finding (depends on the reading): if art. 10 n.º 4 lists every ground of refusal, an applicant
failing art. 9 n.º 3 a) but with adequate conditions cannot be lawfully refused. If it only governs
requests that prove the requirements of art. 9, there is no such defect. -/
theorem art10_cannot_refuse_judicially_barred_applicant :
    let a : Application := ⟨true, true, true⟩
    art9Requirement_a a = false ∧ refusalLawful a = false := by decide

/-! ## Art. 11 — kind of authorisation -/

inductive AuthKind | provisional | definitive
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 11 n.º 2, n.º 5 (vigor 1900-01-01). Provisional when deficiencies must be
corrected, definitive when all requirements are met. -/
def authKind (deficienciesToCorrect : Bool) : AuthKind :=
  if deficienciesToCorrect then .provisional else .definitive

/-- Source: DLR 26/2005/A [corpo] art. 11 n.º 3 (vigor 1900-01-01). A provisional authorisation lasts one year and
can be renewed up to three times. -/
def maxRenewals : Nat := 3

def provisionalValidYears (renewals : Nat) : Nat := 1 + min renewals maxRenewals

/-- Source: DLR 26/2005/A [corpo] art. 11 n.º 4 (vigor 1900-01-01). Closure duty: deficiencies still not cured
after the full provisional period (initial year + three renewals) has run out. -/
def mustClose (yearsElapsed : Nat) (deficienciesCured : Bool) : Bool :=
  !deficienciesCured && provisionalValidYears maxRenewals ≤ yearsElapsed

theorem art11_provisional_max_four_years (n : Nat) : provisionalValidYears n ≤ 4 := by
  unfold provisionalValidYears maxRenewals; omega

/-! ## Art. 14 — transmissibility -/

inductive Transfer | interVivos | mortisCausa
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 14 n.º 1-4 (vigor 1900-01-01). Transfer allowed if the acquirer meets the
requirements and asks for the authorisation in its name; heirs or legatees must ask within 90 days of the death. -/
def transferValid (t : Transfer) (acquirerMeetsRequirements requested : Bool)
    (deathDay requestDay : Nat) : Bool :=
  acquirerMeetsRequirements && requested &&
    match t with
    | .interVivos => true
    | .mortisCausa => requestDay ≤ deathDay + 90

/-! ## Art. 16 — closure -/

/-- Source: DLR 26/2005/A [corpo] art. 16 n.º 1-3 (vigor 2013-08-23). Request for closure, substitution or
extinction of levels/courses: by 15 February, for the school year starting that calendar year. -/
def closureRequestOnTime (requestDate : Date) (nextSchoolYearStart : Nat) : Bool :=
  onOrBefore requestDate ⟨nextSchoolYearStart, 2, 15⟩

/-! ## Art. 21 — technical-pedagogical direction -/

/-- Source: DLR 26/2005/A [corpo] art. 21 n.º 2, n.º 4, n.º 5, n.º 7 (vigor 1900-01-01). Facts on the head of the
technical-pedagogical direction. -/
structure DirectorCandidate where
  profQualForATaughtLevel : Bool   -- n.º 2, pre-school counts as a level (n.º 3)
  teachingYears : Nat
  qualifiedSecondaryOrHigher : Bool -- n.º 4
  profQualOrExperienceInVET : Bool  -- n.º 4
  educadorInfancia : Bool           -- n.º 5
  directsOtherEstablishment : Bool  -- n.º 7

/-- Source: DLR 26/2005/A [corpo] art. 21 n.º 2, n.º 4, n.º 5, n.º 7 (vigor 1900-01-01). Lawful head of the
technical-pedagogical direction. -/
def directorOk (c : DirectorCandidate) (vocationalTaught preSchoolEstablishment : Bool) : Bool :=
  c.profQualForATaughtLevel && c.teachingYears ≥ 2 &&
  (!vocationalTaught || (c.qualifiedSecondaryOrHigher && c.profQualOrExperienceInVET)) &&
  (!preSchoolEstablishment || c.educadorInfancia) &&
  !c.directsOtherEstablishment

/-! ## Art. 24 — conselho pedagógico -/

/-- Source: DLR 26/2005/A [corpo] art. 24 n.º 1 (vigor 1900-01-01). Minimum number of members: representative,
director, 2 parents, 1 pupil if secondary or post-secondary, 2 teachers, 1 students' association representative if
one exists (plus statutory others). -/
def councilMinSize (secondary studentAssociation : Bool) (others : Nat) : Nat :=
  1 + 1 + 2 + (if secondary then 1 else 0) + 2 + (if studentAssociation then 1 else 0) + others

/-- Source: DLR 26/2005/A [corpo] art. 24 n.º 2 (vigor 1900-01-01). Elections of c), d), e) called within 30 days
of the start of annual activities. -/
def electionsOnTime (startDay convocationDay : Nat) : Bool := convocationDay ≤ startDay + 30

theorem art24_size_bounds (s a : Bool) : 6 ≤ councilMinSize s a 0 ∧ councilMinSize s a 0 ≤ 8 := by
  cases s <;> cases a <;> decide

/-! ## Art. 26 — meetings -/

/-- Source: DLR 26/2005/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). Extraordinary meeting: convened by the
president or requested by the majority of the members. -/
def extraordinaryMeeting (presidentConvenes : Bool) (requesters members : Nat) : Bool :=
  presidentConvenes || 2 * requesters > members

/-- Source: DLR 26/2005/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). At least one ordinary meeting per quarter of
activity. -/
def ordinaryMeetingsOk (activeQuarters meetings : Nat) : Bool := activeQuarters ≤ meetings

/-- Source: DLR 26/2005/A [corpo] art. 26 n.º 2 (vigor 1900-01-01). Decision by majority, the president having a
casting vote. -/
def approved (votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  votesFor > votesAgainst || (votesFor == votesAgainst && presidentFor)

theorem art26_tie_follows_president (n : Nat) (p : Bool) : approved n n p = p := by
  cases p <;> simp [approved]

/-! ## Art. 32 — paralelismo pedagógico -/

/-- Source: DLR 26/2005/A [corpo] art. 32 n.º 1 (vigor 1900-01-01). Last school year (by starting year) of the
k-th five-year period when requested in school year `r`: periods run from the end of year `r`. -/
def periodLastYear (r k : Nat) : Nat := r + 5 * (k + 1)

/-- Source: DLR 26/2005/A [corpo] art. 32 n.º 1 (vigor 1900-01-01). The period is extended automatically unless a
reasoned cessation notice is sent at least 180 days before its term (day numbers). -/
def extended (termDay : Nat) (noticeDay : Option Nat) : Bool :=
  match noticeDay with
  | none => true
  | some n => !(n + 180 ≤ termDay)

/-- Source: DLR 26/2005/A [corpo] art. 32 n.º 2 (vigor 1900-01-01). Grant or renewal requested by 15 April. -/
def paralelismoRequestOnTime (d : Date) : Bool := onOrBefore d ⟨d.y, 4, 15⟩

theorem art32_late_notice_ineffective (t n : Nat) (h : t < n + 180) : extended t (some n) = true := by
  simp [extended]; omega

/-! ## Art. 51 — school social action -/

inductive Benefit | transport | feeExemption | other
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 51 n.º 1, n.º 5 (vigor 2013-08-23). Social-action benefits reach private
valências only under a contrato de associação, and never transport or fee/tax exemption. -/
def benefitAvailable (associationContract : Bool) (b : Benefit) : Bool :=
  associationContract && b == .other

/-- Source: DLR 26/2005/A [corpo] art. 51 n.º 3 (vigor 2013-08-23). Form handed in within 30 days of the start of
the school year. -/
def formOnTime (yearStartDay deliveryDay : Nat) : Bool := deliveryDay ≤ yearStartDay + 30

/-! ## Art. 54 — teachers -/

/-- Source: DLR 26/2005/A [corpo] art. 54 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Teacher eligibility. -/
def teacherEligible (age : Nat) (healthProven suitabilityProven qualified inhibitedBySentence : Bool) : Bool :=
  age ≥ 18 && healthProven && suitabilityProven && qualified && !inhibitedBySentence

/-- Source: DLR 26/2005/A [corpo] art. 54 n.º 3 (vigor 1900-01-01). Hiring a retired professionalised teacher who
meets the legal requirements needs no prior authorisation. -/
def retiredHireNeedsAuthorisation (meetsRequirements : Bool) : Bool := !meetsRequirements

/-! ## Art. 58 — communication -/

/-- Source: DLR 26/2005/A [corpo] art. 58 n.º 1 (vigor 1900-01-01). Annual list of teachers by 30 September. -/
def annualListOnTime (d : Date) : Bool := onOrBefore d ⟨d.y, 9, 30⟩

/-- Source: DLR 26/2005/A [corpo] art. 58 n.º 2 (vigor 1900-01-01). In-year hires: within 15 days of the contract. -/
def inYearHireOnTime (contractDay sentDay : Nat) : Bool := sentDay ≤ contractDay + 15

/-! ## Art. 60 — accumulation -/

/-- Source: DLR 26/2005/A [corpo] art. 60 n.º 2 (vigor 1900-01-01). Weekly teaching hours across all
accumulated posts, reductions of the teaching component included, at most 30. -/
def accumulationWithinCap (hoursPerPost : List Nat) (reductions : Nat) : Bool :=
  hoursPerPost.foldl (· + ·) 0 + reductions ≤ 30

/-- Source: DLR 26/2005/A [corpo] art. 60 n.º 3, n.º 4 (vigor 1900-01-01). Accumulation public + private needs
prior authorisation requested at least 15 days before the start of functions. -/
def accumulationAuthorisationOnTime (requestDay startDay : Nat) : Bool := requestDay + 15 ≤ startDay

/-! ## Art. 63 — counting service time -/

/-- Source: DLR 26/2005/A [corpo] art. 63 n.º 1 (vigor 2013-08-23). Facts on a period of private service. -/
structure PrivateService where
  schoolLegalised : Bool
  teacherLegalised : Bool
  inAccumulationWithPublic : Bool
  weeklyHoursPerSchool : List Nat
  countableInDays : Bool

/-- Source: DLR 26/2005/A [corpo] art. 63 n.º 1 a)-d) (vigor 2013-08-23). Private service counts in the public
career when all four conditions hold (≥ 11 weekly hours, possibly across several private schools). -/
def serviceCounts (s : PrivateService) : Bool :=
  s.schoolLegalised && s.teacherLegalised && !s.inAccumulationWithPublic &&
  s.weeklyHoursPerSchool.foldl (· + ·) 0 ≥ 11 && s.countableInDays

/-- Source: DLR 26/2005/A [corpo] art. 63 n.º 2 c) (vigor 2013-08-23). Annual map sent by 15 September. -/
def serviceMapOnTime (d : Date) : Bool := onOrBefore d ⟨d.y, 9, 15⟩

theorem art63_accumulated_service_not_counted (s : PrivateService) (h : s.inAccumulationWithPublic = true) :
    serviceCounts s = false := by
  simp [serviceCounts, h]

/-! ## Art. 64 — disciplinary sanctions -/

/-- Source: DLR 26/2005/A [corpo] art. 64 n.º 3 (vigor 1900-01-01). Sanctions by the regional government member. -/
inductive Sanction
  | warning
  | coima (amount : Cents)
  | prohibition (months : Nat)

/-- Source: DLR 26/2005/A [corpo] art. 64 n.º 3 b), c) (vigor 1900-01-01). Coima between 1 and 3 regional minimum
wages; prohibition between 3 months and 3 years. -/
def sanctionWithinFrame (minWage : Cents) : Sanction → Bool
  | .warning => true
  | .coima a => decide (minWage ≤ a ∧ a ≤ 3 * minWage)
  | .prohibition m => 3 ≤ m && m ≤ 36

/-- Source: DLR 26/2005/A [corpo] art. 64 n.º 4 (vigor 1900-01-01). Coima and prohibition require a disciplinary
process instructed by the education inspection. -/
def requiresProcess : Sanction → Bool
  | .warning => false
  | _ => true

/-! ## Art. 68 — contracts -/

inductive ContractKind | associacao | simples | patrocinio | comparticipacaoEspecial | programaProfissional
  | programaPreEscolar
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 68 n.º 2 (vigor 1900-01-01). Automatic renewal except for patrocínio and
special contributions, and unless a party is in breach. -/
def autoRenewed (k : ContractKind) (breach : Bool) : Bool :=
  k != .patrocinio && k != .comparticipacaoEspecial && !breach

/-- Source: DLR 26/2005/A [corpo] art. 68 n.º 4 (vigor 1900-01-01). Proposals by 30 November for the following
civil year. -/
def proposalOnTime (d : Date) (targetYear : Nat) : Bool := onOrBefore d ⟨targetYear - 1, 11, 30⟩ && targetYear ≥ 1

/-! ## Art. 71 — association-contract payments -/

/-- Source: DLR 26/2005/A [corpo] art. 71 n.º 2 (vigor 1900-01-01). Default schedule: four quarterly instalments
(another schedule may be agreed). -/
def defaultInstalments : Nat := 4

/-- Source: DLR 26/2005/A [corpo] art. 71 n.º 3 (vigor 1900-01-01). Financial documents by 31 March. -/
def financialDocsOnTime (d : Date) : Bool := onOrBefore d ⟨d.y, 3, 31⟩

/-- Source: DLR 26/2005/A [corpo] art. 71 n.º 4 (vigor 1900-01-01). Payments withheld while documents are not
delivered or requested clarifications are not received. -/
def paymentsWithheld (docsDelivered clarificationRequested clarificationReceived : Bool) : Bool :=
  !docsDelivered || (clarificationRequested && !clarificationReceived)

/-! ## Art. 72 — association-contract obligations -/

/-- Source: DLR 26/2005/A [corpo] art. 72 n.º 1 c) (vigor 1900-01-01). Enrolment applicant. -/
structure Applicant where
  sameFamily : Bool
  specialNeeds : Bool
  residentInArea : Bool
  ageMonths : Nat

/-- Source: DLR 26/2005/A [corpo] art. 72 n.º 1 c) (vigor 1900-01-01). `a` has preference over `b`: same family,
then special needs, then residence, then younger age, in this order. -/
def prefers (a b : Applicant) : Bool :=
  if a.sameFamily != b.sameFamily then a.sameFamily
  else if a.specialNeeds != b.specialNeeds then a.specialNeeds
  else if a.residentInArea != b.residentInArea then a.residentInArea
  else a.ageMonths < b.ageMonths

/-- Source: DLR 26/2005/A [corpo] art. 72 n.º 1 e) (vigor 1900-01-01). Management budget presented at least 30
days before the start of the school year. -/
def budgetOnTime (presentedDay yearStartDay : Nat) : Bool := presentedDay + 30 ≤ yearStartDay

inductive Level | preEscolar | ciclo1 | ciclo2 | ciclo3 | secundario
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 72 n.º 2 (vigor 1900-01-01). A public school of the same level triggers
cessation: < 4 km for pre-school and 1st cycle, same concelho otherwise. -/
def cessationTrigger (l : Level) (distanceMeters : Nat) (sameConcelho : Bool) : Bool :=
  match l with
  | .preEscolar | .ciclo1 => distanceMeters < 4000
  | _ => sameConcelho

/-- Source: DLR 26/2005/A [corpo] art. 72 n.º 2 (vigor 1900-01-01). The contract ceases three years after the
public school is made available (school years counted by calendar year). -/
def ceasesInYear (availableYear : Nat) : Nat := availableYear + 3

/-- Source: DLR 26/2005/A [corpo] art. 72 n.º 1 g) (vigor 1900-01-01). Rejection on special needs or learning
difficulties is never allowed; within the authorised capacity enrolment is guaranteed (c)). -/
def rejectionLawful (withinCapacity rejectedForSpecialNeeds : Bool) : Bool :=
  !withinCapacity && !rejectedForSpecialNeeds

theorem art72_four_km_cliff :
    cessationTrigger .ciclo1 3999 false = true ∧ cessationTrigger .ciclo1 4000 false = false := by decide

/-- A child with special needs living outside the area beats a resident without special needs. -/
theorem art72_special_needs_before_residence (m n : Nat) :
    prefers ⟨false, true, false, m⟩ ⟨false, false, true, n⟩ = true := by
  simp [prefers]

/-! ## Art. 75 — simple contracts -/

/-- Source: DLR 26/2005/A [corpo] art. 75 n.º 1, n.º 2 (vigor 1900-01-01). Pupil list within 30 days of the start
of the school year, and updated within 30 days of any change. -/
def pupilListOnTime (triggerDay sentDay : Nat) : Bool := sentDay ≤ triggerDay + 30

/-- Source: DLR 26/2005/A [corpo] art. 75 n.º 3 (vigor 1900-01-01). Default: four quarterly instalments. -/
def simpleContractInstalments : Nat := 4

/-! ## Art. 78 — patrocínio -/

/-- Source: DLR 26/2005/A [corpo] art. 78 n.º 1 a) (vigor 1900-01-01). The region bears at least 50 % of running
costs (share in milli-percent). -/
def patrocinioShareOk (share : Rate) : Bool := decide (50000 ≤ share ∧ share ≤ 100000)

/-! ## Art. 80 — special contributions -/

/-- Source: DLR 26/2005/A [corpo] art. 80 n.º 1 (vigor 1900-01-01). Eligible objectives (judgment inputs) for an
establishment integrated in the objectives of the education system. -/
structure SpecialObjectives where
  startupOrInnovationApproved : Bool
  viabilityAtRisk : Bool
  facilitiesWorks : Bool
  otherInvestmentPreApproved : Bool

def specialContributionEligible (integrated : Bool) (o : SpecialObjectives) : Bool :=
  integrated && (o.startupOrInnovationApproved || o.viabilityAtRisk || o.facilitiesWorks ||
    o.otherInvestmentPreApproved)

/-- Source: DLR 26/2005/A [corpo] art. 80 n.º 2 (vigor 1900-01-01). Request by 30 November of each year. -/
def specialRequestOnTime (d : Date) : Bool := onOrBefore d ⟨d.y, 11, 30⟩

/-! ## Art. 82 — publicly funded goods -/

/-- Source: DLR 26/2005/A [corpo] art. 82 n.º 1 (vigor 1900-01-01). Goods remain assigned to education for at
least 30 years unless a Government Council resolution authorises otherwise. -/
def stillAssigned (yearsSinceTransfer : Nat) (resolutionAuthorises : Bool) : Bool :=
  yearsSinceTransfer < 30 && !resolutionAuthorises

/-- Source: DLR 26/2005/A [corpo] art. 82 n.º 2 (vigor 1900-01-01). Alienation of publicly funded assets needs a
prior resolution. -/
def alienationLawful (priorResolution : Bool) : Bool := priorResolution

/-- Source: DLR 26/2005/A [corpo] art. 82 n.º 3 (vigor 1900-01-01). On alienation or extinction, the value of the
publicly funded share reverts to the Region (exact, 10⁻⁵ cent). -/
def reversion (value : Cents) (publicShare : Rate) (alienatedOrExtinct : Bool) : Int :=
  if alienatedOrExtinct then scaled value publicShare else 0

theorem art82_reversion_bounded (v : Cents) (s : Rate) (b : Bool) (hv : 0 ≤ v) (hs0 : 0 ≤ s)
    (hs : s ≤ 100000) : 0 ≤ reversion v s b ∧ reversion v s b ≤ v * 100000 := by
  unfold reversion scaled
  unfold Cents Rate at *
  cases b
  · simp; omega
  · simp only [if_true]
    constructor
    · exact Int.mul_nonneg hv hs0
    · exact Int.mul_le_mul_of_nonneg_left hs hv

/-! ## Art. 83 — public professional schools -/

/-- Source: DLR 26/2005/A [corpo] art. 83 n.º 5, n.º 6 (vigor 2013-08-23). Eligibility for management posts:
career teachers or trainers with a valid certificate, teaching at least 22 weekly hours in that school. -/
def managementEligible (careerTeacher validTrainerCertificate : Bool) (weeklyHours : Nat) : Bool :=
  (careerTeacher || validTrainerCertificate) && weeklyHours ≥ 22

/-! ## Art. 91 — public funding of private professional schools -/

/-- Source: DLR 26/2005/A [corpo] art. 91 n.º 3 (vigor 2013-08-23). Public funding above 50 % of the budget
obliges the school to recruit by concurso (share in milli-percent). -/
def mustRecruitByConcurso (publicShare : Rate) : Bool := decide (publicShare > 50000)

theorem art91_fifty_cliff : mustRecruitByConcurso 50000 = false ∧ mustRecruitByConcurso 50001 = true := by
  decide

end Law.Acts.DLR_26_2005_A.P013
