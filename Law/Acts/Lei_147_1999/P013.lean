import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 147/1999 — Lei de proteção de crianças e jovens em perigo (LPCJP), batch 013

## Articles formalized
[decreto] art. 2 (transitional reclassification of pending tutelary cases, n.º 3);
[anexo] art. 3 (legitimacy of intervention, danger situations, child marriage < 18), 5 (age definition of
"criança ou jovem", party to the agreement > 12), 10 (non-opposition ≥ 12), 11 (grounds for judicial
intervention, six-month inaction), 19 (comissão alargada: monthly plenary, ≥ 8 hours/month), 22 (comissão
restrita: fortnightly plenary, 30-day report of irregularity), 23 (president full-time at ≥ 5000 residents),
26 (mandates: 3 years renewable twice / president once), 27 (majority, casting vote, quorum), 32 (annual report
by 31 January, national report by 30 June), 37 (provisional measures ≤ 6 months, review ≤ 3 months),
45 (autonomy support: > 15, mothers < 15), 46 (foster family definition, priority over residential care),
60 (duration of measures in the natural environment: 12 / 18 months, d) up to 25 years), 62 (review at most every
6 months), 63 (cessation: 18 / 21 / 25), 63-A (resumption on request), 68 (communications to the MP,
six months / 18-month aggregate), 76 (15-day period for the MP's request), 79 (territorial competence),
87 (medical examinations, 30-day reports).

Triaged: art. 14, 29 (organisational).

## Modelling choices and readings
* Ages are completed years (`Nat`). Durations of measures are whole months (input); the statute does not
  say how months are counted.
* Art. 76 n.º 4: the request is an act in court, before the judicial process starts, so the end of
  the 15 days passes from a Sunday, a holiday or the judicial holidays (Código Civil, arts. 279 e)
  and 296). The other reading: the judicial holidays do not move the end, because the process is
  urgent (art. 102 n.º 1) or because the application may be filed during them.
* Art. 76 n.º 4: the "15 dias" are kept as 15 days, because the text gives a number. The other
  reading: they are the two weeks of Código Civil, art. 279 d).
* "até aos 25 anos" (art. 5 a), 63 n.º 2, 63-A) is read as "before the 25th birthday" (`age < 25`), which
  matches art. 60 n.º 3 "até que aqueles perfaçam os 25 anos". Art. 5 a) and 63-A do not say whether the
  25-year limb also needs the intervention to have started before 18; we encode the text as written
  (no such condition).
* Art. 60 n.º 3: the 25th birthday is `⟨y+25, m, d⟩` (a 29 February birth is not normalised).
* Decreto art. 2 n.º 3 "idade compreendida entre os 12 e os 16 anos" read as 12 ≤ age < 16 (until the
  16th birthday); the inclusive alternative would only change cases of a minor aged exactly 16.
* Art. 22 n.º 2 "periodicidade quinzenal" read as a gap of at most 15 days between plenary meetings.
* Art. 27 "maioria de votos" read as more yes than no among votes cast; ties go to the president's vote.
  Quorum: president or substitute present and more than half of the members present.
* Art. 32 n.º 6 gives "até 30 de junho" without a year; read as 30 June of the year after the one reported on.
* Art. 46 n.º 2 "há mais de dois anos": strictly more than 24 months of união de facto.
* Judgment calls (adequacy of opposition, "interesse da criança", "situação aconselha", "impossibilidade de
  facto", the MP's assessment, capacity to understand) are Bool inputs.

## Notes (not findings)
* Art. 5 f) makes only a child "com mais de 12 anos" a party to the agreement, while art. 10 n.º 1 requires the
  non-opposition of a child "com idade igual ou superior a 12 anos". A child aged exactly 12 can block the
  commission (`twelve_can_block_but_is_not_party`) without signing; art. 55 n.º 1 c) has the agreement record
  the "declarações ... de não oposição necessárias", so the procedure still works. Noted only.
* Art. 23 n.º 5 counts residents "com idade igual ou inferior a 18 anos", art. 14 n.º 6 "inferior a 18 anos" and
  art. 5 a) "menos de 18 anos": the full-time threshold counts 18-year-olds as well. Different population
  bases, noted only.
* Art. 60 n.º 2 (a single measure a)–d) prorogued to 18 months) meets art. 68 f) (18-month aggregate of
  a)–c), e), f)) exactly at the cap (`max_prorogued_triggers_comm`); measure d) is not counted in art. 68 f).
* Art. 11 g) and art. 68 d) use the same six-month inaction mark; whenever g) is available, the MP has already
  been notified under 68 d) (`judicial_g_implies_comm_d`).

## Findings
* `autonomy_mother_15_gap`: depends on the reading. Art. 45 n.º 1 covers the young person «com idade
  superior a 15 anos», and n.º 2 extends the measure to «mães com idade inferior a 15 anos».
  - the age is counted in completed years, as encoded: a mother aged 15 is under neither number for
    the whole year until her 16th birthday, although mothers aged 14 and 16 are eligible;
  - «superior a 15 anos» holds from the day on which the 15 years are completed: n.º 1 covers her
    and there is no defect. If it holds only from the day after, the gap is the 15th birthday alone.
    No theorem encodes this reading.

## Left out
Art. 2 n.º 1–2, 4–7 of the decreto (immediate application, transfer of pending cases: no decidable rule beyond
n.º 3), art. 14 / 29 (triaged), the content of the activity reports, the list of measures in art. 35 beyond the
letters used here (read from the DB to fix the letters a)–g)).
-/

namespace Law.Acts.Lei_147_1999.P013

open Law

/-! ## Decreto art. 2 — transitional rule -/

/-- Source: Lei 147/1999 [decreto] art. 2 n.º 3 (vigor 1900-01-01). A pending tutelary case is reclassified as a
promotion-and-protection case unless its object is a fact qualified as a crime committed by a minor aged 12 to 16
(read 12 ≤ age < 16). -/
def reclassifiedAsProtection (pending objectIsCrimeFact : Bool) (ageAtFacts : Nat) : Bool :=
  pending && !(objectIsCrimeFact && 12 ≤ ageAtFacts && ageAtFacts < 16)

/-- A crime-qualified fact by an 11-year-old is still reclassified (outside the 12–16 window). -/
theorem crime_by_eleven_reclassified : reclassifiedAsProtection true true 11 = true := by decide

/-! ## Art. 3 — legitimacy and danger -/

/-- The listed danger situations of art. 3 n.º 2 a)–i), plus `other` for the non-exhaustive "designadamente". -/
structure DangerFacts where
  abandoned : Bool
  abused : Bool
  noAdequateCare : Bool
  thirdPartyBondAndParentalNeglect : Bool
  excessiveWork : Bool
  exposedToHarmfulBehaviour : Bool
  selfHarmfulConductUnopposed : Bool
  foreignInCareWithoutResidence : Bool
  childMarriage : Bool
  other : Bool

/-- Source: Lei 147/1999 [anexo] art. 3 n.º 3 (vigor 2025-04-02). Child, early or forced marriage or similar
union: someone under 18 living with another in conditions analogous to spouses, whether or not constrained. -/
def childMarriageLike (age : Nat) (livesAsSpouses : Bool) : Bool :=
  age < 18 && livesAsSpouses

/-- Source: Lei 147/1999 [anexo] art. 3 n.º 2 (vigor 2025-04-02). The child is in danger when, among others, any
listed situation a)–i) holds. -/
def inDanger (f : DangerFacts) : Bool :=
  f.abandoned || f.abused || f.noAdequateCare || f.thirdPartyBondAndParentalNeglect || f.excessiveWork ||
  f.exposedToHarmfulBehaviour || f.selfHarmfulConductUnopposed || f.foreignInCareWithoutResidence ||
  f.childMarriage || f.other

/-- Source: Lei 147/1999 [anexo] art. 3 n.º 1 (vigor 2025-04-02). Intervention is legitimate when the carers
create the danger, or when it comes from third parties or the child and the carers do not adequately oppose it. -/
def interventionLegitimate (carersCauseDanger dangerFromOthersOrChild carersOpposeAdequately : Bool) : Bool :=
  carersCauseDanger || (dangerFromOthersOrChild && !carersOpposeAdequately)

/-- Consent to the union is irrelevant: any under-18 cohabiting as spouses is covered. -/
theorem child_marriage_iff (age : Nat) : childMarriageLike age true = true ↔ age < 18 := by
  simp [childMarriageLike]

/-! ## Art. 5 — definitions -/

/-- Source: Lei 147/1999 [anexo] art. 5 a) (vigor 1900-01-01). "Criança ou jovem": under 18; or under 21 having
requested continuation of an intervention begun before 18; or under 25 while educational or vocational training
processes last. -/
def isChildOrYoung (age : Nat) (requestedContinuation startedBefore18 inEducation : Bool) : Bool :=
  age < 18 || (age < 21 && requestedContinuation && startedBefore18) || (age < 25 && inEducation)

/-- Source: Lei 147/1999 [anexo] art. 5 f) (vigor 1900-01-01). The child is a party to the promotion-and-protection
agreement when "com mais de 12 anos". -/
def childIsPartyToAgreement (age : Nat) : Bool := 12 < age

/-! ## Art. 10 — non-opposition -/

/-- Source: Lei 147/1999 [anexo] art. 10 n.º 1 e 2 (vigor 1900-01-01). The child's opposition bars intervention of
the entities of art. 7 and 8 when aged 12 or more; under 12 it counts according to capacity to understand. -/
def oppositionRelevant (age : Nat) (capacityToUnderstand : Bool) : Bool :=
  12 ≤ age || capacityToUnderstand

/-- Intervention under art. 10 may proceed unless there is a relevant opposition. -/
def nonOppositionSatisfied (age : Nat) (opposes capacityToUnderstand : Bool) : Bool :=
  !(opposes && oppositionRelevant age capacityToUnderstand)

theorem twelve_can_block_but_is_not_party :
    nonOppositionSatisfied 12 true false = false ∧ childIsPartyToAgreement 12 = false := by decide

/-! ## Art. 11 — judicial intervention -/

/-- Grounds of art. 11 n.º 1; `monthsSinceKnowledge` feeds g). -/
structure JudicialFacts where
  noCommissionOrNoCompetence : Bool        -- a)
  consentGiverAccusedSexualCrime : Bool    -- b)
  consentRefusedOrAgreementBreached : Bool -- c)
  noAgreementDangerPersists : Bool         -- d)
  childOpposesArt10 : Bool                 -- e)
  meansUnavailable : Bool                  -- f)
  monthsSinceKnowledge : Nat               -- g)
  decisionTaken : Bool                     -- g)
  carersRequestCourt : Bool                -- g)
  mpFindsDecisionIllegal : Bool            -- h)
  caseJoinedToCourtCase : Bool             -- i)
  urgentProcedureArt91 : Bool              -- j)
  mpJudgesCommissionInadequate : Bool      -- n.º 2

/-- Source: Lei 147/1999 [anexo] art. 11 n.º 1 g) (vigor 2015-10-01). Six months after the commission learned of
the situation without any decision, and the carers ask for the court. -/
def groundG (f : JudicialFacts) : Bool :=
  6 ≤ f.monthsSinceKnowledge && !f.decisionTaken && f.carersRequestCourt

/-- Source: Lei 147/1999 [anexo] art. 11 n.º 1 e 2 (vigor 2015-10-01). Judicial intervention takes place on any
ground a)–j) of n.º 1, or on the MP's reasoned view under n.º 2. -/
def judicialIntervention (f : JudicialFacts) : Bool :=
  f.noCommissionOrNoCompetence || f.consentGiverAccusedSexualCrime || f.consentRefusedOrAgreementBreached ||
  f.noAgreementDangerPersists || f.childOpposesArt10 || f.meansUnavailable || groundG f ||
  f.mpFindsDecisionIllegal || f.caseJoinedToCourtCase || f.urgentProcedureArt91 || f.mpJudgesCommissionInadequate

/-! ## Art. 19 / 22 / 23 — functioning of the commissions -/

/-- Source: Lei 147/1999 [anexo] art. 19 n.º 2 e 3 (vigor 2015-10-01). The comissão alargada plenary meets at
least monthly, and each commissioner is assigned at least 8 hours a month within normal working time. -/
def alargadaCompliant (plenaryMeetingsInMonth : Nat) (commissionerHoursInMonth : List Nat) : Bool :=
  1 ≤ plenaryMeetingsInMonth && commissionerHoursInMonth.all (8 ≤ ·)

/-- Source: Lei 147/1999 [anexo] art. 22 n.º 2 (vigor 2015-10-01). The comissão restrita plenary meets at least
fortnightly: no gap between consecutive meetings above 15 days. -/
def restritaPlenaryCompliant (gapsInDays : List Nat) : Bool := gapsInDays.all (· ≤ 15)

/-- Source: Lei 147/1999 [anexo] art. 22 n.º 5 (vigor 2015-10-01). The president reports a failure to meet the
assignment times to the MP and the Comissão Nacional within 30 days of its verification. -/
def irregularityReportedInTime (verified reported : Date) : Bool :=
  decide (verified ≤ reported) && decide (reported ≤ verified.addDays 30)

/-- Source: Lei 147/1999 [anexo] art. 23 n.º 5 (vigor 2015-10-01). The president serves full time when the area's
resident population aged 18 or less is at least 5000. -/
def presidentFullTime (residentsAged18OrLess : Nat) : Bool := 5000 ≤ residentsAged18OrLess

/-! ## Art. 26 — mandates -/

/-- Source: Lei 147/1999 [anexo] art. 26 n.º 1 e 2 (vigor 1900-01-01). Members serve 3-year terms renewable twice;
longer service only exceptionally, with agreement of commissioner and entity (where applicable) and the
Comissão Nacional's favourable opinion. -/
def memberTenureAllowed (terms : Nat) (agreement favourableOpinion : Bool) : Bool :=
  terms ≤ 3 || (agreement && favourableOpinion)

/-- Source: Lei 147/1999 [anexo] art. 26 n.º 3 (vigor 1900-01-01). The president is elected for 3 years,
renewable once. -/
def presidentTermsAllowed (terms : Nat) : Bool := terms ≤ 2

def termYears : Nat := 3

/-- Ordinary ceilings: 9 years as member, 6 as president. -/
theorem tenure_ceilings :
    (∀ t, memberTenureAllowed t false false = true → t * termYears ≤ 9) ∧
    (∀ t, presidentTermsAllowed t = true → t * termYears ≤ 6) := by
  refine ⟨fun t h => ?_, fun t h => ?_⟩ <;> simp [memberTenureAllowed, presidentTermsAllowed, termYears] at * <;>
    omega

/-! ## Art. 27 — deliberations -/

/-- Source: Lei 147/1999 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Quorum: president or substitute present, and a
majority of the commission's members present. -/
def quorum (presidentOrSubstitutePresent : Bool) (present members : Nat) : Bool :=
  presidentOrSubstitutePresent && decide (members < 2 * present)

/-- Source: Lei 147/1999 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Majority of votes, the president having the
casting vote. -/
def adopted (yes no : Nat) (presidentVotesYes : Bool) : Bool :=
  decide (no < yes) || (yes == no && presidentVotesYes)

/-- The casting vote matters only on a tie. -/
theorem casting_vote_only_on_tie (yes no : Nat) (h : yes ≠ no) :
    adopted yes no true = adopted yes no false := by
  simp [adopted, h]

/-! ## Art. 32 — reports -/

/-- Source: Lei 147/1999 [anexo] art. 32 n.º 2 e 3 (vigor 2015-10-01). The annual activity report (including the
first year of activity) is sent by 31 January of the following year. -/
def activityReportDeadline (year : Nat) : Date := ⟨year + 1, 1, 31⟩

/-- Source: Lei 147/1999 [anexo] art. 32 n.º 6 (vigor 2015-10-01). The Comissão Nacional sends the annual
evaluation report to the Assembleia da República by 30 June (read: of the following year). -/
def nationalReportDeadline (year : Nat) : Date := ⟨year + 1, 6, 30⟩

theorem national_after_local (y : Nat) : activityReportDeadline y < nationalReportDeadline y := by
  show (activityReportDeadline y).key < (nationalReportDeadline y).key
  simp only [activityReportDeadline, nationalReportDeadline, Date.key]
  omega

/-! ## Measures (art. 35 letters, read from the DB) -/

/-- Measures of art. 35 n.º 1 a)–g). -/
inductive Measure
  | parents | otherRelative | trustedPerson | autonomy | fosterFamily | residential | adoptionPlacement
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 37 n.º 1 e 2 (vigor 2015-10-01). Court and commissions may apply measures
a)–f) of art. 35 n.º 1 provisionally (not g)). -/
def provisionalAllowed (m : Measure) : Bool := m != .adoptionPlacement

/-- Source: Lei 147/1999 [anexo] art. 37 n.º 3 (vigor 2015-10-01). Provisional measures last at most 6 months and
must be reviewed within at most 3 months. -/
def provisionalValid (durationMonths firstReviewMonths : Nat) : Bool :=
  durationMonths ≤ 6 && firstReviewMonths ≤ 3

/-! ## Art. 45 — autonomy support -/

/-- Source: Lei 147/1999 [anexo] art. 45 n.º 1 e 2 (vigor 1900-01-01). Autonomy support is for the young person
over 15; it may also go to mothers under 15 when the situation advises it. -/
def autonomyEligible (age : Nat) (isMother situationAdvises : Bool) : Bool :=
  15 < age || (isMother && age < 15 && situationAdvises)

/-- Finding that depends on the reading: with the age in completed years, a mother aged 15 is
excluded, while mothers aged 14 and 16 are eligible. No defect if «superior a 15 anos» holds from
the day on which the 15 years are completed. -/
theorem autonomy_mother_15_gap :
    autonomyEligible 15 true true = false ∧ autonomyEligible 14 true true = true ∧
    autonomyEligible 16 true true = true := by decide

/-- In completed years, the gap is exactly age 15. -/
theorem autonomy_gap_only_15 (age : Nat) :
    (autonomyEligible age true true = false) ↔ age = 15 := by
  simp [autonomyEligible]; omega

/-! ## Art. 46 — foster care -/

/-- Source: Lei 147/1999 [anexo] art. 46 n.º 2 (vigor 1900-01-01). A family: two spouses, two persons in união de
facto for more than two years, or relatives living in comunhão de mesa e habitação. -/
def isFamily (married : Bool) (unionMonths : Nat) (relativesSharingHousehold : Bool) : Bool :=
  married || 24 < unionMonths || relativesSharingHousehold

/-- Source: Lei 147/1999 [anexo] art. 46 n.º 4 e 5 (vigor 1900-01-01). Foster family care has priority over
residential care, save the child's exceptional situation or factual impossibility; residential care then needs
reasons. -/
def placementChoice (exceptionalSituation factualImpossibility : Bool) : Measure :=
  if exceptionalSituation || factualImpossibility then .residential else .fosterFamily

/-! ## Art. 60 — duration of measures in the natural environment -/

/-- Measures a)–d), executed in the natural environment (art. 35 n.º 3). -/
def naturalEnvironment : Measure → Bool
  | .parents | .otherRelative | .trustedPerson | .autonomy => true
  | _ => false

def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: Lei 147/1999 [anexo] art. 60 n.º 2 e 3 (vigor 1900-01-01). Each measure a)–d) lasts at most one year,
prorogable to 18 months if the child's interest so advises and consents/agreements are kept; d) may exceptionally
be prorogued until the 25th birthday. -/
def durationAllowed (m : Measure) (months : Nat) (interestAdvises consentsKept : Bool)
    (superiorInterestImposes : Bool) (birth endDate : Date) : Bool :=
  naturalEnvironment m &&
    (months ≤ 12 || (months ≤ 18 && interestAdvises && consentsKept) ||
     (m == .autonomy && superiorInterestImposes && decide (endDate ≤ addYears birth 25)))

/-! ## Art. 62 — review -/

/-- Source: Lei 147/1999 [anexo] art. 62 n.º 1 (vigor 2015-10-01), with art. 37 n.º 3 (vigor 2015-10-01).
Maximum months until the next mandatory review: the term fixed in the agreement or decision, never above 6 months
(3 for provisional measures). -/
def maxMonthsToReview (fixedTermMonths : Nat) (provisional : Bool) : Nat :=
  min fixedTermMonths (if provisional then 3 else 6)

/-- Source: Lei 147/1999 [anexo] art. 62 n.º 5 (vigor 2015-10-01). Cessation is decided whenever continuation is
unnecessary. -/
def reviewMustCease (continuationUnnecessary : Bool) : Bool := continuationUnnecessary

theorem review_at_most_six (t : Nat) (p : Bool) : maxMonthsToReview t p ≤ 6 := by
  cases p <;> simp [maxMonthsToReview] <;> omega

/-! ## Art. 63 / 63-A — cessation and resumption -/

structure CessationFacts where
  termElapsed : Bool          -- a)
  reviewEnds : Bool           -- b)
  adoptionDecreed : Bool      -- c)
  age : Nat                   -- d)
  requestedContinuation : Bool
  civilDecisionRemovesDanger : Bool -- e)
  measure : Measure
  inEducation : Bool          -- n.º 2
  renewedRequest : Bool       -- n.º 2

/-- Source: Lei 147/1999 [anexo] art. 63 n.º 1 d) e n.º 2 (vigor 1900-01-01). The age limb: the measure ends at
majority, or at 21 when continuation was requested; autonomy-support and placement measures may be kept until 25
while education or training lasts and the young person renews the request. -/
def ageCessation (f : CessationFacts) : Bool :=
  let keptTo25 := (f.measure == .autonomy || f.measure == .fosterFamily || f.measure == .residential) &&
    f.inEducation && f.renewedRequest && f.age < 25
  let base := (18 ≤ f.age && !f.requestedContinuation) || 21 ≤ f.age
  base && !keptTo25

/-- Source: Lei 147/1999 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Grounds for cessation a)–e). -/
def measureCeases (f : CessationFacts) : Bool :=
  f.termElapsed || f.reviewEnds || f.adoptionDecreed || ageCessation f || f.civilDecisionRemovesDanger

/-- Whenever the age limb of art. 63 keeps a measure alive, the person is a "criança ou jovem" under art. 5 a)
(taking the intervention as begun before 18). -/
theorem kept_measure_is_child (f : CessationFacts) (h : ageCessation f = false) :
    isChildOrYoung f.age f.requestedContinuation true f.inEducation = true := by
  cases f with
  | mk te re ad age rc cd m ie rr =>
    cases rc <;> cases ie <;> cases rr <;> cases m <;>
      simp [ageCessation, isChildOrYoung] at * <;> omega

/-- Source: Lei 147/1999 [anexo] art. 63-A n.º 1 (vigor 1900-01-01). A child in residential or foster care whose
measures ceased by own will may ask for their reversal: up to 21 if the intervention began before 18, up to 25
while education or training lasts. -/
def canRequestResumption (inCareMeasure ceasedByOwnWill : Bool) (age : Nat) (startedBefore18 inEducation : Bool) :
    Bool :=
  inCareMeasure && ceasedByOwnWill && ((age < 21 && startedBefore18) || (age < 25 && inEducation))

/-! ## Art. 68 — communications to the MP -/

/-- Measures counted in the 18-month aggregate of art. 68 f): a)–c), e), f). -/
def countsForAggregate : Measure → Bool
  | .parents | .otherRelative | .trustedPerson | .fosterFamily | .residential => true
  | _ => false

def aggregateMonths (history : List (Measure × Nat)) : Nat :=
  (history.filter (fun p => countsForAggregate p.1)).foldr (fun p acc => p.2 + acc) 0

/-- Source: Lei 147/1999 [anexo] art. 68 a), d), e) e f) (vigor 2015-10-01). The commission must notify the MP of:
unavailable means for diagnosis (a), no decision six months after knowledge (d), a measure separating the child
from the carers (e), or measures a)–c), e), f) totalling 18 months (f). -/
def mustNotifyMP (meansUnavailable : Bool) (monthsSinceKnowledge : Nat) (decided separationMeasure : Bool)
    (history : List (Measure × Nat)) : Bool :=
  meansUnavailable || (6 ≤ monthsSinceKnowledge && !decided) || separationMeasure || 18 ≤ aggregateMonths history

theorem judicial_g_implies_comm_d (f : JudicialFacts) (h : groundG f = true) (a : Bool) (s : Bool)
    (hist : List (Measure × Nat)) : mustNotifyMP a f.monthsSinceKnowledge f.decisionTaken s hist = true := by
  simp only [groundG, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
  obtain ⟨⟨h6, hd⟩, _⟩ := h
  simp [mustNotifyMP, hd, h6]

/-- A single measure a) prorogued to the art. 60 cap of 18 months triggers the art. 68 f) communication. -/
theorem max_prorogued_triggers_comm (b e : Date) :
    durationAllowed .parents 18 true true false b e = true ∧
    mustNotifyMP false 0 true false [(.parents, 18)] = true := by
  simp [durationAllowed, naturalEnvironment, mustNotifyMP, aggregateMonths, countsForAggregate]

/-! ## Art. 76 — MP's request for judicial review -/

/-- Source: Lei 147/1999 [anexo] art. 76 n.º 1 e 4 (vigor 1900-01-01). The MP files the request (when it finds the
measures illegal or inadequate) within 15 days of receiving the commission's decision. -/
def mpRequestTimely (received filed : Date) : Bool :=
  decide (received ≤ filed) && Prazos.ateFimEmJuizo (received.addDays 15) filed

/-- The 15 days end on 22 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (mpRequestTimely ⟨2025, 7, 7⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 79 — territorial competence -/

/-- Where the competent commission or court sits. -/
inductive Place
  | residenceAtStart | placeFound | newResidence
  deriving DecidableEq, Repr

/-- Source: Lei 147/1999 [anexo] art. 79 n.º 1, 2, 4, 5 e 7 (vigor 2015-10-01). Competence lies with the area of
residence when the communication is received or the case filed; if unknown, where the child is found; after a
non-provisional measure, a change of residence for more than three months moves the case (care placement does not
change residence); other later changes are irrelevant. -/
def competentPlace (residenceKnown measureApplied provisional : Bool) (monthsAtNewResidence : Nat)
    (moveIsCarePlacement : Bool) : Place :=
  if measureApplied && !provisional && 3 < monthsAtNewResidence && !moveIsCarePlacement then .newResidence
  else if residenceKnown then .residenceAtStart else .placeFound

/-- A provisional measure never moves the case, however long the stay elsewhere. -/
theorem provisional_never_moves (k n : Bool) (m : Nat) (c : Bool) :
    competentPlace k n true m c ≠ .newResidence := by
  cases k <;> cases n <;> cases c <;> simp [competentPlace]

/-! ## Art. 87 — examinations -/

/-- Source: Lei 147/1999 [anexo] art. 87 n.º 1 (vigor 2015-10-01). Examinations that may offend modesty are ordered
only when indispensable and in the child's interest, in the presence of a parent or trusted person unless the
examinee does not want it or their interest requires otherwise. -/
def intimateExamOrderable (indispensable interestRequires : Bool) : Bool := indispensable && interestRequires

def companionRequired (examineeRefuses interestRequiresAbsence : Bool) : Bool :=
  !(examineeRefuses || interestRequiresAbsence)

/-- Source: Lei 147/1999 [anexo] art. 87 n.º 4 (vigor 2015-10-01). Examination reports are due within 30 days at
most, unless the nature of the exam requires another period. -/
def examReportTimely (ordered delivered : Date) (otherPeriodByNature : Option Nat) : Bool :=
  decide (delivered ≤ ordered.addDays (otherPeriodByNature.getD 30))

end Law.Acts.Lei_147_1999.P013
