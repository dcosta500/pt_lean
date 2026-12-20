import Law.Common
import Law.Prazos.Counting

/-!
# DL 176/2003 (abono de família para crianças e jovens, subsídio de funeral, bolsa de estudo): residence, conditions,
# amounts, start and duration, requests, annual proofs, fines, prescription

## Articles formalized
7 (resident), 8-A (single-parent household), 11 (conditions and age limits of the child allowance), 12-B (study
grant), 13 (funeral grant), 14 (income brackets and amounts), 15 (additional September amount), 15-A (pre-natal
amount), 19 (start), 20 (period of payment), 21-A (start and duration of the pre-natal allowance), 31 (who may
apply), 32 (deadline to apply), 38 (declaration of changes), 40 (annual proof of income), 41 (effects of missing
income proof), 42 (reduction of the amount after the annual proof), 44 (school proof deadline), 45 (effects of
missing school proof), 46 (missing documents), 47 (fines), 52 (prescription).
Not formalized (triage file): 58 (follow-up committee, organisational), 61 (spent transitional rule of 2003/2004).

## Modelling choices and readings
* Money is an integer number of cents (`Law.Cents`). Amounts fixed by portaria (art. 17) and the IAS are parameters.
  The 50 % majoration of art. 14 n.º 4 is returned as `scaled _ 150000` (units of 10⁻⁵ cent, as in `Law.Common`).
* Ages are completed years computed from a birth date. "Até à idade de 16 anos" is read as "until the 16th birthday",
  so the four age bands of art. 11 n.º 2 are the half-open intervals [0,16), [16,18), [18,21), [21,24) and the limit
  of the disabled is [0,24). Art. 20 n.º 3 (a limit reached during the school year keeps the right to its end)
  is consistent with this reading, because the limit is reached on a birthday.
* Art. 11 n.º 1 "inferiores ao valor limite fixado na determinação do escalão de rendimentos mais elevado": the only
  fixed limit in art. 14 n.º 2 is 2,5 IAS (the 5th bracket has no upper limit), so the limit is read as 2,5 × 14 IAS
  (`incomeBelowTopLimit`). See the finding.
* Art. 11 n.º 4: the medical declaration extends the upper limits of b) to d) by "até três anos"; the number of years
  actually granted is an input, capped at 3. Art. 11 n.º 5 is read as also requiring that declaration.
* Art. 20 n.º 3: the grace until the end of the school year is modelled as "the age requirement was met on the first day
  of the school year".
* Art. 32 n.º 1: "seis meses a partir do 1.º dia do mês seguinte" is read as ending on the 1st day of the 6th month after
  (the CC art. 279 c) corresponding day); the other reading, the last day of the month before that, is `lastDayAlt`.
  Where art. 32 n.ºs 2 and 3 both apply (judicial decision subject to transcription) the later trigger date is used.
* Art. 19 n.º 3 and art. 32 n.º 3 count the six months differently (from the date of the final judgment, and from the
  1st day of the following month); `art19_n3_window_shorter` shows a request that is within time under art. 32 but late
  under art. 19 n.º 3. Both rules are kept as written; they answer different questions (deadline to apply, start of
  payment), so this is an observation, not a finding.
* Art. 38 n.º 2 says the residence change must be declared "observando o prazo estipulado no artigo anterior"; art. 37
  fixes no period (declaration in the application for the funeral grant), so the 10 working days of n.º 1 are used.
* Art. 31 n.º 2 "maior de 18 anos" is read literally: older than 18 completed years (`holderMayApply_18`).
* Working-day periods use `Law.Prazos.addC` with a calendar given by a predicate `biz : Nat → Bool` on `Date.toDays`.
* Art. 7: "sem prejuízo de instrumento internacional" and the conditions of the portaria of n.º 4 b) are inputs.
* Art. 45 n.º 3 "salvo justificação atendível" is read as an exception to the loss of the suspended instalments.
* Art. 47: the fines are given as intervals in cents for the infractions listed; art. 47 n.º 1 requires that the
  false declaration led to an undue grant, n.º 2 does not.

## Findings
* `bracket5_never_eligible`, `bracket4_at_cap_excluded`: depends on the reading. Art. 11 n.º 1
  grants the right to households with income «inferiores ao valor limite fixado na determinação do
  escalão de rendimentos mais elevado», and the highest bracket of art. 14 n.º 2 has no upper limit
  («5.º escalão - rendimentos superiores a 2,5»).
  - the limit is 2,5 IAS and every bracket is meant to have an amount: no household of the 5th
    bracket can have the right, and one at exactly 2,5 IAS, which is in the 4th bracket («iguais ou
    inferiores a 2,5»), is excluded by «inferiores»;
  - the last bracket is the one of those without the right, as in the republication of DL 245/2008,
    which has the same art. 11 n.º 1 and an open 6th bracket («superiores a 5»): the 5th bracket is
    no contradiction, and only the household at exactly 2,5 IAS is left;
  - the highest bracket has no limit, so art. 11 n.º 1 excludes nobody by income. No defect.

## Left out
Art. 7 n.º 1 "sem prejuízo" clauses, the amounts of art. 17 portaria, art. 12 (levels of vocational courses), organs and
information exchange provisions (art. 29, 40 n.º 6, 42 n.º 4, 44 n.º 4).
-/

namespace Law.Acts.DL_176_2003.P006

open Law

/-! ## Calendar helpers -/

/-- Date `n` years later; 29 February becomes the last day of the month when the target year is not leap. -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  if t.d ≤ Date.daysInMonth y t.m then ⟨y, t.m, t.d⟩ else ⟨y, t.m, Date.daysInMonth y t.m⟩

/-- Date `k` months later, day clamped to the length of the month. -/
def addMonthsClamp (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- 1st day of the month following the one of `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Month index `year * 12 + (month - 1)`, to count months. -/
def monthIdx (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- Completed years at `t` of a person born on `birth`. -/
def completedYears (birth t : Date) : Nat :=
  let k := t.y - birth.y
  if addYears birth k ≤ t then k else k - 1

/-- First day (1 September) of the school year that contains `t`. -/
def schoolYearStart (t : Date) : Date := if 9 ≤ t.m then ⟨t.y, 9, 1⟩ else ⟨t.y - 1, 9, 1⟩

/-- Last day (31 August) of the school year that contains `t`. -/
def schoolYearEnd (t : Date) : Date := ⟨(schoolYearStart t).y + 1, 8, 31⟩

/-! ## Art. 7: resident -/

/-- Benefit for which residence is being assessed. -/
inductive Benefit where
  | funeral
  | childAllowance
  | other
  deriving DecidableEq, Repr

/-- Facts about a person for art. 7. -/
structure Person where
  national : Bool
  habitualDomicileInPT : Bool
  foreigner : Bool
  refugeeOrStateless : Bool
  validResidencePermit : Bool
  validStayPermit : Bool
  validWorkVisa : Bool
  validTemporaryProtection : Bool
  validStayTitleOrExtension : Bool
  portariaConditionsMet : Bool
  /-- worker of the Portuguese public administration (public or private law bond) or member of his household -/
  publicWorkerOrHousehold : Bool
  workerServesAbroad : Bool
  workerPaidByStateAtLeastPartly : Bool

/-- Source: DL 176/2003 [corpo] art. 7 n.º 1 a) (vigor 2022-08-20). A national with habitual domicile in Portugal is resident. -/
def residentN1a (p : Person) : Bool := p.national && p.habitualDomicileInPT

/-- Source: DL 176/2003 [corpo] art. 7 n.º 1 b) (vigor 2022-08-20). A foreigner, refugee or stateless person with a valid residence permit is resident. -/
def residentN1b (p : Person) : Bool := (p.foreigner || p.refugeeOrStateless) && p.validResidencePermit

/-- Source: DL 176/2003 [corpo] art. 7 n.º 2 (vigor 2022-08-20). National public-administration workers serving abroad and paid at least partly by the State, and their household, are resident. -/
def residentN2 (p : Person) : Bool :=
  p.national && p.publicWorkerOrHousehold && p.workerServesAbroad && p.workerPaidByStateAtLeastPartly

/-- Source: DL 176/2003 [corpo] art. 7 n.º 3 (vigor 2022-08-20). For the funeral grant only: foreigners with a valid stay permit or work visa, and refugees or stateless persons with a valid temporary protection title, are equated to residents. -/
def residentN3 (b : Benefit) (p : Person) : Bool :=
  decide (b = Benefit.funeral) &&
    ((p.foreigner && (p.validStayPermit || p.validWorkVisa)) || (p.refugeeOrStateless && p.validTemporaryProtection))

/-- Source: DL 176/2003 [corpo] art. 7 n.º 4 a), b) (vigor 2022-08-20). For the child allowance only: refugees or stateless persons with valid temporary protection, and foreigners with valid stay titles or extensions under the conditions of the portaria. -/
def residentN4 (b : Benefit) (p : Person) : Bool :=
  decide (b = Benefit.childAllowance) &&
    ((p.refugeeOrStateless && p.validTemporaryProtection) ||
      (p.foreigner && p.validStayTitleOrExtension && p.portariaConditionsMet))

/-- Source: DL 176/2003 [corpo] art. 7 n.º 1, n.º 2, n.º 3, n.º 4 (vigor 2022-08-20). A person is resident for a benefit if any of the paths of art. 7 n.ºs 1 to 4 holds. -/
def isResident (b : Benefit) (p : Person) : Bool :=
  residentN1a p || residentN1b p || residentN2 p || residentN3 b p || residentN4 b p

/-- Facts of a foreign minor under art. 7 n.º 5. -/
structure ForeignMinor where
  isMinor : Bool
  foreignNotBornInPT : Bool
  presentInPT : Bool
  /-- the person exercising parental responsibility or the guardian under a protection or civil tutelary measure is resident for the benefit -/
  carerResidentForBenefit : Bool
  requestUnderLaw23_2007Or27_2008 : Bool
  /-- days since the request was made -/
  daysSinceRequest : Nat

/-- Source: DL 176/2003 [corpo] art. 7 n.º 5 (vigor 2022-08-20). A foreign minor not born in Portugal but present has the residence status of his carer if the request was made more than 30 days ago. -/
def minorResidentN5 (m : ForeignMinor) : Bool :=
  m.isMinor && m.foreignNotBornInPT && m.presentInPT && m.carerResidentForBenefit &&
    m.requestUnderLaw23_2007Or27_2008 && decide (30 < m.daysSinceRequest)

/-- Source: DL 176/2003 [corpo] art. 7 n.º 6 (vigor 2022-08-20). If the request of n.º 5 is refused, the child allowance right that rests on n.º 5 ends. -/
def childAllowanceViaN5 (m : ForeignMinor) (requestRefused : Bool) : Bool :=
  minorResidentN5 m && !requestRefused

/-! ## Art. 8-A: single-parent household -/

/-- The one additional person of a household made up of child allowance holders. -/
inductive OtherMember where
  | ascendantRelative (degree : Nat)
  | collateralRelative (degree : Nat) (adult : Bool)
  | adopter
  | guardian
  | entrustedByCompetentDecision

/-- Whether the person is one of the kinds that make the household single-parent. -/
def OtherMember.qualifies : OtherMember → Bool
  | .ascendantRelative d => 1 ≤ d && d ≤ 3
  | .collateralRelative d adult => adult && 1 ≤ d && d ≤ 3
  | .adopter => true
  | .guardian => true
  | .entrustedByCompetentDecision => true

/-- Source: DL 176/2003 [corpo] art. 8-A (vigor 2010-08-01). Single-parent household: the holders plus exactly one other person who is an ascendant relative or in-law up to 3rd degree, an adult collateral up to 3rd degree, an adopter, guardian or person to whom the applicant was entrusted. -/
def isMonoparental (othersAreAllHolders : Bool) (extra : List OtherMember) : Bool :=
  othersAreAllHolders && extra.length == 1 && extra.all OtherMember.qualifies

/-! ## Art. 14: brackets and amounts (needed by arts. 11, 12-B, 15) -/

/-- Source: DL 176/2003 [corpo] art. 14 n.º 2, n.º 3 (vigor 2023-01-01). Income bracket (1 to 5) of the annual reference income against 0,5, 1, 1,7 and 2,5 times 14 IAS; upper limits inclusive. -/
def escalao (ias income : Int) : Nat :=
  if income * 100 ≤ 50 * (14 * ias) then 1
  else if income * 100 ≤ 100 * (14 * ias) then 2
  else if income * 100 ≤ 170 * (14 * ias) then 3
  else if income * 100 ≤ 250 * (14 * ias) then 4
  else 5

/-- Source: DL 176/2003 [corpo] art. 14 n.º 4, n.º 6 (vigor 2023-01-01). Single-parent majoration of 50 % on the benefit plus its majorations and bonuses, in units of 10⁻⁵ cent. -/
def monoparentalTotal (base majorations bonuses : Cents) : Int :=
  scaled (base + majorations + bonuses) 150000

/-- Source: DL 176/2003 [corpo] art. 14 n.º 5 (vigor 2023-01-01). Age majoration in the first 6 years of life; the amounts come from the portaria (parameter `portaria`). -/
def ageMajoration (portaria : Nat → Cents) (ageYears : Nat) : Cents :=
  if ageYears < 6 then portaria ageYears else 0

/-- Source: DL 176/2003 [corpo] art. 14 n.º 7, n.º 8 (vigor 2023-01-01). A reassessed bracket takes effect from the month after the month of the facts (month index). -/
def reassessmentFirstMonth (factMonth : Nat) : Nat := factMonth + 1

/-! ## Art. 11: conditions and age limits -/

/-- Level of the course attended. -/
inductive Level where
  | basic
  | secondary
  | higher
  deriving DecidableEq, Repr

def Level.rank : Level → Nat
  | .basic => 1
  | .secondary => 2
  | .higher => 3

/-- Schooling situation of the child (arts. 11 n.º 2 to n.º 5). -/
structure Study where
  /-- level of the school or vocational course (n.º 3) the child is enrolled in, if any -/
  level : Option Level
  /-- curricular internship indispensable for the diploma -/
  internship : Bool
  /-- disability for which benefits for disability charges are due -/
  disabled : Bool
  /-- medical declaration of illness or accident that prevents normal school performance (n.º 4) -/
  medicalDeclaration : Bool
  /-- years of extension granted under n.º 4 (at most 3 count) -/
  extensionYears : Nat

def Study.enrolledAtLeast (s : Study) (l : Level) : Bool :=
  s.internship || (match s.level with | some k => decide (l.rank ≤ k.rank) | none => false)

/-- Source: DL 176/2003 [corpo] art. 11 n.º 2 a), b), c), d), e), n.º 3, n.º 4, n.º 5 (vigor 2018-01-01). Age bands of the child allowance by completed years, extended up to 3 years for b) to d) with a medical declaration, and to 27 for disabled students of higher level. -/
def ageStudyOk (age : Nat) (s : Study) : Bool :=
  let ext := if s.medicalDeclaration then min s.extensionYears 3 else 0
  decide (age < 16) ||
  (decide (16 ≤ age ∧ age < 18 + ext) && s.enrolledAtLeast .basic) ||
  (decide (18 ≤ age ∧ age < 21 + ext) && s.enrolledAtLeast .secondary) ||
  (decide (21 ≤ age ∧ age < 24 + ext) && s.enrolledAtLeast .higher) ||
  (s.disabled && decide (age < 24)) ||
  (s.disabled && s.medicalDeclaration && decide (24 ≤ age ∧ age < 27) && s.enrolledAtLeast .higher)

/-- Source: DL 176/2003 [corpo] art. 11 n.º 1 (vigor 2018-01-01). Annual reference income strictly below 2,5 × 14 IAS, read as "o valor limite fixado na determinação do escalão de rendimentos mais elevado". -/
def incomeBelowTopLimit (ias income : Int) : Bool := decide (income * 100 < 250 * (14 * ias))

/-- Source: DL 176/2003 [corpo] art. 11 n.º 1 (vigor 2018-01-01). Right to the child allowance: household income below the top limit or an isolated person, born alive, no work except under a contract in school holidays, and the age conditions of n.º 2. -/
def childAllowanceRight (ias income : Cents) (isolatedPerson bornAlive worksOutsideHolidayContract : Bool)
    (age : Nat) (s : Study) : Bool :=
  (incomeBelowTopLimit ias income || isolatedPerson) && bornAlive && !worksOutsideHolidayContract && ageStudyOk age s

/-! ## Art. 12-B: study grant -/

/-- Source: DL 176/2003 [corpo] art. 12-B n.º 1, n.º 2 (vigor 2009-08-29). Study grant: holder of the child allowance in bracket 1 or 2, attending the 10th to 12th year or equivalent, under 18 (or turning 18 during the school year, which keeps the right to its end), with school progress. -/
def bolsaRight (holder : Bool) (bracket : Nat) (attendingYears10to12 : Bool) (birth t : Date) (schoolProgress : Bool) : Bool :=
  let limit := addYears birth 18
  holder && (bracket == 1 || bracket == 2) && attendingYears10to12 &&
    (decide (t < limit) || decide (schoolYearStart t ≤ limit)) && schoolProgress

/-! ## Art. 13: funeral grant -/

/-- Source: DL 176/2003 [corpo] art. 13 n.º 1, n.º 2 (vigor 1900-01-01). Funeral grant: applicant proves the expenses; the deceased was resident and not covered by a compulsory regime giving a death benefit, unless that benefit is below 50 % of the general-regime minimum (`minimum`). -/
def funeralRight (provenExpenses deceasedResident : Bool) (deathBenefit : Option Cents) (minimum : Cents) : Bool :=
  provenExpenses && deceasedResident &&
    (match deathBenefit with
     | none => true
     | some b => decide (2 * b < minimum))

/-- Source: DL 176/2003 [corpo] art. 13 n.º 3 (vigor 1900-01-01). If a third party's act caused the death and compensation for funeral costs is due, the paying institution is reimbursed the value of the grant. -/
def funeralReimbursement (deathByThirdParty compensationForFuneralDue : Bool) (grantPaid : Cents) : Cents :=
  if deathByThirdParty && compensationForFuneralDue then grantPaid else 0

/-! ## Art. 15 and art. 15-A -/

/-- Calendar-year age: the year minus the birth year. -/
def calendarAge (birth : Date) (year : Nat) : Nat := year - birth.y

/-- Source: DL 176/2003 [corpo] art. 15 n.º 1 (vigor 2010-06-25). Additional amount in September for children in the 1st bracket whose age during the calendar year is between 6 and 16 (inclusive) and who are enrolled. -/
def additionalAmountDue (bracket ageDuringYear : Nat) (enrolled : Bool) : Bool :=
  bracket == 1 && decide (6 ≤ ageDuringYear ∧ ageDuringYear ≤ 16) && enrolled

/-- Source: DL 176/2003 [corpo] art. 15 n.º 1 (vigor 2010-06-25). Amount paid in a month: in September, an additional amount equal to the allowance. -/
def monthlyPayment (month : Nat) (base : Cents) (additionalDue : Bool) : Cents :=
  if additionalDue && month == 9 then 2 * base else base

/-- Source: DL 176/2003 [corpo] art. 15-A n.º 1, n.º 2, n.º 3 (vigor 2010-08-01). Pre-natal amount: allowance plus the majoration of the first 12 months, times the number of medically proven unborn children, with the 50 % single-parent majoration if the holder lives alone or the household has only holders; in units of 10⁻⁵ cent. -/
def prenatalAmount (base majorationFirst12Months : Cents) (unborn : Nat) (livesAlone householdOnlyHolders : Bool) : Int :=
  let unit := base + majorationFirst12Months
  let perChild := if livesAlone || householdOnlyHolders then scaled unit 150000 else scaled unit 100000
  perChild * unborn

/-! ## Art. 21-A: pre-natal allowance period (month indices) -/

/-- Source: DL 176/2003 [corpo] art. 21-A n.º 1 (vigor 2009-01-01). The pre-natal allowance starts the month after the 13th week of gestation is reached. -/
def prenatalFirstMonth (month13thWeek : Nat) : Nat := month13thWeek + 1

/-- Source: DL 176/2003 [corpo] art. 21-A n.º 2, n.º 3, n.º 4 (vigor 2009-01-01). Last month paid: the month of an interruption of pregnancy; otherwise the month of birth if gestation exceeded 40 weeks, else six months from the first. -/
def prenatalLastMonth (first gestationWeeks birthMonth : Nat) (interruptionMonth : Option Nat) : Nat :=
  match interruptionMonth with
  | some m => m
  | none => if 40 < gestationWeeks then birthMonth else first + 5

/-- Source: DL 176/2003 [corpo] art. 21-A n.º 1, n.º 2, n.º 4 (vigor 2009-01-01). The allowance is paid for month `m` iff it lies between the first and last month inclusive. -/
def prenatalPaid (first last m : Nat) : Bool := decide (first ≤ m ∧ m ≤ last)

/-! ## Art. 32 and art. 19: deadline to apply and start -/

/-- Source: DL 176/2003 [corpo] art. 32 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Triggering date: the fact, the transcription in the central registers if required, or the final judgment if recognition depends on a court decision (later date if both apply). -/
def applicationTrigger (fact : Date) (transcription finalJudgment : Option Date) : Date :=
  let a := match transcription with | some d => if fact ≤ d then d else fact | none => fact
  match finalJudgment with | some d => if a ≤ d then d else a | none => a

/-- Source: DL 176/2003 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Last day to apply: the 1st day of the 6th month after the 1st day of the month following the trigger. -/
def applicationDeadline (trigger : Date) : Date := addMonthsClamp (firstOfNextMonth trigger) 6

/-- Alternative reading of art. 32 n.º 1: the day before the day of `applicationDeadline`. -/
def lastDayAlt (trigger : Date) : Date := Date.ofDays ((applicationDeadline trigger).toDays - 1)

/-- Source: DL 176/2003 [corpo] art. 19 n.º 1, n.º 2 (vigor 1900-01-01). Start of the allowance: the month after the determining fact if applied for in time, otherwise the month after the application. -/
def allowanceStart (fact applied deadline : Date) : Date :=
  if applied ≤ deadline then firstOfNextMonth fact else firstOfNextMonth applied

/-- Source: DL 176/2003 [corpo] art. 19 n.º 3 (vigor 1900-01-01). When a court judgment is required: the start refers to the date of the final judgment if applied for within six months of it, otherwise the month after the application. -/
def allowanceStartJudicial (finalJudgment applied : Date) : Date :=
  if applied ≤ addMonthsClamp finalJudgment 6 then finalJudgment else firstOfNextMonth applied

/-! ## Art. 20: period of payment -/

/-- Source: DL 176/2003 [corpo] art. 20 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Monthly payment during the school year (1 September to 31 August) while the age and study conditions of art. 11 hold; a limit reached during the school year keeps the right to its end (the conditions held on its first day). -/
def paidInMonth (birth t : Date) (s : Study) : Bool :=
  ageStudyOk (completedYears birth t) s || ageStudyOk (completedYears birth (schoolYearStart t)) s

/-! ## Art. 31: who may apply -/

/-- Facts about the person applying (art. 31 n.º 1). -/
structure Applicant where
  parentOrDeFactoEquivalentOrLegalRep : Bool
  holderInHisHousehold : Bool
  suitablePersonSharingTableAndHome : Bool
  entrustedAdministrativelyOrJudicially : Bool
  entityHavingCustodyAndCare : Bool
  situationProven : Bool

/-- Source: DL 176/2003 [corpo] art. 31 n.º 1 a), b) (vigor 1900-01-01). Parents or equivalents or legal representatives if the holder is in their household; or a suitable cohabiting person, a person to whom the holder was entrusted, or the entity with custody, if the situation is proven. -/
def mayApply (a : Applicant) : Bool :=
  (a.parentOrDeFactoEquivalentOrLegalRep && a.holderInHisHousehold) ||
  ((a.suitablePersonSharingTableAndHome || a.entrustedAdministrativelyOrJudicially || a.entityHavingCustodyAndCare) &&
    a.situationProven)

/-- Source: DL 176/2003 [corpo] art. 31 n.º 2 (vigor 1900-01-01). The holder may apply if older than 18 years (completed years, literal reading). -/
def holderMayApply (ageYears : Nat) : Bool := decide (18 < ageYears)

/-- Source: DL 176/2003 [corpo] art. 31 n.º 3 (vigor 1900-01-01). All applications of one household with several holders are made by the same person. -/
def sameApplicant (applicants : List Nat) : Bool :=
  match applicants with
  | [] => true
  | a :: rest => rest.all (· == a)

/-! ## Art. 38: declarations (working-day period) -/

/-- Source: DL 176/2003 [corpo] art. 38 n.º 1 (vigor 2008-07-01). Last day to declare a situation changing, suspending or ending the benefits: 10 working days after it (`Date.toDays`; `biz` says which days are working days). -/
def declarationDeadline (biz : Nat → Bool) (occurrence : Date) : Nat :=
  Law.Prazos.addC biz occurrence.toDays 10

/-- Source: DL 176/2003 [corpo] art. 38 n.º 2 (vigor 2008-07-01). A change of residence is declared within the period of n.º 1 (art. 37, to which it points, sets no period). -/
def residenceChangeDeadline (biz : Nat → Bool) (occurrence : Date) : Nat := declarationDeadline biz occurrence

/-- Source: DL 176/2003 [corpo] art. 38 n.º 3 (vigor 2008-07-01). A change in the household that alters its single-parent character is declared within the period of n.º 1. -/
def householdChangeDeadline (biz : Nat → Bool) (occurrence : Date) : Nat := declarationDeadline biz occurrence

/-! ## Arts. 40 and 41: annual income proof -/

/-- Source: DL 176/2003 [corpo] art. 40 n.º 1, n.º 2 (vigor 2009-01-01). The annual proof of income, household and residence is made in October. -/
def annualProofOnTime (presented : Date) : Bool := presented.m == 10

/-- Source: DL 176/2003 [corpo] art. 40 n.º 5 (vigor 2009-01-01). The income proof refers to the previous calendar year and takes effect on 1 January of the following year. -/
def proofReferenceYear (presented : Date) : Nat := presented.y - 1

/-- Source: DL 176/2003 [corpo] art. 40 n.º 5 (vigor 2009-01-01). First day on which the annual proof takes effect. -/
def proofEffectiveFrom (presented : Date) : Date := ⟨presented.y + 1, 1, 1⟩

/-- Source: DL 176/2003 [corpo] art. 40 n.º 1, n.º 3, n.º 6 (vigor 2009-01-01). Declaration needed: for benefits managed by ISS, I. P., only if the official income exchange is impossible or raises doubts; for other managers always, unless an exchange of information is in place. -/
def declarationRequired (managedByISS officialProofPossible doubts exchangeInPlace : Bool) : Bool :=
  if managedByISS then !officialProofPossible || doubts else !exchangeInPlace

/-- Source: DL 176/2003 [corpo] art. 40 n.º 4 (vigor 2009-01-01). With an official income proof, the annual proof of household composition is waived (changes must still be declared in 10 working days). -/
def householdProofRequired (officialIncomeProof : Bool) : Bool := !officialIncomeProof

/-- Source: DL 176/2003 [corpo] art. 41 n.º 1 (vigor 2009-01-01). Payment is suspended from the second month after the end of the October period of the year `y`. -/
def suspensionFirstMonth (y : Nat) : Date := addMonthsClamp ⟨y, 10, 1⟩ 2

/-- Source: DL 176/2003 [corpo] art. 41 n.º 2 (vigor 2009-01-01). After notification, if the proof is not given within 10 working days and there is no valid justification, the right is lost. -/
def rightLostForMissingProof (biz : Nat → Bool) (notified : Date) (proofGiven : Option Date) (justified : Bool) : Bool :=
  !justified && (match proofGiven with
    | none => true
    | some d => decide (declarationDeadline biz notified < d.toDays))

/-- Source: DL 176/2003 [corpo] art. 41 n.º 2 (vigor 2009-01-01). Months without right: from 1 January of the year the proof would take effect to the end of the month in which it is given (month indices). -/
def lostMonth (effectYear : Nat) (proofGiven : Date) (m : Nat) : Bool :=
  decide (effectYear * 12 ≤ m ∧ m ≤ monthIdx proofGiven)

/-! ## Art. 42: reduction after the annual proof -/

/-- Source: DL 176/2003 [corpo] art. 42 n.º 1, n.º 3 (vigor 2009-01-01). The managing entity must notify and allow rectification only when the new amount is lower than the one being paid. -/
def mustNotifyReduction (old new : Cents) : Bool := decide (new < old)

/-- Source: DL 176/2003 [corpo] art. 42 n.º 1 a) (vigor 2009-01-01). The reduction applies from the calendar year after the year of the proof. -/
def reductionFirstYear (proofYear : Nat) : Nat := proofYear + 1

/-- Source: DL 176/2003 [corpo] art. 42 n.º 1 b) (vigor 2009-01-01). Last day to ask for rectification of the bracket: 10 working days after notification. -/
def rectificationDeadline (biz : Nat → Bool) (notified : Date) : Nat := declarationDeadline biz notified

/-- Source: DL 176/2003 [corpo] art. 42 n.º 2 (vigor 2009-01-01). Without a rectification request in time, the allowance is paid at the amounts previously determined. -/
def amountAfterWindow (determined : Cents) (rectified : Option Cents) : Cents := rectified.getD determined

/-! ## Arts. 44 and 45: school proof -/

/-- Source: DL 176/2003 [corpo] art. 44 n.º 1 (vigor 2012-07-01). School proofs are presented in July. -/
def schoolProofOnTime (presented : Date) : Bool := presented.m == 7

/-- Source: DL 176/2003 [corpo] art. 44 n.º 2 (vigor 2012-07-01). The medical declaration of art. 11 n.º 4 is presented with the school proof of the year in which the situation occurs. -/
def medicalDeclarationYearN4 (occurrenceYear : Nat) : Nat := occurrenceYear

/-- Source: DL 176/2003 [corpo] art. 44 n.º 3 (vigor 2012-07-01). For the case of art. 11 n.º 5 the declaration goes with the school proof of the year the young person turns 24. -/
def medicalDeclarationYearN5 (birth : Date) : Nat := birth.y + 24

/-- Outcome of a monthly instalment. -/
inductive Status where
  | paid
  | suspended
  | lost
  deriving DecidableEq, Repr

/-- Source: DL 176/2003 [corpo] art. 45 n.º 1, n.º 2, n.º 3 (vigor 2012-07-01). Status of the instalment of month index `m` (from September of year `y`) when the school proof due in year `y` was not presented in July: suspended if never presented; paid with arrears if presented by 31 December of `y`; if presented from 1 January of the next year, lost up to the month of presentation unless justified, paid again from the 1st of the month after. -/
def instalmentStatus (y : Nat) (presented : Option Date) (justified : Bool) (m : Nat) : Status :=
  match presented with
  | none => .suspended
  | some d =>
    if d.y ≤ y then .paid
    else if justified then .paid
    else if m < monthIdx (firstOfNextMonth d) then .lost else .paid

/-! ## Art. 46: missing documents -/

/-- Source: DL 176/2003 [corpo] art. 46 n.º 1, n.º 2 (vigor 1900-01-01). The procedure is suspended if the missing document is not delivered within 10 working days of the communication. -/
def procedureSuspended (biz : Nat → Bool) (communicated : Date) (delivered : Option Date) : Bool :=
  match delivered with
  | none => true
  | some d => decide (declarationDeadline biz communicated < d.toDays)

/-! ## Art. 47: fines -/

/-- Declarations covered by art. 47. -/
inductive Declaration where
  | art21A4 | art33 | art34 | art35 | art37 | art38 | art39
  | art36 | art40 | art45A
  deriving DecidableEq, Repr

/-- Source: DL 176/2003 [corpo] art. 47 n.º 1, n.º 2 (vigor 2009-01-01). Fine frame in cents for a false declaration or omission: 100 to 250 euros if it led to an undue grant (art. 21-A n.º 4, 33 to 35, 37 to 39); 250 to 2494 euros for false declarations under arts. 36, 40 and 45-A. -/
def fineFrame (d : Declaration) (undueGrant : Bool) : Option (Cents × Cents) :=
  match d with
  | .art36 | .art40 | .art45A => some (25000, 249400)
  | _ => if undueGrant then some (10000, 25000) else none

/-! ## Art. 52: prescription -/

/-- Source: DL 176/2003 [corpo] art. 52 n.º 3 (vigor 1900-01-01). Instalments suspended for non-compliance attributable to the holder count as put to payment. -/
def countsAsPutToPayment (putToPayment suspendedForHolderDefault : Bool) : Bool :=
  putToPayment || suspendedForHolderDefault

/-- Source: DL 176/2003 [corpo] art. 52 n.º 1, n.º 2 (vigor 1900-01-01). An instalment is prescribed (and reverts to the managing entity) once five years counted from the day after it was put to payment have run. -/
def prescribed (putToPayment today : Date) : Bool :=
  decide (addYears putToPayment 5 < today)

/-! ## Theorems -/

/-- Bracket is monotone in income. -/
theorem escalao_mono (ias a b : Int) (h : a ≤ b) : escalao ias a ≤ escalao ias b := by
  unfold escalao; repeat' split
  all_goals omega

/-- Bracket 1 or 2 means income up to 1 × 14 IAS (so the study grant of art. 12-B is capped there). -/
theorem bolsa_income_cap (ias income : Int) (hias : 0 ≤ ias) :
    (escalao ias income = 1 ∨ escalao ias income = 2) ↔ income * 100 ≤ 100 * (14 * ias) := by
  unfold escalao; repeat' split
  all_goals omega

/-- Finding that depends on the reading (art. 11 n.º 1 against art. 14 n.º 2): if the limit is 2,5
IAS, no household below it is in the 5th bracket. No defect if that bracket is the one of those
without the right, or if it has no limit. -/
theorem bracket5_never_eligible (ias income : Int) (h : incomeBelowTopLimit ias income = true) :
    escalao ias income ≠ 5 := by
  unfold incomeBelowTopLimit at h
  simp only [decide_eq_true_eq] at h
  unfold escalao; repeat' split
  all_goals (first | omega | (exfalso; omega))

/-- Finding that depends on the same reading: a household at exactly 2,5 IAS is in the 4th bracket
but fails the strict limit. -/
theorem bracket4_at_cap_excluded (ias : Int) (h : 0 < ias) :
    escalao ias (35 * ias) = 4 ∧ incomeBelowTopLimit ias (35 * ias) = false := by
  unfold escalao incomeBelowTopLimit
  constructor
  · repeat' split
    all_goals omega
  · simp only [decide_eq_false_iff_not]; omega

/-- Art. 14 n.º 6: the majoration also covers the majorations, which adds half of them to majorating the base alone. -/
theorem n6_majora_o_conjunto (base maj : Cents) :
    monoparentalTotal base maj 0 = scaled base 150000 + scaled maj 100000 + scaled maj 50000 := by
  unfold monoparentalTotal scaled; omega

/-- A student of higher level has no gap in the allowance before 24. -/
theorem higher_student_no_gap (age : Nat) (h : age < 24) (s : Study) (hs : s.level = some .higher) :
    ageStudyOk age s = true := by
  have : s.enrolledAtLeast .higher = true ∧ s.enrolledAtLeast .secondary = true ∧ s.enrolledAtLeast .basic = true := by
    simp [Study.enrolledAtLeast, hs, Level.rank]
  obtain ⟨h3, h2, h1⟩ := this
  unfold ageStudyOk
  by_cases a : age < 16
  · simp [a]
  by_cases b : age < 18
  · simp [a, h1]; omega
  by_cases c : age < 21
  · simp [a, h2]; omega
  · simp [a, h3]; omega

/-- Art. 31 n.º 2: at exactly 18 completed years the literal reading denies the holder the right to apply. -/
theorem holderMayApply_18 : holderMayApply 18 = false ∧ holderMayApply 19 = true := by decide

/-- Art. 12-B n.º 2: a pupil born 2007-03-10 turns 18 on 2025-03-10, still receives the grant on 2025-08-31 but not on 2025-09-01. -/
theorem bolsa_idade_termo :
    bolsaRight true 1 true ⟨2007, 3, 10⟩ ⟨2025, 8, 31⟩ true = true ∧
    bolsaRight true 1 true ⟨2007, 3, 10⟩ ⟨2025, 9, 1⟩ true = false := by decide

/-- Art. 45: presenting the school proof on 31 December saves every instalment, one day later loses the instalments
from September to the month of presentation. -/
theorem school_proof_cliff :
    instalmentStatus 2024 (some ⟨2024, 12, 31⟩) false (2024 * 12 + 8) = .paid ∧
    instalmentStatus 2024 (some ⟨2025, 1, 1⟩) false (2024 * 12 + 8) = .lost ∧
    instalmentStatus 2024 (some ⟨2025, 1, 1⟩) false (2025 * 12 + 1) = .paid := by decide

/-- Art. 19 n.º 3 against art. 32 n.º 3: judgment final 2020-03-10, application 2020-09-20. Within time under art. 32
(deadline 2020-10-01), but beyond the six months of art. 19 n.º 3 (2020-09-10), so payment starts the month after the
application. -/
theorem art19_n3_window_shorter :
    (⟨2020, 9, 20⟩ : Date) ≤ applicationDeadline (applicationTrigger ⟨2020, 3, 10⟩ none (some ⟨2020, 3, 10⟩)) ∧
    allowanceStartJudicial ⟨2020, 3, 10⟩ ⟨2020, 9, 20⟩ = ⟨2020, 10, 1⟩ := by decide

/-- The two readings of the deadline of art. 32 n.º 1 differ by one day (fact on 2020-03-10: 2020-10-01 vs 2020-09-30). -/
theorem deadline_readings :
    applicationDeadline ⟨2020, 3, 10⟩ = ⟨2020, 10, 1⟩ ∧ lastDayAlt ⟨2020, 3, 10⟩ = ⟨2020, 9, 30⟩ := by decide +kernel

/-- The pre-natal amount is linear in the number of unborn children. -/
theorem prenatal_linear (b m : Cents) (n : Nat) (a h : Bool) :
    prenatalAmount b m n a h = n * prenatalAmount b m 1 a h := by
  unfold prenatalAmount; repeat' split
  all_goals simp [Int.mul_comm]

/-- The funeral grant right is open when the deceased had a death benefit below half of the minimum. -/
theorem funeral_low_benefit (minimum b : Cents) (h : 2 * b < minimum) :
    funeralRight true true (some b) minimum = true := by
  simp [funeralRight, h]

/-- The maximum of the n.º 1 frame equals the minimum of the n.º 2 frame (250 euros): the frames touch, no gap or overlap. -/
theorem fine_frames_touch (d : Declaration) (u : Bool) (lo hi lo' hi' : Cents)
    (h1 : fineFrame d u = some (lo, hi)) (h2 : fineFrame .art36 true = some (lo', hi')) (hd : d ≠ .art36 ∧ d ≠ .art40 ∧ d ≠ .art45A) :
    hi = lo' := by
  cases d <;> simp [fineFrame] at h1 h2 hd <;> (try split at h1) <;> simp_all
  all_goals omega

end Law.Acts.DL_176_2003.P006
