import Law.Common

/-!
# DL 290/2009 (regime de apoio à qualificação e emprego de pessoas com deficiência e incapacidade), batch 013

## Articles formalized
* 4: «capacidade de trabalho reduzida» (capacity below 90 %); the judgment part of a) is an input.
* 5 n.º 1: general access requirements of promoters, holding from the candidature through the whole concession
  period; h) the two-year bar after a discrimination conviction, or the longer sanction period.
* 8 n.º 2-4: duration of qualification actions (2 900 h reference, CNQ/regulation alternative, 800 h prior phase).
* 16 n.º 3, 20, 23, 26, 27: maximum durations of the employment-support actions (4 / 12 / 12-24 / 36+ months),
  with the suspension of art. 23 n.º 2 and the extensions of art. 26 n.º 1 and 27 n.º 2 b).
* 29: maximum amounts paid to resource centres per destinatário (in IAS), proportional post-placement amount,
  one-off placement bonus.
* 33, 34, 35: workplace-adaptation and architectural-barrier support (eligibility and ceilings), part-time floor.
* 36: when termination of the contract triggers refund of the support.
* 41: eligibility for the estágio de inserção and the monthly grant equal to the IAS.
* 44 n.º 1: transport duty of the promoting entity (12,5 % IAS ceiling).
* 46, 55: capacity ranges for protected employment (30-75 %) and supported open-market employment (30-90 %).
* 49 n.º 2: at most 30 % of posts in a protected employment centre held by non-protected workers.
* 53: construction/equipment support (100 % of eligible costs, 30 IAS per post, subsidy at most 70 %, loan of
  at most 15 years with at most 5 years' grace), restitution (full or proportional), 60-day deadline, interest.
* 62: probationary stage in a protected employment centre (9 months, 15-day notice, excluded after an estágio de
  inserção).
* 68: pay proportional to capacity, floored at the RMMG, 70 % RMMG during the stage.
* 69, 70: IEFP pay comparticipation by escalão (rate of pay up to an IAS ceiling), 70 % IAS during the stage.
* 71: duration of the comparticipation (end thresholds 75 % / 90 %, annual renewal, three years for escalão 1).

## Modelling choices and readings
* Money in integer cents; IAS and RMMG are parameters. Amounts are compared in `scaled` units (cents × milli-percent)
  so that percentages of the IAS are exact; the statute states no rounding.
* Work capacity is in permille (1 % = 10). The statute writes the escalões of art. 70 n.º 1 with integer bounds
  ("entre 60 % e 74 %"); `escalao_covers_integer_percent` shows every integer percentage from 30 to 90 falls in exactly
  one escalão, while `escalao_gap_fractional` shows a fractional capacity such as 74,5 % (inside the protected
  employment range of art. 46) falls in none. Art. 72-77 do not say the evaluation is in whole percentages; this is
  recorded as a note, not a finding, because the granularity of the evaluation is left to regulation.
* Art. 4 b) defines reduced capacity as "inferior a 90 %", while art. 55 and escalão 1 of art. 70 include exactly
  90 % (`exactly_90_open_market_not_reduced`). Art. 55 refers to the art. 4 a) notion, not b), so this is a note.
* Art. 8 n.º 2 is a "referência", not a hard ceiling; `qualMaxHours` returns the reference or the CNQ/regulation
  duration (n.º 3) plus the optional 800 h prior phase (n.º 4).
* Art. 29 n.º 3 scales the post-placement amount linearly with the effective duration (in months, floor of the
  division by 12). With the art. 26 extension it stays at most 2,5 IAS (`posColocacao_le_two_and_half_ias`); the
  extensions of art. 27 n.º 2 b) (36 months, annually renewable) would make it unbounded if art. 29 n.º 3 applied to
  them; art. 29 n.º 1 refers only to the actions of art. 16, so this is a note.
* Art. 33 n.º 4 first part gives no percentage cap for the admission case; the support is read as also bounded by
  the cost of the adaptation. Art. 33 n.º 6 "até ao valor previsto na primeira parte do n.º 4" is read in two ways:
  the total (stage + remainder) is capped at 16 IAS (A) or the remainder alone is (B); `adaptRemainder_readings_differ`
  shows B lets the total reach 24 IAS. Ambiguity, recorded as a note.
* Art. 36: "antes do fim do respetivo prazo" for fixed-term contracts is a `Bool`; the three years for open-ended
  contracts and for maintenance support are counted in months (36).
* Art. 53 n.º 5: since the subsidy is at most 70 % of the support and the two modalities add up to the support, every
  positive support includes a loan (`loan_positive`), so the proportional restitution of n.º 11, measured against the
  loan repayment period, is always defined. Whether the grace period must be shorter than the term is not said.
* Art. 70 n.º 1 escalões give more support to lower capacity at equal pay (`lower_escalao_more_support`).
* Art. 68: at a post whose normal pay is the RMMG, the proportional rule is inert (`rmmg_post_pay_is_rmmg`).

## Findings
None.

## Left out
Art. 5 n.º 2-3 (dematerialised procedure, document dispensation), art. 8 n.º 1 (phases), art. 16 n.º 1-2
(competences), art. 41 n.º 1 and 5 (remission to "estágios emprego", open candidature), art. 44 n.º 2-3
(comparticipations under the CEI regime), art. 49 n.º 1, art. 53 n.º 1-2 and 7-9 (needs assessment, application,
list of eligible expenses), art. 69 n.º 3-4 (social-security compensation, application), art. 70 n.º 3-4 (who bears
contributions, payment schedule).
-/

namespace Law.Acts.DL_290_2009.P013

open Law

/-! ## Article 4 -/

/-- Source: DL 290/2009 [corpo] art. 4 a) (vigor 1900-01-01). «Pessoa com deficiência e incapacidade»: the
significant, permanent limitations are a judgment input. -/
def disabledPerson (significantPermanentLimitations : Bool) : Bool := significantPermanentLimitations

/-- Source: DL 290/2009 [corpo] art. 4 b) (vigor 1900-01-01). Reduced work capacity: a disabled person whose productive
capacity is below 90 % of the normal capacity. -/
def reducedWorkNat (significantPermanentLimitations : Bool) (c : Nat) : Bool :=
  disabledPerson significantPermanentLimitations && c < 900

/-! ## Article 5 -/

/-- Source: DL 290/2009 [corpo] art. 5 n.º 1 h) (vigor 2015-06-22). Months during which a conviction for wilful or
grossly negligent breach of anti-discrimination labour law bars access: two years, or the longer period resulting from
the sanction. -/
def discriminationBarMonths (sanctionMonths : Nat) : Nat := max 24 sanctionMonths

/-- The promoter's situation at one moment. -/
structure PromoterState where
  constitutedAndRegistered : Bool
  taxAndSocialSecurityRegular : Bool
  noDefaultOnPublicSupport : Bool
  meetsActivityRequirementsOrStarted : Bool
  noSalaryArrears : Bool
  organisedAccountsWhenRequired : Bool
  /-- months since a relevant discrimination conviction, with the sanction-derived period, if any -/
  conviction : Option (Nat × Nat)

/-- Source: DL 290/2009 [corpo] art. 5 n.º 1 (vigor 2015-06-22). All requirements a)-c), e)-h) at one moment
(d) is revoked). -/
def meetsGeneralRequirements (s : PromoterState) : Bool :=
  s.constitutedAndRegistered && s.taxAndSocialSecurityRegular && s.noDefaultOnPublicSupport &&
  s.meetsActivityRequirementsOrStarted && s.noSalaryArrears && s.organisedAccountsWhenRequired &&
  (match s.conviction with
   | none => true
   | some (since, sanction) => decide (discriminationBarMonths sanction ≤ since))

/-- Source: DL 290/2009 [corpo] art. 5 n.º 1 (vigor 2015-06-22). The requirements must hold "desde a data da
candidatura e durante o respetivo período de concessão": every observed state, from candidature on. -/
def eligibleThroughout (states : List PromoterState) : Bool := states.all meetsGeneralRequirements

/-- A sanction longer than two years lengthens the bar; it can never shorten it. -/
theorem bar_at_least_two_years (s : Nat) : 24 ≤ discriminationBarMonths s ∧ s ≤ discriminationBarMonths s := by
  unfold discriminationBarMonths; omega

/-! ## Article 8 -/

/-- Source: DL 290/2009 [corpo] art. 8 n.º 2, 3 e 4 (vigor 2015-06-22). Maximum duration in hours of a qualification
action: the 2 900 h reference (n.º 2) or the CNQ/regulation duration (n.º 3), plus, for the destinatários of art. 6
n.º 4, a prior phase of at most 800 h (n.º 4). -/
def qualMaxHours (cnqOrRegulation : Option Nat) (acquiredDisability : Bool) : Nat :=
  cnqOrRegulation.getD 2900 + (if acquiredDisability then 800 else 0)

/-- Under the reference duration the total never exceeds 3 700 hours. -/
theorem qualMaxHours_reference_le (b : Bool) : qualMaxHours none b ≤ 3700 := by
  cases b <;> decide

/-! ## Articles 16, 20, 23, 26, 27: durations of employment-support actions (months) -/

/-- Source: DL 290/2009 [corpo] art. 16 n.º 3 (vigor 2015-06-22). Post-placement follow-up by training entities for
their trainees employed at the end of training: at most 12 months. -/
def trainingEntityFollowUpOk (months : Nat) : Bool := months ≤ 12

/-- Source: DL 290/2009 [corpo] art. 20 (vigor 2015-06-22). Information, evaluation and orientation actions: at most
four months. -/
def infoActionOk (months : Nat) : Bool := months ≤ 4

/-- Source: DL 290/2009 [corpo] art. 23 n.º 1 e 2 (vigor 2015-06-22). Placement support: at most 12 months of counted
time; time in a stage or contrato emprego-inserção that is a prior step of the insertion process is not counted. -/
def placementOk (elapsed suspended : Nat) (suspensionIsPriorStep : Bool) : Bool :=
  (if suspensionIsPriorStep then elapsed - suspended else elapsed) ≤ 12

/-- Source: DL 290/2009 [corpo] art. 26 n.º 1 e 2 (vigor 2015-06-22). Post-placement follow-up: 12 months, up to 24 in
justified exceptional situations (e.g. mental-function disabilities); months may be continuous or interpolated. -/
def posColocacaoMaxMonths (exceptional justified : Bool) : Nat :=
  if exceptional && justified then 24 else 12

/-- Destinatários covered by art. 27. -/
inductive ExtendedSetting
  | stageOrCEI (periodMonths : Nat)
  | openMarket (annualRenewals : Nat)

/-- Source: DL 290/2009 [corpo] art. 27 n.º 2 (vigor 2015-06-22). Follow-up for stages / contrato emprego-inserção:
their period; for supported open-market employment: 36 months, renewable annually on substantiated grounds. -/
def extendedMaxMonths : ExtendedSetting → Nat
  | .stageOrCEI p => p
  | .openMarket r => 36 + 12 * r

/-! ## Article 29: amounts to resource centres (scaled units: cents × milli-percent) -/

/-- Source: DL 290/2009 [corpo] art. 29 n.º 2 a) (vigor 2015-06-22). Information/evaluation/orientation: 75 % IAS. -/
def maxInfo (ias : Cents) : Int := scaled ias 75000

/-- Source: DL 290/2009 [corpo] art. 29 n.º 2 b) (vigor 2015-06-22). Placement support: 1,5 IAS. -/
def maxPlacement (ias : Cents) : Int := scaled ias 150000

/-- Source: DL 290/2009 [corpo] art. 29 n.º 2 c) e n.º 3 (vigor 2015-06-22). Post-placement: 1,25 IAS, reduced or
increased in proportion to the effective duration against the 12 months of art. 26. -/
def maxPosColocacao (ias : Cents) (months : Nat) : Int := scaled ias 125000 * months / 12

/-- Placement outcome for the one-off bonus. -/
inductive PlacementOutcome
  | fixedTerm (months : Nat)
  | openEnded
  | selfEmployment
  | none

/-- Source: DL 290/2009 [corpo] art. 29 n.º 4 (vigor 2015-06-22). One-off bonus when the resource centre places the
person: 1 IAS for a fixed-term contract of at least 12 months, 1,5 IAS for self-employment or an open-ended
contract. -/
def placementBonus (ias : Cents) : PlacementOutcome → Int
  | .fixedTerm m => if 12 ≤ m then scaled ias 100000 else 0
  | .openEnded => scaled ias 150000
  | .selfEmployment => scaled ias 150000
  | .none => 0

/-- With the art. 26 extension (at most 24 months) the post-placement amount is at most 2,5 IAS. -/
theorem posColocacao_le_two_and_half_ias (ias : Int) (h : 0 ≤ ias) (e j : Bool) (m : Nat)
    (hm : m ≤ posColocacaoMaxMonths e j) : maxPosColocacao ias m ≤ scaled ias 250000 := by
  have hm24 : m ≤ 24 := by unfold posColocacaoMaxMonths at hm; split at hm <;> omega
  unfold maxPosColocacao scaled
  have h1 : ias * 125000 * (m : Int) ≤ ias * 125000 * 24 :=
    Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
  have h2 : ias * 125000 * (m : Int) / 12 ≤ ias * 125000 * 24 / 12 := Int.ediv_le_ediv (by decide) h1
  have h3 : ias * 125000 * 24 / 12 = ias * 250000 := by omega
  omega

/-! ## Articles 33-36: workplace adaptation, architectural barriers -/

/-- Employer type admitted by art. 33 n.º 1 and 34 n.º 1. -/
inductive Employer
  | privateLaw
  | publicNotDirectAdministration
  | directStateAdministration
  deriving DecidableEq

/-- Case giving rise to adaptation support. -/
inductive AdaptCase
  /-- admission of a registered unemployed / first-job disabled person; `openEnded` or initial term in months -/
  | admission (registeredUnemployedOrFirstJob : Bool) (openEnded : Bool) (initialTermMonths : Nat)
  /-- maintenance of a worker who acquired the disability during the contract -/
  | maintenance

/-- Source: DL 290/2009 [corpo] art. 35 (vigor 1900-01-01). Part-time contracts qualify if normal working time is at
least 50 % of the legal maximum (permille of the maximum). -/
def partTimeOk (normalTimePermille : Nat) : Bool := 500 ≤ normalTimePermille

/-- Source: DL 290/2009 [corpo] art. 33 n.º 1 e 2 (vigor 2015-06-22). Eligibility for workplace-adaptation support:
employer type, the case of n.º 1 a) (open-ended or initial term of at least one year) or b), and not a work
accident / occupational disease for which the employer (or its group) is responsible. -/
def adaptEligible (emp : Employer) (c : AdaptCase) (employerLiableForAccident : Bool) (timePermille : Nat) : Bool :=
  emp != .directStateAdministration && !employerLiableForAccident && partTimeOk timePermille &&
  (match c with
   | .admission reg openEnded term => reg && (openEnded || 12 ≤ term)
   | .maintenance => true)

/-- Source: DL 290/2009 [corpo] art. 33 n.º 4 (vigor 2015-06-22). Ceiling (scaled units): 16 IAS per person and, for
maintenance, also 50 % of the cost; the admission case is read as bounded by the cost. -/
def adaptCeiling (ias cost : Cents) : AdaptCase → Int
  | .admission .. => min (scaled cost 100000) (scaled ias 1600000)
  | .maintenance => min (scaled cost 50000) (scaled ias 1600000)

/-- Source: DL 290/2009 [corpo] art. 33 n.º 5 (vigor 2015-06-22). In IEFP-financed stages and contratos
emprego-inserção: at most 50 % of the 16 IAS, i.e. 8 IAS (bounded by the cost). -/
def adaptStageCeiling (ias cost : Cents) : Int := min (scaled cost 100000) (scaled ias 800000)

/-- Source: DL 290/2009 [corpo] art. 33 n.º 6 (vigor 2015-06-22). Remainder on hiring at the end of the stage,
reading A: the total is capped at 16 IAS. -/
def adaptRemainderA (ias cost : Cents) : Int :=
  min (scaled cost 100000 - adaptStageCeiling ias cost) (scaled ias 1600000 - adaptStageCeiling ias cost)

/-- Source: DL 290/2009 [corpo] art. 33 n.º 6 (vigor 2015-06-22). Reading B: the remainder alone is capped at
16 IAS. -/
def adaptRemainderB (ias cost : Cents) : Int :=
  min (scaled cost 100000 - adaptStageCeiling ias cost) (scaled ias 1600000)

/-- Under reading A stage support plus remainder never exceeds 16 IAS. -/
theorem adaptRemainderA_total_le (ias cost : Int) :
    adaptStageCeiling ias cost + adaptRemainderA ias cost ≤ scaled ias 1600000 := by
  unfold adaptRemainderA; omega

/-- Under reading B the total reaches 24 IAS (IAS = 100 €, cost 30 IAS). -/
theorem adaptRemainder_readings_differ :
    adaptStageCeiling 10000 300000 + adaptRemainderB 10000 300000 = scaled 10000 2400000 ∧
    adaptStageCeiling 10000 300000 + adaptRemainderA 10000 300000 = scaled 10000 1600000 := by
  decide

/-- Source: DL 290/2009 [corpo] art. 34 n.º 1, 3 e 5 (vigor 2015-06-22). Eligibility for architectural-barrier
support: employer type, admission under art. 33 n.º 1, functionality depending on the works, premises licensed or
built before 8 February 2007; art. 33 n.º 2 (accident exclusion) applies. -/
def barrierEligible (emp : Employer) (admittedPerArt33 functionalityDepends employerLiableForAccident : Bool)
    (licensed : Date) : Bool :=
  emp != .directStateAdministration && admittedPerArt33 && functionalityDepends && !employerLiableForAccident &&
  decide (licensed < ⟨2007, 2, 8⟩)

/-- Source: DL 290/2009 [corpo] art. 34 n.º 4 (vigor 2015-06-22). At most 50 % of the works or technical means, up
to 16 IAS (scaled units). -/
def barrierCeiling (ias cost : Cents) : Int := min (scaled cost 50000) (scaled ias 1600000)

/-- How the contract ended. -/
inductive Termination
  | revocation
  | dismissalForWorkerFault
  | otherEmployerInitiative
  | workerForEmployerFault
  | otherWorkerInitiative
  | other

/-- The protected window of art. 36 n.º 1. -/
inductive RefundWindow
  | fixedTerm (beforeEndOfTerm : Bool)
  | openEnded (monthsSinceAdmission : Nat)
  | maintenance (monthsSinceAward : Nat)

/-- Source: DL 290/2009 [corpo] art. 36 n.º 1 e 2 (vigor 2015-06-22). Refund of the support is due when the contract
ends within the window (before the end of the term; three years after admission or after the award for maintenance)
by revocation, by the employer other than dismissal for the worker's fault, or by the worker for the employer's fault;
n.º 2 applies the same to stages / contratos emprego-inserção. -/
def refundDue (w : RefundWindow) (t : Termination) : Bool :=
  let inWindow := match w with
    | .fixedTerm b => b
    | .openEnded m => m < 36
    | .maintenance m => m < 36
  inWindow && (match t with
    | .revocation | .otherEmployerInitiative | .workerForEmployerFault => true
    | _ => false)

/-- A dismissal for the worker's fault never triggers a refund. -/
theorem no_refund_for_fault_dismissal (w : RefundWindow) : refundDue w .dismissalForWorkerFault = false := by
  unfold refundDue; cases w <;> simp

/-! ## Articles 41, 44 -/

/-- Source: DL 290/2009 [corpo] art. 41 n.º 2 (vigor 2013-09-12). Who may benefit from an estágio de inserção. -/
def insertionStageEligible (disabled unemployedOrFirstJob registered : Bool) : Bool :=
  disabled && unemployedOrFirstJob && registered

/-- Source: DL 290/2009 [corpo] art. 41 n.º 3 (vigor 2013-09-12). Monthly grant equal to the IAS for destinatários
without any qualification level of the estágios emprego measure; otherwise that measure's grant applies (`none`). -/
def insertionStageGrant (ias : Cents) (noQualificationLevel : Bool) : Option Cents :=
  if noQualificationLevel then some ias else none

/-- Source: DL 290/2009 [corpo] art. 41 n.º 4 (vigor 2013-09-12). Priority when the stage is the first step towards
normal employment or a supported employment contract. -/
def insertionStagePriority (firstStepToEmployment : Bool) : Bool := firstStepToEmployment

/-- Source: DL 290/2009 [corpo] art. 44 n.º 1 (vigor 2015-06-22). Transport owed by the promoter that does not provide
transport (scaled units): cost of collective transport, or if that cannot be used a monthly subsidy of at most
12,5 % IAS, save justified exceptional situations accepted by the IEFP. -/
def transportDue (ias : Cents) (providesTransport collectiveUsable exceptionalAccepted : Bool)
    (collectiveCost claimed : Cents) : Int :=
  if providesTransport then 0
  else if collectiveUsable then scaled collectiveCost 100000
  else if exceptionalAccepted then scaled claimed 100000
  else min (scaled claimed 100000) (scaled ias 12500)

/-! ## Articles 46, 49, 55: capacity ranges and composition -/

/-- Source: DL 290/2009 [corpo] art. 46 (vigor 2015-06-22). Protected employment: registered disabled persons with
capacity from 30 % to 75 %. -/
def protectedRange (registered : Bool) (c : Nat) : Bool := registered && 300 ≤ c && c ≤ 750

/-- Source: DL 290/2009 [corpo] art. 55 (vigor 2015-06-22). Supported open-market employment: capacity from 30 % to
90 %. -/
def openMarketRange (registered : Bool) (c : Nat) : Bool := registered && 300 ≤ c && c ≤ 900

/-- Source: DL 290/2009 [corpo] art. 49 n.º 2 (vigor 1900-01-01). Posts held by workers outside the protected regime
are at most 30 % of all posts. -/
def centreCompositionOk (nonProtected total : Nat) : Bool := 10 * nonProtected ≤ 3 * total

theorem protected_sub_openMarket (r : Bool) (c : Nat) :
    protectedRange r c = true → openMarketRange r c = true := by
  unfold protectedRange openMarketRange; cases r <;> simp; omega

/-- Exactly 90 % lies in the open-market range but is not "capacidade reduzida" under art. 4 b). -/
theorem exactly_90_open_market_not_reduced :
    openMarketRange true 900 = true ∧ reducedWorkNat true 900 = false := by decide

/-! ## Article 53 -/

/-- A construction / equipment support package (cents, months). -/
structure CentreSupport where
  eligibleCosts : Int
  posts : Nat
  subsidy : Int
  loan : Int
  loanTermMonths : Nat
  graceMonths : Nat

/-- Source: DL 290/2009 [corpo] art. 53 n.º 3, 4, 5 e 6 (vigor 2011-12-31). Valid package: subsidy and loan add up to
at most 100 % of eligible costs and 30 IAS per protected post, subsidy at most 70 % of the support, loan repaid in at
most 15 years with at most 5 years' grace. -/
def CentreSupport.valid (s : CentreSupport) (ias : Cents) : Prop :=
  0 ≤ s.subsidy ∧ 0 ≤ s.loan ∧ s.subsidy + s.loan ≤ s.eligibleCosts ∧ s.subsidy + s.loan ≤ 30 * ias * s.posts ∧
  10 * s.subsidy ≤ 7 * (s.subsidy + s.loan) ∧ s.loanTermMonths ≤ 180 ∧ s.graceMonths ≤ 60

/-- Every positive support includes a loan, so the period of n.º 11 always exists. -/
theorem loan_positive (s : CentreSupport) (ias : Int) (h : s.valid ias) (hpos : 0 < s.subsidy + s.loan) :
    0 < s.loan := by
  unfold CentreSupport.valid at h; omega

/-- Source: DL 290/2009 [corpo] art. 53 n.º 10 e 11 (vigor 2011-12-31). Subsidy to restitute on cessation of activity,
cancellation of authorisation or diversion: all of it, or if justified in proportion to the time still to run until
the end of the loan repayment (floor). On these events the outstanding loan instalments fall due at once (n.º 10 a)). -/
def subsidyRestitution (s : CentreSupport) (justified : Bool) (monthsRemaining : Nat) : Int :=
  if justified then s.subsidy * (min monthsRemaining s.loanTermMonths) / s.loanTermMonths else s.subsidy

/-- Source: DL 290/2009 [corpo] art. 53 n.º 12 e 13 (vigor 2011-12-31). Restitution within 60 days of notification;
legal interest runs from the end of that period. -/
def restitutionDeadline (notification : Date) : Date := notification.addDays 60

theorem justified_restitution_le (s : CentreSupport) (ias : Int) (h : s.valid ias) (m : Nat) :
    subsidyRestitution s true m ≤ subsidyRestitution s false m := by
  unfold CentreSupport.valid at h
  unfold subsidyRestitution
  simp only [if_true]
  rcases Nat.eq_zero_or_pos s.loanTermMonths with h0 | hp
  · simp [h0]; omega
  · have hle : ((min m s.loanTermMonths : Nat) : Int) ≤ s.loanTermMonths := by
      have := Nat.min_le_right m s.loanTermMonths; omega
    have h1 : s.subsidy * ((min m s.loanTermMonths : Nat) : Int) ≤ s.subsidy * (s.loanTermMonths : Int) :=
      Int.mul_le_mul_of_nonneg_left hle h.1
    have h2 := Int.ediv_le_ediv (c := (s.loanTermMonths : Int)) (by omega) h1
    rw [Int.mul_ediv_cancel _ (by omega)] at h2
    simpa using h2

/-! ## Article 62 -/

/-- Source: DL 290/2009 [corpo] art. 62 n.º 1 e 3 (vigor 1900-01-01). A probationary stage of at most nine months is
possible when the destinatário lacks the minimum preparation, unless they previously attended an estágio de
inserção. -/
def stageAllowed (lacksPreparation priorInsertionStage : Bool) (months : Nat) : Bool :=
  lacksPreparation && !priorInsertionStage && months ≤ 9

/-- Source: DL 290/2009 [corpo] art. 62 n.º 2 (vigor 1900-01-01). If the contract ends during the stage, the
destinatário and the referring service are notified at least 15 days before the end of the stage. -/
def stageNoticeOk (notice stageEnd : Date) : Bool := decide (notice.toDays + 15 ≤ stageEnd.toDays)

/-! ## Articles 68-71: pay and comparticipation -/

/-- Source: DL 290/2009 [corpo] art. 68 n.º 1, 2 e 3 (vigor 1900-01-01). Pay (scaled units): proportional to that of
a normal-capacity worker at the post, not below the RMMG; during the stage, 70 % of the RMMG. -/
def supportedPay (rmmg normalPay : Cents) (c : Nat) (stage : Bool) : Int :=
  if stage then scaled rmmg 70000 else max (scaled rmmg 100000) (scaled normalPay (c * 100))

theorem pay_at_least_rmmg (rmmg n : Int) (c : Nat) :
    scaled rmmg 100000 ≤ supportedPay rmmg n c false := by
  unfold supportedPay; simp; omega

/-- At a post whose normal pay is the RMMG, every supported worker (capacity at most 90 %) earns exactly the RMMG. -/
theorem rmmg_post_pay_is_rmmg (rmmg : Int) (h : 0 ≤ rmmg) (c : Nat) (hc : c ≤ 900) :
    supportedPay rmmg rmmg c false = scaled rmmg 100000 := by
  unfold supportedPay scaled
  simp only [Bool.false_eq_true, if_false]
  have : rmmg * ((c * 100 : Nat) : Int) ≤ rmmg * 100000 :=
    Int.mul_le_mul_of_nonneg_left (by omega) h
  have e : ((c * 100 : Nat) : Int) = (c : Int) * 100 := by push_cast; rfl
  rw [e] at this
  omega

/-- Source: DL 290/2009 [corpo] art. 70 n.º 1 (vigor 2015-06-22). Escalão by capacity: 1 = 75-90 %, 2 = 60-74 %,
3 = 45-59 %, 4 = 30-44 %. -/
def escalao (c : Nat) : Option Nat :=
  if 750 ≤ c ∧ c ≤ 900 then some 1
  else if 600 ≤ c ∧ c ≤ 740 then some 2
  else if 450 ≤ c ∧ c ≤ 590 then some 3
  else if 300 ≤ c ∧ c ≤ 440 then some 4
  else none

/-- Source: DL 290/2009 [corpo] art. 70 n.º 1 (vigor 2015-06-22). Percentage of pay and IAS ceiling per escalão
(milli-percent). -/
def escalaoTerms : Nat → Int × Int
  | 1 => (10000, 25000)
  | 2 => (30000, 75000)
  | 3 => (50000, 120000)
  | _ => (70000, 170000)

/-- Source: DL 290/2009 [corpo] art. 69 n.º 1 e 2 e art. 70 n.º 1 e 2 (vigor 2015-06-22). IEFP comparticipation in
pay (scaled units): the escalão's percentage of pay up to its IAS ceiling; 70 % IAS during the stage. -/
def comparticipation (ias pay : Cents) (c : Nat) (stage : Bool) : Int :=
  if stage then scaled ias 70000
  else match escalao c with
    | some e => min (scaled pay (escalaoTerms e).1) (scaled ias (escalaoTerms e).2)
    | none => 0

theorem escalao_covers_integer_percent :
    ∀ p : Fin 91, 30 ≤ p.val → (escalao (10 * p.val)).isSome := by decide

theorem escalao_gap_fractional : escalao 745 = none ∧ protectedRange true 745 = true := by decide

/-- At equal pay, a lower escalão (lower capacity) never receives less. -/
theorem lower_escalao_more_support (ias pay : Int) (hi : 0 ≤ ias) (hp : 0 ≤ pay) (i j : Nat)
    (hij : i ≤ j) (hi1 : 1 ≤ i) (hj : j ≤ 4) :
    min (scaled pay (escalaoTerms i).1) (scaled ias (escalaoTerms i).2) ≤
    min (scaled pay (escalaoTerms j).1) (scaled ias (escalaoTerms j).2) := by
  have hr : (escalaoTerms i).1 ≤ (escalaoTerms j).1 ∧ (escalaoTerms i).2 ≤ (escalaoTerms j).2 := by
    have : i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 := by omega
    have : j = 1 ∨ j = 2 ∨ j = 3 ∨ j = 4 := by omega
    rcases ‹i = 1 ∨ _› with rfl | rfl | rfl | rfl <;>
    rcases ‹j = 1 ∨ _› with rfl | rfl | rfl | rfl <;> simp_all [escalaoTerms] <;> omega
  unfold scaled
  have a := Int.mul_le_mul_of_nonneg_left hr.1 hp
  have b := Int.mul_le_mul_of_nonneg_left hr.2 hi
  omega

/-- Regime of supported employment. -/
inductive Regime
  | protectedEmp
  | openMarket

/-- Source: DL 290/2009 [corpo] art. 71 n.º 1 e 2 (vigor 2015-06-22). The comparticipation continues until transition
to normal work or capacity above 75 % (protected) / 90 % (open market); a protected worker above 75 % who cannot
move to open-market or normal employment may be renewed annually with IEFP authorisation. -/
def supportContinues (r : Regime) (c : Nat) (transitioned transitionImpossible iefpAuthorises : Bool) : Bool :=
  !transitioned &&
  (match r with
   | .protectedEmp => c ≤ 750 || (transitionImpossible && iefpAuthorises)
   | .openMarket => c ≤ 900)

/-- Source: DL 290/2009 [corpo] art. 71 n.º 3 (vigor 2015-06-22). Escalão 1 comparticipation is granted for three
years, unless a review under art. 77 finds a lower capacity, in which case that escalão applies. -/
def escalao1Continues (monthsInEscalao1 : Nat) (reviewedLowerNat : Bool) : Bool :=
  !reviewedLowerNat && monthsInEscalao1 < 36

end Law.Acts.DL_290_2009.P013
