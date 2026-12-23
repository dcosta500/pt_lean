import Law.Common
import Law.Prazos.Counting

/-!
# Lei 3/2004 (Lei-quadro dos institutos públicos), arts. 20, 22, 25, 27, 28, 32, 44

## Articles formalized
* 20 (conselho directivo: mandate): five-year mandate renewable once (n.º 1), five-year bar on a new appointment
  to the same post (n.º 3), the grounds of cessation and their exceptions (n.º 4), the request to leave with 60 days'
  notice and tacit approval after 30 days (n.º 4 f), the indemnity on cessation for extinction/reorganisation or
  new orientation (n.º 5), its reduction to the difference with the pay of the place of origin (n.º 6), dissolution
  (n.º 9-10), holdover and renunciation with three months' notice (n.º 11), refund on re-employment (n.º 12).
* 22 (conselho directivo: functioning): weekly ordinary meeting, extraordinary meeting on the president's initiative
  or at the request of a majority, no abstentions, minutes signed by every member present.
* 25 (statute of members): pay grade by role (president: direcção superior 1.º grau; vice-president/vogais: 2.º grau).
* 27 (fiscal único): eligibility (CMVM-registered auditor, or ROC/SROC when that is not adequate), joint designation,
  five-year mandate renewable once, holdover.
* 28 (fiscal único: powers): 15-day deadline for opinions, five-year incompatibility before and after the functions.
* 32 (conselho consultivo): at least two ordinary meetings a year; extraordinary meeting on the president's
  initiative, at the conselho directivo's request or at the request of one third of the members.
* 44 (website): mandatory contents, plans/reports and budgets/accounts of the last three years.

## Modelling choices and readings
* Money is in integer cents (typed `Int` so that `omega` sees it).
* Judgment facts ("motivo justificado", "quando tal não se mostrar adequado", suspension/accumulation allowed under
  the Estatuto do Pessoal Dirigente, the grounds of EPD art. 16 n.º 7 / 17 n.º 6, which this file does not encode)
  are `Bool` inputs.
* Day periods (n.º 4 f of art. 20, n.º 2 of art. 28) are counted as consecutive days, the day of entry/receipt not
  counted; no general counting rule from another act is applied. "Três meses" and "cinco anos" are calendar
  months/years (`addMonths`, day clamped to month end).
* 20 n.º 3 read literally ("não podem ser providos nos mesmos cargos ... antes de decorridos cinco anos") would also
  bar the renewal allowed by n.º 1; `literal_n3_blocks_renewal`. We read n.º 3 as applying to a new appointment
  after the member has left, renewal being governed by n.º 1 (`mayBeAppointed`).
* 20 n.º 5: "necessidade de imprimir nova orientação à gestão" is not a cessation ground in n.º 4; it is the
  dissolution ground n.º 9 g), which ends every mandate (n.º 10). So dissolution on grounds a)-f) of n.º 9 gives no
  indemnity; `dissolution_other_grounds_no_indemnity`.
* 20 n.º 5-6: the indemnity is the monthly base pay times the months to the end of the mandate, capped at 12 months
  (no rule on 13th/14th-month payments is stated, so monthly pay only). n.º 6 is read per month: the indemnity is
  reduced to (CD base pay − base pay of the place of origin) per month, floored at 0; with no place of origin there
  is nothing to deduct.
* 20 n.º 12: the refund is the monthly indemnity times (months indemnified − months until the new designation).
* 20 n.º 4 f vs n.º 11: the request needs 60 days' notice, the renunciation during holdover three months.
  `request_notice_shorter_than_renunciation` exhibits a date satisfying the first and not the second; since n.º 11
  governs the holdover after cessation, this is a note, not a finding.
* 44 "dos últimos três anos": the three years before the current one.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Left out
* 20 n.º 9 a)-g) list the reasons only "nomeadamente": the dissolution is a `Bool` (`motivoJustificado`).
* 25 n.º 1 and 4 (subsidiary EPD; DL 148/2000 and DL 34/2008), 27 n.º 4-5 (pay fixed by despacho), 28 n.º 1 and 3
  (list of powers and rights), 32 n.º 2-3 (guests, sections): no decidable rule.
* Art. 48 (institutes with special regime) is triaged.
-/

namespace Law.Acts.Lei_3_2004.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Article 20: mandate of the conselho directivo -/

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 1 (vigor 2012-01-18). Mandate length in years. -/
def cdMandateYears : Nat := 5

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 1 (vigor 2012-01-18). A mandate may be renewed "uma vez por igual
período": renewal is possible only after the first consecutive term. -/
def mayRenew (consecutiveTerms : Nat) : Bool := consecutiveTerms == 1

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 3 (vigor 2012-01-18). Bar on (re)appointment to the same post in the
same institute before five years have passed since the member left it (`leftOn = none`: never held the post). -/
def mayBeAppointed (leftOn : Option Date) (appointmentDate : Date) : Bool :=
  match leftOn with
  | none => true
  | some d => decide (addYears d 5 ≤ appointmentDate)

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 1 e 3 (vigor 2012-01-18). Longest unbroken tenure in years: one mandate
plus one renewal. -/
def maxContinuousTenureYears : Nat := cdMandateYears * 2

theorem renewal_bounds_tenure (n : Nat) (h : mayRenew n = true) :
    (n + 1) * cdMandateYears ≤ maxContinuousTenureYears := by
  simp [mayRenew] at h; subst h; decide

/-- n.º 3 read literally, applied also to the renewal on the last day of the first mandate, forbids it. -/
theorem literal_n3_blocks_renewal :
    mayBeAppointed (some ⟨2025, 1, 1⟩) ⟨2025, 1, 1⟩ = false ∧ mayRenew 1 = true := by decide

/-- Facts relevant to the cessation of a member's mandate. -/
structure CessationFacts where
  termEnded : Bool
  /-- took office in and started exercising another post or function -/
  tookOtherPost : Bool
  /-- suspension applies, or accumulation is allowed under EPD art. 16 -/
  suspensionOrAccumulation : Bool
  instituteExtinctOrReorganised : Bool
  /-- mandate expressly kept in the directing bodies of the successor -/
  mandateExpresslyKept : Bool
  /-- one of the cases of EPD art. 16 n.º 7 or art. 17 n.º 6 -/
  epdGround : Bool
  /-- a disciplinary procedure concluded with a sanction -/
  disciplinarySanction : Bool
  /-- request to leave granted (expressly or tacitly, see `requestDeemedGranted`) -/
  requestGranted : Bool
  /-- supervening failure to prove adequate capacity -/
  capacityNotProven : Bool
  /-- the whole board was dissolved (n.º 9-10) -/
  boardDissolved : Bool
  deriving Repr

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 4 e 10 (vigor 2012-01-18). Whether the mandate ceases: grounds a)-g)
with the exceptions in b) and c), plus dissolution of the board (n.º 10). -/
def mandateCeases (f : CessationFacts) : Bool :=
  f.termEnded
  || (f.tookOtherPost && !f.suspensionOrAccumulation)
  || (f.instituteExtinctOrReorganised && !f.mandateExpresslyKept)
  || f.epdGround
  || f.disciplinarySanction
  || f.requestGranted
  || f.capacityNotProven
  || f.boardDissolved

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 4 f) (vigor 2012-01-18). The request to leave must be filed at least
60 days before the intended date. -/
def requestNoticeOk (filed intended : Date) : Bool := decide (filed.addDays 60 ≤ intended)

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 4 f) (vigor 2012-01-18). The request is deemed granted once 30 days from
its entry have run (`today` after the 30th day) without a refusal dispatched within those 30 days. -/
def requestDeemedGranted (filed today : Date) (refusedOn : Option Date) : Bool :=
  let deadline := filed.addDays 30
  let refusedInTime := match refusedOn with
    | none => false
    | some r => decide (r ≤ deadline)
  decide (deadline < today) && !refusedInTime

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 9 e 10 (vigor 2012-01-18). Dissolution by reasoned despacho of the
supervising minister for a justified reason; it ends every member's mandate. -/
def dissolutionValid (reasonedDespacho motivoJustificado : Bool) : Bool := reasonedDespacho && motivoJustificado

/-- Ground on which a mandate ended, as relevant for the indemnity of n.º 5. -/
inductive EndGround
  | extinctionOrReorganisation
  /-- dissolution under n.º 9 g) -/
  | newOrientation
  /-- dissolution under n.º 9 a)-f) or another reason -/
  | otherDissolution
  | other
  deriving DecidableEq, Repr

/-- Facts for the indemnity of art. 20 n.º 5-6. -/
structure IndemnityFacts where
  ground : EndGround
  consecutiveMonthsServed : Nat
  /-- immediately followed by director functions of the same or higher level, or another public post with equal or
  higher pay level -/
  immediatelyReemployed : Bool
  monthsToEndOfMandate : Nat
  /-- monthly base pay (or equivalent) as member of the conselho directivo -/
  cdBasePay : Int
  /-- monthly base pay of the place of origin at cessation, if any -/
  originBasePay : Option Int
  deriving Repr

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 5 (vigor 2012-01-18). The indemnity is due only for extinction,
reorganisation or new orientation, after at least 12 consecutive months, and when no equivalent functions follow
immediately. -/
def indemnityDue (f : IndemnityFacts) : Bool :=
  (f.ground == .extinctionOrReorganisation || f.ground == .newOrientation)
  && decide (12 ≤ f.consecutiveMonthsServed) && !f.immediatelyReemployed

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 5 (vigor 2012-01-18). Months indemnified: those to the end of the
mandate, at most 12. -/
def indemnifiedMonths (f : IndemnityFacts) : Nat := min f.monthsToEndOfMandate 12

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 6 (vigor 2012-01-18). Monthly amount: the CD base pay reduced to the
difference with the base pay of the place of origin (floored at 0). -/
def monthlyIndemnity (f : IndemnityFacts) : Int :=
  match f.originBasePay with
  | none => f.cdBasePay
  | some o => if o ≤ f.cdBasePay then f.cdBasePay - o else 0

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 5 e 6 (vigor 2012-01-18). Total indemnity. -/
def indemnity (f : IndemnityFacts) : Int :=
  if indemnityDue f then monthlyIndemnity f * (indemnifiedMonths f : Int) else 0

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 12 (vigor 2012-01-18). Refund owed when the member takes up functions
of n.º 5 within the indemnified period: the indemnity for the months between the new designation and the end of
that period. -/
def refund (f : IndemnityFacts) (monthsUntilNewDesignation : Nat) : Int :=
  if indemnityDue f && decide (monthsUntilNewDesignation < indemnifiedMonths f) then
    monthlyIndemnity f * ((indemnifiedMonths f - monthsUntilNewDesignation : Nat) : Int)
  else 0

theorem monthlyIndemnity_nonneg (f : IndemnityFacts) (h : 0 ≤ f.cdBasePay) : 0 ≤ monthlyIndemnity f := by
  unfold monthlyIndemnity
  split
  · exact h
  · split <;> omega

/-- The indemnity never exceeds 12 months of CD base pay. -/
theorem indemnity_le_twelve_months (f : IndemnityFacts) (h : 0 ≤ f.cdBasePay)
    (ho : ∀ o, f.originBasePay = some o → 0 ≤ o) : indemnity f ≤ 12 * f.cdBasePay := by
  unfold indemnity
  split
  · have hm : indemnifiedMonths f ≤ 12 := Nat.min_le_right _ _
    have hmi : 0 ≤ monthlyIndemnity f := monthlyIndemnity_nonneg f h
    have hle : monthlyIndemnity f ≤ f.cdBasePay := by
      unfold monthlyIndemnity
      cases hc : f.originBasePay with
      | none => simp
      | some o => have := ho o hc; simp only; split <;> omega
    have hm' : (indemnifiedMonths f : Int) ≤ 12 := by omega
    have h1 : monthlyIndemnity f * (indemnifiedMonths f : Int) ≤ monthlyIndemnity f * 12 :=
      Int.mul_le_mul_of_nonneg_left hm' hmi
    have h12 : (0 : Int) ≤ 12 := by decide
    have h2 : monthlyIndemnity f * 12 ≤ f.cdBasePay * 12 := Int.mul_le_mul_of_nonneg_right hle h12
    have h3 : f.cdBasePay * 12 = 12 * f.cdBasePay := Int.mul_comm _ _
    omega
  · have h0 : (0 : Int) ≤ 12 * f.cdBasePay := Int.mul_nonneg (by decide) h
    exact h0

/-- Cliff at 12 months: with 11 consecutive months nothing is due; with 12, up to 12 months of pay. -/
theorem twelve_month_cliff (f : IndemnityFacts) (hg : f.ground = .extinctionOrReorganisation)
    (hr : f.immediatelyReemployed = false) :
    indemnity { f with consecutiveMonthsServed := 11 } = 0 ∧
    indemnity { f with consecutiveMonthsServed := 12 } = monthlyIndemnity f * (indemnifiedMonths f : Int) := by
  simp [indemnity, indemnityDue, hg, hr, monthlyIndemnity, indemnifiedMonths]

/-- Dissolution on grounds other than n.º 9 g) ends the mandate (n.º 10) but gives no indemnity (n.º 5). -/
theorem dissolution_other_grounds_no_indemnity (f : IndemnityFacts) (h : f.ground = .otherDissolution) :
    indemnity f = 0 := by
  simp [indemnity, indemnityDue, h]

/-- When the place of origin pays at least as much as the CD post, the reduction of n.º 6 removes the whole indemnity. -/
theorem origin_pay_at_least_cd_pay_zero (f : IndemnityFacts) (o : Int) (ho : f.originBasePay = some o)
    (hge : f.cdBasePay ≤ o) : indemnity f = 0 := by
  have : monthlyIndemnity f = 0 := by
    simp only [monthlyIndemnity, ho]; split <;> omega
  simp [indemnity, this]

/-- The refund of n.º 12 never exceeds the indemnity received. -/
theorem refund_le_indemnity (f : IndemnityFacts) (k : Nat) (h : 0 ≤ f.cdBasePay) :
    refund f k ≤ indemnity f := by
  have hmi := monthlyIndemnity_nonneg f h
  unfold refund indemnity
  by_cases hd : indemnityDue f = true
  · simp only [hd, Bool.true_and, if_true]
    split
    · have : ((indemnifiedMonths f - k : Nat) : Int) ≤ (indemnifiedMonths f : Int) := by omega
      exact Int.mul_le_mul_of_nonneg_left this hmi
    · exact Int.mul_nonneg hmi (by omega)
  · simp [hd]

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 11 (vigor 2012-01-18); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. During the holdover after cessation a member may renounce with at
least three months' notice of the date on which he proposes to stop. -/
def renunciationNoticeOk (notified proposedStop : Date) : Bool :=
  decide (notified ≤ mesesAntes proposedStop 3)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : renunciationNoticeOk ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Lei 3/2004 [corpo] art. 20 n.º 11 (vigor 2012-01-18). After cessation the member stays in office until
actually replaced, unless he has renounced with due notice and the proposed date has arrived. -/
def stillInOffice (replaced : Bool) (renunciation : Option (Date × Date)) (today : Date) : Bool :=
  !replaced && match renunciation with
    | none => true
    | some (n, s) => !(renunciationNoticeOk n s && decide (s ≤ today))

/-- A request filed with 60 days' notice (n.º 4 f) does not meet the three months of n.º 11. -/
theorem request_notice_shorter_than_renunciation :
    requestNoticeOk ⟨2025, 1, 2⟩ ⟨2025, 3, 3⟩ = true ∧
    renunciationNoticeOk ⟨2025, 1, 2⟩ ⟨2025, 3, 3⟩ = false := by decide

/-! ## Article 22: functioning of the conselho directivo -/

/-- Source: Lei 3/2004 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Ordinary meetings: once a week. -/
def cdOrdinaryMeetingsPerWeek : Nat := 1

/-- Source: Lei 3/2004 [corpo] art. 22 n.º 1 (vigor 1900-01-01). An extraordinary meeting is convened by the
president on his own initiative or at the request of a majority of the members. -/
def cdExtraordinaryConvened (presidentInitiative : Bool) (requesting members : Nat) : Bool :=
  presidentInitiative || decide (members < 2 * requesting)

/-- Source: Lei 3/2004 [corpo] art. 22 n.º 2 (vigor 1900-01-01). No abstentions: every ballot is for or against
(a declaration of vote may be attached). -/
inductive Ballot | favor | contra
  deriving DecidableEq, Repr

/-- Source: Lei 3/2004 [corpo] art. 22 n.º 2 (vigor 1900-01-01). A vote is regular only if every member present
casts a ballot. -/
def voteRegular (present : Nat) (ballots : List Ballot) : Bool := ballots.length == present

/-- Source: Lei 3/2004 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Minutes are approved and signed by all members
present (dissenters may add declarations of vote). -/
def minutesValid (present signed : Nat) : Bool := signed == present

/-! ## Article 25: pay of the members -/

inductive CDRole | president | vicePresident | vogal
  deriving DecidableEq, Repr

/-- Source: Lei 3/2004 [corpo] art. 25 n.º 2 e 3 (vigor 1900-01-01). Pay grade of direcção superior applicable to
each role. -/
def payGrade : CDRole → Nat
  | .president => 1
  | .vicePresident => 2
  | .vogal => 2

/-! ## Article 27: fiscal único -/

/-- Source: Lei 3/2004 [corpo] art. 27 n.º 1 (vigor 2012-06-21). Eligibility: a CMVM-registered auditor, or, when
that is not adequate, a ROC or SROC on the Ordem's list. -/
def fiscalEligible (cmvmAuditor rocListed cmvmNotAdequate : Bool) : Bool :=
  cmvmAuditor || (cmvmNotAdequate && rocListed)

/-- Source: Lei 3/2004 [corpo] art. 27 n.º 1 e 2 (vigor 2012-06-21). Designation and renewal are by joint despacho
of the finance minister and the supervising minister. -/
def fiscalDespachoValid (financeSigned tutelaSigned : Bool) : Bool := financeSigned && tutelaSigned

/-- Source: Lei 3/2004 [corpo] art. 27 n.º 2 (vigor 2012-06-21). Five-year mandate, renewable once. -/
def fiscalMandateYears : Nat := 5

/-- Source: Lei 3/2004 [corpo] art. 27 n.º 2 (vigor 2012-06-21). Renewal "uma única vez". -/
def fiscalMayRenew (consecutiveTerms : Nat) (financeSigned tutelaSigned : Bool) : Bool :=
  consecutiveTerms == 1 && fiscalDespachoValid financeSigned tutelaSigned

/-- Source: Lei 3/2004 [corpo] art. 27 n.º 3 (vigor 2012-06-21). After cessation the fiscal único stays until
actually replaced or until the ministerial declaration of cessation of functions. -/
def fiscalStillInOffice (replaced ministerialDeclaration : Bool) : Bool := !replaced && !ministerialDeclaration

/-! ## Article 28: fiscal único, deadlines and incompatibility -/

/-- Source: Lei 3/2004 [corpo] art. 28 n.º 2 (vigor 2012-01-18). Last day for an opinion: 15 days from receipt of
the documents. -/
def opinionDeadline (received : Date) : Date := received.addDays 15

/-- Source: Lei 3/2004 [corpo] art. 28 n.º 4 (vigor 2012-01-18). Not eligible if he held paid activity in the
institute or in the entities of art. 13 within the five years before taking office. -/
def fiscalNotBarredBefore (lastPaidActivityEnd : Option Date) (start : Date) : Bool :=
  match lastPaidActivityEnd with
  | none => true
  | some e => decide (addYears e 5 ≤ start)

/-- Source: Lei 3/2004 [corpo] art. 28 n.º 4 (vigor 2012-01-18). After the functions end, paid activity in the
institute or in the entities of art. 13 is forbidden for five years. -/
def fiscalMayWorkAfter (functionsEnd activityStart : Date) : Bool := decide (addYears functionsEnd 5 ≤ activityStart)

/-! ## Article 32: conselho consultivo -/

/-- Source: Lei 3/2004 [corpo] art. 32 n.º 1 (vigor 1900-01-01). At least two ordinary meetings a year. -/
def ccOrdinaryMeetingsOk (meetingsInYear : Nat) : Bool := decide (2 ≤ meetingsInYear)

/-- Source: Lei 3/2004 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Extraordinary meeting: president's initiative,
request of the conselho directivo, or request of one third of the members. -/
def ccExtraordinaryConvened (presidentInitiative cdRequest : Bool) (requesting members : Nat) : Bool :=
  presidentInitiative || cdRequest || decide (members ≤ 3 * requesting)

/-- The consultative council's request threshold (one third) is always met when the directive council's (majority)
would be. -/
theorem majority_request_suffices_for_cc (r m : Nat) :
    cdExtraordinaryConvened false r m = true → ccExtraordinaryConvened false false r m = true := by
  simp [cdExtraordinaryConvened, ccExtraordinaryConvened]; omega

/-! ## Article 44: website -/

/-- What an institute publishes on its website. -/
structure Website where
  legislationAndStatutes : Bool
  bodiesWithBioAndPay : Bool
  /-- years whose activity plans and activity reports are published -/
  planReportYears : List Nat
  /-- years whose budgets and accounts (with balance sheets) are published -/
  budgetAccountYears : List Nat
  staffMap : Bool
  deriving Repr

/-- Source: Lei 3/2004 [corpo] art. 44 (vigor 2012-01-18). The three years that must be covered ("últimos três
anos"), read as the three years before `currentYear`. -/
def lastThreeYears (currentYear : Nat) : List Nat := [currentYear - 3, currentYear - 2, currentYear - 1]

/-- Source: Lei 3/2004 [corpo] art. 44 (vigor 2012-01-18). Website meets the mandatory items a)-e). -/
def websiteCompliant (w : Website) (currentYear : Nat) : Bool :=
  w.legislationAndStatutes && w.bodiesWithBioAndPay && w.staffMap
  && (lastThreeYears currentYear).all (fun y => w.planReportYears.contains y)
  && (lastThreeYears currentYear).all (fun y => w.budgetAccountYears.contains y)

end Law.Acts.Lei_3_2004.P007
