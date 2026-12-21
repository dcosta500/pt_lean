import Law.Common
import Law.Prazos.Counting

/-!
# DL 25/2018 (programas de apoio ao cinema e ao audiovisual), batch 007

## Articles formalized
* 2 (definições): curta/longa-metragem (60 min), especial de animação (≤ 26 min), estreia comercial (≥ 7 consecutive
  ticketed days), obra de animação (≥ 70 % animated segments), telefilme (unitary fiction, ≥ 60 min, for TV).
* 4: content of the declaração anual de prioridades and its publication by 31 December of the preceding year.
* 8 (acumulação): one project per contest; 50 % cap on the second support (n.º 2); single production/coproduction
  support except automatic support, then the cumulative cap of art. 7 n.º 2 (n.º 3 a)); 30 % per-beneficiary caps
  (n.º 4 b)-c), 5 b)); 50 % per television operator with the n.º 7 redistribution (`allocate`); 50 % for adaptations
  (n.º 8); state-aid cumulation within art. 7 (n.º 9).
* 11 (requisitos das candidaturas): admissibility (registration, no default, declaration, exclusions of n.º 7,
  recovery injunction of n.º 9) and the 10 business-day period of n.º 6.
* 15: 24-hour communication, one-year cooling-off (n.º 3) and the unlimited participation bar (n.º 4).
* 16: contract dispensation (≤ 10 000 €, single instalment after execution) and conditions of each payment.
* 17: 30-day period to sign the contract, from express or tacit (5 days) acceptance of the minuta, on pain of lapse.
* 21 (incumprimento): sanction per breach (exclusion/revocation/refund, 2- and 5-year bans, ban while wages are in
  arrears) and legal-rate default interest from each instalment (n.º 5).
* 22: new-talent quotas (≥ 15 % / ≥ 50 %) and eligibility for longas-metragens de ficção (n.º 2).
* 23 and 32: writing/development plans (≥ 3 projects with ≥ 3 different authorships, animation ≥ 2), 3-year plan
  period, 18-month singular audiovisual period, 20 business days to name a producer, no new candidacy before
  conclusion.
* 24: categories, who may apply, 20 business days for the director to name a producer.
* 27: automatic support (minimum spectators in 12 months; festival prizes) and the 2-year lapse.
* 29, 30, 40: "menos difundidas" (< 5 % market share) and eligibility for distribution/exhibition support.
* 33: admission of audiovisual production projects (20 % of budget, TV contract), coproduction contract content,
  7-year cap on exclusive national broadcast rights.
* 49: grounds of refusal (only two) and the 10-day period to communicate changes, on pain of lapse.
* 58: lapse of provisional registrations (6 months, renewable for equal periods), cancellation.

Outside the batch, art. 7 n.º 1-3 (vigor 2022-01-01) is transcribed locally (`publicCapOK`, `cumulativeCapOK`,
`difficultWork`) because art. 8 n.º 3 a) and n.º 9 apply its limits.

## Modelling choices and readings
* Durations of works in seconds; money in cents; percentages compared exactly by cross-multiplication.
* Judgment facts (content "essencialmente publicitário", "manifesta impossibilidade", "por facto que lhe seja
  imputável", ICA's regulatory thresholds such as the minimum number of spectators or projections) are inputs.
* Periods are day numbers counted with `Law.Prazos.addC` over a calendar parameter: "dias úteis" use
  `Cal.biz`; for the plain "dias" of 17 n.º 1 a), 17 n.º 4 and 49 n.º 7 the counting regime (CPA business days or
  continuous) is not stated, so the day kind is a parameter `c` (`fun _ => true` = continuous).
* 8 n.º 6-7: projects are granted whole, in ranking order; a project that does not fit the remaining budget is
  skipped. `allocate` first applies the 50 % per-operator limit, then redistributes the remainder in ranking order
  without it. `n7_can_neutralize_n6` shows that when every project has the same operator the limit can end up
  without effect; n.º 7 says so expressly ("podendo ser ultrapassada"), so this is a note, not a finding.
* 17 n.º 4: acceptance is the earlier of express acceptance and the fifth day after notification without
  complaint; with a complaint only express acceptance counts.
* 21: when several breaches concur, the longest ban applies (not stated). Interest (n.º 5) is kept exact, in units of
  10⁻⁵ cent·day/365 (`interestScaled`); the day-count convention is not stated.
* 22 n.º 2: "que não tenham realizado qualquer obra, ou que tenham realizado apenas uma obra cinematográfica de
  longa-metragem de ficção" has three readings: A (no work at all, or exactly one work which is a fiction feature),
  B (no work, or exactly one fiction feature and any other works), C (at most one fiction feature; "qualquer obra"
  read as any fiction feature).
* 29 b), 30 n.º 1, 40 n.º 1: whether "cuja distribuição em Portugal seja inferior a 5 %" qualifies all of
  "obras nacionais, europeias, ou de outros países" (wide) or only "de outros países" (narrow); 29 b) "entendendo-se
  por estas" supports the wide reading. `diffusion_readings_differ` gives the exact difference.
* 58 n.º 4: a renewal runs from the end of the previous period (`provisionalExpiry`); because month addition is not
  additive, one renewal can end earlier than 12 months from the start (`renewal_drift`). Note only.
* 23 n.º 3 c) sets no maximum period for singular cinema projects while 32 n.º 3 c) sets 18 months for audiovisual
  ones (`singularPeriodMonths`). Note only: a different policy, not a contradiction.
* 2 b), n), t) are revoked; the qualitative definitions (a, d, e, f, i, j, m, o-s) have no decidable content and are
  left out.

## Findings
* 22 n.º 2: depends on the reading. Eligible are the directors «que não tenham realizado qualquer
  obra, ou que tenham realizado apenas uma obra cinematográfica de longa-metragem de ficção, no caso
  de candidatura a essa categoria».
  - «qualquer obra» is a work of any category (readings A and B): a director with one short film is
    not eligible in the fiction-feature category, and one with a fiction feature is
    (`newTalent_not_monotone_A`, `newTalent_not_monotone_B`).
  - «qualquer obra» is a work of the category applied for (reading C): at most one fiction feature,
    whatever the other works. No defect: fewer works never lose eligibility (`readingC_coherent`).

## Left out
Art. 3 (organisational, triaged). Contract content (16 n.º 2), reporting duties (17 n.º 1 b)-c), e)-g), n.º 2-3),
material transfer (21 n.º 6) and coproduction limits set with foreign bodies (8 n.º 10) have no computable content
beyond the flags used here. 8 n.º 9-10 only refer to art. 7 and to the ICA.
-/

namespace Law.Acts.DL_25_2018.P007

open Law Law.Prazos

/-! ## Article 7 (outside the batch, local transcription) -/

/-- Source: DL 25/2018 [corpo] art. 7 n.º 1 (vigor 2022-01-01). Public financial support may not exceed 80 % of the
total cost of the project. -/
def publicCapOK (support cost : Cents) : Bool := decide (support * 100 ≤ cost * 80)

/-- Source: DL 25/2018 [corpo] art. 7 n.º 3 (vigor 2022-01-01). "Difíceis ou de baixo orçamento": first works,
short films, documentaries, DAC-country coproductions, minority coproductions (e), cost < 2 000 000 € (f), or
above that cost when both conditions of g) i)-ii) hold. -/
def difficultWork (firstWork shortFilm documentary dacCoprod minorityCoprod : Bool) (cost : Cents)
    (noCommercialCover financingDifficulty : Bool) : Bool :=
  firstWork || shortFilm || documentary || dacCoprod || minorityCoprod || decide (cost < 200000000) ||
    (noCommercialCover && financingDifficulty)

/-- Source: DL 25/2018 [corpo] art. 7 n.º 2 (vigor 2022-01-01). Cumulative cap of cinema production supports:
50 % of cost, 60 % for international coproduction, 80 % for difficult or low-budget works. -/
def cumulativeCapPct (intlCoprod difficult : Bool) : Int :=
  if difficult then 80 else if intlCoprod then 60 else 50

/-- Source: DL 25/2018 [corpo] art. 7 n.º 2 (vigor 2022-01-01). The cumulative cap as a test. -/
def cumulativeCapOK (cumulative cost : Cents) (intlCoprod difficult : Bool) : Bool :=
  decide (cumulative * 100 ≤ cost * cumulativeCapPct intlCoprod difficult)

/-! ## Article 2 -/

/-- Length class of a cinematographic work. -/
inductive Length | curta | longa
  deriving DecidableEq, Repr

/-- Source: DL 25/2018 [corpo] art. 2 c) e k) (vigor 2022-01-01). Curta-metragem: duration under 60 minutes;
longa-metragem: 60 minutes or more (duration in seconds). -/
def lengthClass (seconds : Nat) : Length := if seconds < 60 * 60 then .curta else .longa

/-- Source: DL 25/2018 [corpo] art. 2 g) (vigor 2022-01-01). Especial de animação para televisão: unitary
animation work for television of at most 26 minutes. -/
def animationSpecial (unitary animation forTV : Bool) (seconds : Nat) : Bool :=
  unitary && animation && forTV && decide (seconds ≤ 26 * 60)

/-- Source: DL 25/2018 [corpo] art. 2 h) (vigor 2022-01-01). Estreia comercial: first exhibition in a space open to
the public with ticket sales, lasting at least seven consecutive days. -/
def commercialRelease (firstExhibition ticketed : Bool) (consecutiveDays : Nat) : Bool :=
  firstExhibition && ticketed && decide (7 ≤ consecutiveDays)

/-- Source: DL 25/2018 [corpo] art. 2 l) (vigor 2022-01-01). Obra de animação: at least 70 % of frame-by-frame
animated segments (by duration). -/
def animationWork (animatedSeconds totalSeconds : Nat) : Bool :=
  decide (70 * totalSeconds ≤ 100 * animatedSeconds)

/-- Source: DL 25/2018 [corpo] art. 2 u) (vigor 2022-01-01). Telefilme: unitary audiovisual fiction work of at least
sixty minutes intended for television broadcast. -/
def telefilm (unitary fiction forTV : Bool) (seconds : Nat) : Bool :=
  unitary && fiction && forTV && decide (60 * 60 ≤ seconds)

/-- An especial de animação always has curta length, and a telefilme always longa length. -/
theorem special_curta_telefilm_longa (u a t f : Bool) (s : Nat) :
    (animationSpecial u a t s = true → lengthClass s = .curta) ∧
    (telefilm u f t s = true → lengthClass s = .longa) := by
  constructor <;> intro h <;> simp [animationSpecial, telefilm, lengthClass] at * <;> omega

/-! ## Article 4 -/

/-- Content items of the declaração anual de prioridades. -/
structure Declaration where
  contestsByProgramme : Bool
  openCloseJuryDates : Bool
  amountsByProgramme : Bool
  maxPerProject : Bool
  deriving Repr

/-- Source: DL 25/2018 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The declaration must contain items a) to d). -/
def declarationComplete (d : Declaration) : Bool :=
  d.contestsByProgramme && d.openCloseJuryDates && d.amountsByProgramme && d.maxPerProject

/-- Source: DL 25/2018 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The declaration for year `y` must be published on
the ICA website by 31 December of year `y - 1`. -/
def declarationOnTime (y : Nat) (published : Date) : Bool := decide (published ≤ (⟨y - 1, 12, 31⟩ : Date))

/-! ## Article 8 -/

/-- Source: DL 25/2018 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Each independent producer may benefit from support
for one project per contest (subject to n.ºs 2 ff.). -/
def onePerContest (supportedProjectsInContest : Nat) : Bool := decide (supportedProjectsInContest ≤ 1)

/-- Source: DL 25/2018 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Same project in a cinema contest and an audiovisual
contest: the second support is capped at 50 % of the maximum per project of that contest. -/
def secondSupportOK (second maxPerProjectThere : Cents) : Bool := decide (second * 2 ≤ maxPerProjectThere)

/-- Source: DL 25/2018 [corpo] art. 8 n.º 3 a) (vigor 1900-01-01). Within the cinema programme a project gets at
most one support among the production and coproduction modalities, automatic support (art. 27) excepted; then the
cumulative cap of art. 7 n.º 2 applies. -/
def cinemaCumulationOK (nonAutomaticSupports : Nat) (cumulative cost : Cents) (intlCoprod difficult : Bool) :
    Bool :=
  decide (nonAutomaticSupports ≤ 1) && cumulativeCapOK cumulative cost intlCoprod difficult

/-- Source: DL 25/2018 [corpo] art. 8 n.º 4 b) e c) (vigor 1900-01-01). In the categories of short fiction,
documentaries and short animation, and in finalisation support, a beneficiary may get at most 30 % of the amounts
available. -/
def beneficiaryShareOK (obtained available : Cents) : Bool := decide (obtained * 100 ≤ available * 30)

/-- Source: DL 25/2018 [corpo] art. 8 n.º 5 a), b) e c) (vigor 1900-01-01). Audiovisual production: one project per
director and per producer for each type of work, and with cumulation at most 30 % of the total available; one
project per director in innovation. -/
def audiovisualOK (projectsByDirectorOfType projectsByProducerOfType : Nat) (obtained available : Cents) : Bool :=
  decide (projectsByDirectorOfType ≤ 1) && decide (projectsByProducerOfType ≤ 1) &&
    beneficiaryShareOK obtained available

/-- Source: DL 25/2018 [corpo] art. 8 n.º 8 (vigor 1900-01-01). Adaptations between cinema and television series
get only 50 % of the support provided per project. -/
def adaptationCap (supportPerProject : Cents) (adaptation : Bool) : Cents :=
  if adaptation then supportPerProject / 2 else supportPerProject

/-- Source: DL 25/2018 [corpo] art. 8 n.º 9 (vigor 1900-01-01). Production supports from ICA and other entities that
are State aid may be cumulated only within the limits of art. 7. -/
def stateAidCumulationOK (cumulative cost : Cents) (intlCoprod difficult : Bool) : Bool :=
  publicCapOK cumulative cost && cumulativeCapOK cumulative cost intlCoprod difficult

/-- A ranked audiovisual production project: amount and TV operator. -/
structure Proj where
  amount : Nat
  operator : Nat
  deriving Repr, DecidableEq

/-- Total granted to `op` among the granted projects. -/
def opTotal (granted : List Proj) (op : Nat) : Nat :=
  (granted.filter (fun p => p.operator == op)).foldl (fun s p => s + p.amount) 0

/-- Total granted. -/
def total (granted : List Proj) : Nat := granted.foldl (fun s p => s + p.amount) 0

/-- Source: DL 25/2018 [corpo] art. 8 n.º 6 (vigor 1900-01-01). First pass in ranking order: a project is granted if
it fits the budget and its operator's total stays within 50 % of the amount available for the contest. Returns
granted and skipped projects. -/
def pass1 (budget : Nat) : List Proj → List Proj → List Proj × List Proj
  | [], g => (g, [])
  | p :: ps, g =>
    if total g + p.amount ≤ budget ∧ 2 * (opTotal g p.operator + p.amount) ≤ budget then pass1 budget ps (g ++ [p])
    else let r := pass1 budget ps g; (r.1, p :: r.2)

/-- Source: DL 25/2018 [corpo] art. 8 n.º 7 (vigor 1900-01-01). Remaining amount distributed in ranking order among
the skipped projects, the 50 % limit no longer applying. -/
def pass2 (budget : Nat) : List Proj → List Proj → List Proj
  | [], g => g
  | p :: ps, g => if total g + p.amount ≤ budget then pass2 budget ps (g ++ [p]) else pass2 budget ps g

/-- Source: DL 25/2018 [corpo] art. 8 n.º 6 e 7 (vigor 1900-01-01). Whole allocation of a contest. -/
def allocate (budget : Nat) (ranked : List Proj) : List Proj :=
  let r := pass1 budget ranked []
  pass2 budget r.2 r.1

/-- With a single operator, n.º 6 alone grants 40 of 100; after n.º 7 all three projects are funded and the
operator gets 100 % of the contest. -/
theorem n7_can_neutralize_n6 :
    (pass1 100 [⟨40, 1⟩, ⟨40, 1⟩, ⟨20, 1⟩] []).1 = [⟨40, 1⟩] ∧
    opTotal (allocate 100 [⟨40, 1⟩, ⟨40, 1⟩, ⟨20, 1⟩]) 1 = 100 := by decide

/-! ## Article 11 -/

/-- The candidate. -/
structure Applicant where
  registered : Bool
  supportDefault : Bool
  otherObligationDefault : Bool
  forProfit : Bool
  honourDeclaration : Bool
  recoveryInjunctionPending : Bool
  deriving Repr

/-- The application. -/
structure Application where
  productionProgramme : Bool
  finalisationModality : Bool
  shootingOrAnimationStarted : Bool
  directorUnfinishedPostProdSameType : Bool
  animationWork : Bool
  directorUnfinishedAnimation : Bool
  prohibitedContent : Bool
  otherDocumentsComplete : Bool
  deriving Repr

/-- Source: DL 25/2018 [corpo] art. 11 n.º 7 (vigor 1900-01-01). Grounds of non-admission a) to d): production
projects already shooting (or animating), except finalisation support; director with unfinished post-production
(or animation) of a previously supported project by his fault; prohibited content. -/
def excluded (a : Application) : Bool :=
  (a.productionProgramme && a.shootingOrAnimationStarted && !a.finalisationModality) ||
  (a.productionProgramme && a.directorUnfinishedPostProdSameType) ||
  (a.productionProgramme && a.animationWork && a.directorUnfinishedAnimation) ||
  a.prohibitedContent

/-- Source: DL 25/2018 [corpo] art. 11 n.º 1, 2, 3, 5 e 9 (vigor 1900-01-01). Admissibility, checked at the close of
the application phase (n.º 8): registered, not in default on supports or other obligations, honour declaration
(for-profit and non-profit alike), other documents, no exclusion ground, no pending recovery injunction. -/
def admissible (c : Applicant) (a : Application) : Bool :=
  c.registered && !c.supportDefault && !c.otherObligationDefault && c.honourDeclaration &&
    a.otherDocumentsComplete && !excluded a && !c.recoveryInjunctionPending

/-- Source: DL 25/2018 [corpo] art. 11 n.º 6 (vigor 1900-01-01). Ten business days from notification to prove a
regular tax and social-security situation. -/
def taxProofDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 10

/-- The finalisation exception of n.º 7 a) does not shield from the other grounds. -/
theorem finalisation_not_shielded (a : Application) (h : a.prohibitedContent = true) : excluded a = true := by
  simp [excluded, h]

/-! ## Article 15 -/

/-- Source: DL 25/2018 [corpo] art. 15 n.º 1 c) (vigor 1900-01-01). Force majeure communicated within 24 hours
(times in hours). -/
def forceMajeureInTime (eventHour commHour : Nat) : Bool := decide (commHour ≤ eventHour + 24)

/-- Source: DL 25/2018 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Within one year after leaving office a juror may
not work for, or provide services to, an entity that benefited from support decided with his jury's intervention. -/
def coolingOffBars (left work : Date) (entityBenefited : Bool) : Bool :=
  entityBenefited && decide (work < addMonths left 12)

/-- Source: DL 25/2018 [corpo] art. 15 n.º 4 (vigor 1900-01-01). A juror may never participate in a project that
benefited from support decided with his jury's intervention (no time limit). -/
def participationBars (projectBenefited : Bool) : Bool := projectBenefited

/-- After the cooling-off year the n.º 3 bar lifts, while the n.º 4 bar on participating in a supported project
remains. -/
theorem participation_outlives_cooling_off (left work : Date) (h : addMonths left 12 ≤ work) :
    coolingOffBars left work true = false ∧ participationBars true = true := by
  simp [coolingOffBars, participationBars]
  show ¬ (work.key < (addMonths left 12).key)
  exact Nat.not_lt.mpr h

/-! ## Article 16 -/

/-- Source: DL 25/2018 [corpo] art. 16 n.º 4 (vigor 1900-01-01). ICA may dispense with the written contract (a
written acceptance sufficing) when the support is ≤ 10 000 € paid in a single instalment after the project's
execution is shown. -/
def contractDispensable (amount : Cents) (singleInstalment afterExecution : Bool) : Bool :=
  decide (amount ≤ 1000000) && singleInstalment && afterExecution

/-- Source: DL 25/2018 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Each instalment is paid only if the work plan is met,
the tax and social-security situation is verified, accounts are documented and the honour declaration of art. 17
n.º 1 d) is delivered. -/
def instalmentPayable (planMet taxSSRegular accountsDocumented wageDeclaration : Bool) : Bool :=
  planMet && taxSSRegular && accountsDocumented && wageDeclaration

/-! ## Article 17 -/

/-- Source: DL 25/2018 [corpo] art. 17 n.º 4 (vigor 1900-01-01). Day of acceptance of the minuta: express acceptance,
or the fifth day after notification without complaint (whichever is first); with a complaint only express
acceptance. Day kind `c`. -/
def acceptanceDay (c : Nat → Bool) (notified : Nat) (express : Option Nat) (complained : Bool) : Option Nat :=
  let tacit := addC c notified 5
  match express, complained with
  | some d, false => some (min d tacit)
  | some d, true => some d
  | none, false => some tacit
  | none, true => none

/-- Source: DL 25/2018 [corpo] art. 17 n.º 1 a) (vigor 1900-01-01). The contract must be signed within 30 days of
acceptance of the minuta, on pain of lapse of the right to the support. -/
def signingDeadline (c : Nat → Bool) (accepted : Nat) : Nat := addC c accepted 30

/-- Source: DL 25/2018 [corpo] art. 17 n.º 1 a) e n.º 4 (vigor 1900-01-01). The right to support lapses if the
contract is not signed by the deadline (none if the minuta is not accepted). -/
def supportLapsed (c : Nat → Bool) (notified : Nat) (express : Option Nat) (complained : Bool) (signed : Nat) :
    Option Bool :=
  (acceptanceDay c notified express complained).map (fun a => decide (signingDeadline c a < signed))

/-- Without complaint, the signing deadline is never later than 35 counted days after notification. -/
theorem deadline_le_35 (c : Nat → Bool) (n : Nat) (e : Option Nat) (a : Nat)
    (h : acceptanceDay c n e false = some a) : signingDeadline c a ≤ addC c n 35 := by
  have ha : a ≤ addC c n 5 := by
    cases e with
    | none => simp [acceptanceDay] at h; omega
    | some d => simp [acceptanceDay] at h; omega
  have := addC_mono_s c ha 30
  simpa [signingDeadline, ← addC_add] using this

/-- With continuous counting and no express acceptance, the contract is due exactly 35 days after notification. -/
theorem tacit_continuous (n : Nat) :
    (acceptanceDay (fun _ => true) n none false).map (signingDeadline (fun _ => true)) = some (n + 35) := by
  simp [acceptanceDay, signingDeadline, addC_all]

/-! ## Article 21 -/

/-- Breaches covered by art. 21. -/
inductive Breach
  | noClarification | falseDeclaration | misuse | wageArrears | nonDelivery | art20Breach
  deriving DecidableEq, Repr

/-- Consequences of a breach. -/
structure Sanction where
  exclusion : Bool
  revocation : Bool
  refund : Bool
  banYears : Nat
  banWhileArrears : Bool
  suspensionPossible : Bool
  deriving DecidableEq, Repr

/-- Source: DL 25/2018 [corpo] art. 21 n.º 1 a 4 (vigor 1900-01-01). Sanction by breach and by status (candidate or
beneficiary): no clarification → exclusion (candidate) or revocation and refund (beneficiary), 2-year ban; false
declarations or misuse → revocation, refund, exclusion, 5-year ban; wage arrears → possible suspension of
payments and ban while they last; non-delivery or breach of art. 20 → revocation and refund. -/
def sanction (b : Breach) (beneficiary : Bool) : Sanction :=
  match b with
  | .noClarification => ⟨!beneficiary, beneficiary, beneficiary, 2, false, false⟩
  | .falseDeclaration | .misuse => ⟨true, beneficiary, beneficiary, 5, false, false⟩
  | .wageArrears => ⟨false, false, false, 0, true, true⟩
  | .nonDelivery | .art20Breach => ⟨false, true, true, 0, false, false⟩

/-- Ban when several breaches concur (reading: the longest applies). -/
def banYears (bs : List Breach) (beneficiary : Bool) : Nat :=
  bs.foldl (fun m b => max m (sanction b beneficiary).banYears) 0

/-- Source: DL 25/2018 [corpo] art. 21 n.º 5 (vigor 1900-01-01). Default interest at the legal rate (milli-percent
per year) from receipt of each instalment: list of (amount, days since receipt). Exact, in units of
10⁻⁵ cent · day / 365. -/
def interestScaled (legalRate : Rate) (instalments : List (Cents × Nat)) : Int :=
  instalments.foldl (fun s (a, d) => s + a * legalRate * d) 0

/-- Source: DL 25/2018 [corpo] art. 21 n.º 5 (vigor 1900-01-01). Amount to refund, rounded down to the cent:
the instalments plus default interest. -/
def refundDue (legalRate : Rate) (instalments : List (Cents × Nat)) : Cents :=
  instalments.foldl (fun s (a, _) => s + a) 0 + interestScaled legalRate instalments / (100000 * 365)

/-- The 5-year ban is the most severe: for any concurring breaches the ban is at most 5 years, and a false
declaration always triggers it, whatever else concurs. -/
theorem ban_bounds (bs : List Breach) (ben : Bool) :
    banYears bs ben ≤ 5 ∧ banYears (bs ++ [.falseDeclaration]) ben = 5 := by
  have key : ∀ (l : List Breach) (m : Nat), m ≤ 5 →
      l.foldl (fun m b => max m (sanction b ben).banYears) m ≤ 5 := by
    intro l
    induction l with
    | nil => intro m h; simpa using h
    | cons b l ih =>
      intro m h; apply ih
      cases b <;> simp [sanction] <;> omega
  refine ⟨key bs 0 (by omega), ?_⟩
  simp only [banYears, List.foldl_append, List.foldl_cons, List.foldl_nil]
  have := key bs 0 (by omega)
  revert this
  generalize List.foldl (fun m b => max m (sanction b ben).banYears) 0 bs = x
  intro hx; show max x 5 = 5; omega

/-! ## Article 22 -/

/-- Source: DL 25/2018 [corpo] art. 22 n.º 1 (vigor 1900-01-01). New-talent quotas: ≥ 15 % of the amount available
for production in categories a), c) and e) of art. 24 n.º 1, and ≥ 50 % of that for category b). -/
def newTalentQuotaOK (availACE newACE availB newB : Cents) : Bool :=
  decide (availACE * 15 ≤ newACE * 100) && decide (availB ≤ newB * 2)

/-- A director's filmography: fiction features and all other works. -/
structure Filmography where
  fictionFeatures : Nat
  otherWorks : Nat
  deriving Repr, DecidableEq

/-- Source: DL 25/2018 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Reading A: no work at all, or exactly one work,
which is a fiction feature. -/
def eligibleA (f : Filmography) : Bool :=
  (f.fictionFeatures + f.otherWorks == 0) || (f.fictionFeatures == 1 && f.otherWorks == 0)

/-- Source: DL 25/2018 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Reading B: no work at all, or exactly one fiction
feature (any number of other works). -/
def eligibleB (f : Filmography) : Bool :=
  (f.fictionFeatures + f.otherWorks == 0) || f.fictionFeatures == 1

/-- Source: DL 25/2018 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Reading C: "qualquer obra" read as any fiction
feature, so at most one fiction feature. -/
def eligibleC (f : Filmography) : Bool := decide (f.fictionFeatures ≤ 1)

/-- Finding that depends on the reading: if «qualquer obra» is a work of any category (reading A),
one short film excludes and one fiction feature does not. Reading C has no such effect. -/
theorem newTalent_not_monotone_A :
    eligibleA ⟨0, 1⟩ = false ∧ eligibleA ⟨1, 0⟩ = true := by decide

/-- The same finding under reading B: one short film excludes, while a fiction feature plus any
number of other works does not. -/
theorem newTalent_not_monotone_B (k : Nat) :
    eligibleB ⟨0, 1⟩ = false ∧ eligibleB ⟨1, k⟩ = true := by simp [eligibleB]

/-- Reading C is monotone: fewer works never lose eligibility, and it contains both literal readings. -/
theorem readingC_coherent (f g : Filmography) (h : g.fictionFeatures ≤ f.fictionFeatures) :
    (eligibleC f = true → eligibleC g = true) ∧ (eligibleA f = true → eligibleC f = true) ∧
    (eligibleB f = true → eligibleC f = true) := by
  refine ⟨?_, ?_, ?_⟩ <;> intro h1 <;> simp [eligibleA, eligibleB, eligibleC] at * <;> omega

/-! ## Articles 23, 24 and 32 -/

/-- Source: DL 25/2018 [corpo] art. 23 n.º 1 a) (vigor 1900-01-01). Writing/development plan of cinema works: at
least three projects of at least three different authorships, or, for animation, at least two projects of different
authorship (authorship ids per project). -/
def cinemaPlanOK (animation : Bool) (authorships : List Nat) : Bool :=
  let need := if animation then 2 else 3
  decide (need ≤ authorships.length) && decide (need ≤ authorships.eraseDups.length)

/-- Source: DL 25/2018 [corpo] art. 32 n.º 1 a) (vigor 1900-01-01). Same composition rule for audiovisual and
multimedia plans. -/
def avPlanOK (animation : Bool) (authorships : List Nat) : Bool := cinemaPlanOK animation authorships

/-- Source: DL 25/2018 [corpo] art. 23 n.º 2 b) (vigor 1900-01-01). Plan support to the independent producer for at
most three years (months). -/
def cinemaPlanPeriodOK (months : Nat) : Bool := decide (months ≤ 36)

/-- Source: DL 25/2018 [corpo] art. 32 n.º 2 b) (vigor 1900-01-01). Audiovisual plan support for at most three years. -/
def avPlanPeriodOK (months : Nat) : Bool := decide (months ≤ 36)

/-- Source: DL 25/2018 [corpo] art. 32 n.º 3 c) (vigor 1900-01-01). Maximum period of singular-project support:
18 months for audiovisual; none stated for cinema (art. 23 n.º 3 c)). -/
def singularPeriodMonths (audiovisual : Bool) : Option Nat := if audiovisual then some 18 else none

/-- Source: DL 25/2018 [corpo] art. 23 n.º 3 b) (vigor 1900-01-01). Writer or director of a selected singular cinema
project names an independent producer within 20 business days of notification. -/
def cinemaProducerDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 20

/-- Source: DL 25/2018 [corpo] art. 32 n.º 3 b) (vigor 1900-01-01). Same 20 business days for audiovisual projects. -/
def avProducerDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 20

/-- Source: DL 25/2018 [corpo] art. 23 n.º 2 c) e n.º 3 d) (vigor 1900-01-01). A new candidacy to the same modality
only after conclusion of the previously supported plan or project. -/
def mayReapply (previousSupported previousConcluded : Bool) : Bool := !previousSupported || previousConcluded

/-- Source: DL 25/2018 [corpo] art. 32 n.º 2 c) e n.º 3 d) (vigor 1900-01-01). Same rule for audiovisual. -/
def avMayReapply (previousSupported previousConcluded : Bool) : Bool := !previousSupported || previousConcluded

/-- Categories of cinema production support. -/
inductive Category | longaFiccao | curtaFiccao | documentario | longaAnimacao | curtaAnimacao
  deriving DecidableEq, Repr

/-- Applicant roles. -/
inductive Role | director | independentProducer | other
  deriving DecidableEq, Repr

/-- Source: DL 25/2018 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Directors or independent producers may apply. -/
def mayApply24 (r : Role) : Bool := r != .other

/-- Source: DL 25/2018 [corpo] art. 24 n.º 3 (vigor 1900-01-01). When the director is the proponent, he names an
independent producer within 20 business days of notification. -/
def directorProducerDeadline (C : Cal) (r : Role) (notified : Nat) : Option Nat :=
  if r == .director then some (addC C.biz notified 20) else none

/-- Source: DL 25/2018 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Categories of the 15 % quota (a, c, e) and of the
50 % quota (b); longas de animação (d) carry no quota. -/
def quotaPct : Category → Option Nat
  | .longaFiccao | .documentario | .curtaAnimacao => some 15
  | .curtaFiccao => some 50
  | .longaAnimacao => none

/-- The animation plan requirement is weaker than the general one. -/
theorem animation_plan_weaker (l : List Nat) (h : cinemaPlanOK false l = true) : cinemaPlanOK true l = true := by
  simp [cinemaPlanOK] at *; omega

/-! ## Article 27 -/

/-- Source: DL 25/2018 [corpo] art. 27 n.º 2 a) (vigor 1900-01-01). Box-office automatic support: independent
producer of a national feature with at least the minimum number of spectators (fixed yearly by ICA) in 12 months. -/
def boxOfficeEligible (independentProducer feature : Bool) (spectators12m minimum : Nat) : Bool :=
  independentProducer && feature && decide (minimum ≤ spectators12m)

/-- Source: DL 25/2018 [corpo] art. 27 n.º 2 b) (vigor 1900-01-01). Festival automatic support: independent producer
of a prize-winning work. -/
def festivalEligible (independentProducer prize : Bool) : Bool := independentProducer && prize

/-- Source: DL 25/2018 [corpo] art. 27 n.º 3 (vigor 1900-01-01). The support lapses unless the new work (short or
feature) is named within two years (start date as input: not stated). -/
def automaticLapsed (start named : Date) : Bool := decide (addMonths start 24 < named)

/-! ## Articles 29, 30 and 40 -/

/-- Origin of a work. -/
inductive Origin | national | european | other
  deriving DecidableEq, Repr

/-- Source: DL 25/2018 [corpo] art. 29 b) (vigor 1900-01-01). Wide reading of "menos difundidas": any work whose
distribution in Portugal is below 5 % of market share (milli-percent). -/
def lessDiffusedWide (_o : Origin) (share : Rate) : Bool := decide (share < 5000)

/-- Source: DL 25/2018 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Narrow reading: national and European works always,
works of other countries only below 5 %. -/
def lessDiffusedNarrow (o : Origin) (share : Rate) : Bool := o != .other || decide (share < 5000)

/-- Source: DL 25/2018 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Exhibitors executing (or proposing) a programming
plan meeting the regulatory conditions. -/
def exhibitionEligible (exhibitor planMeetsRegulation : Bool) : Bool := exhibitor && planMeetsRegulation

/-- Source: DL 25/2018 [corpo] art. 40 n.º 2 (vigor 1900-01-01). Alternative circuits: non-profit legal persons with a
programming of at least the minimum number of projections of eligible works and the minimum share of national or
Portuguese-language works (thresholds by regulation, shares in milli-percent). -/
def alternativeEligible (nonProfit : Bool) (projections minProjections : Nat) (ptShare minPtShare : Rate) : Bool :=
  nonProfit && decide (minProjections ≤ projections) && decide (minPtShare ≤ ptShare)

/-- The two readings differ exactly on national or European works at or above 5 %. -/
theorem diffusion_readings_differ (o : Origin) (s : Rate) :
    lessDiffusedWide o s ≠ lessDiffusedNarrow o s ↔ (o ≠ .other ∧ 5000 ≤ s) := by
  cases o <;> simp [lessDiffusedWide, lessDiffusedNarrow] <;> omega

/-! ## Article 33 -/

/-- Source: DL 25/2018 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Admission: the project secures 20 % of the budget and
presents a contract by which a TV operator undertakes to broadcast the work. -/
def avProductionAdmissible (secured budget : Cents) (tvContract : Bool) : Bool :=
  decide (budget * 20 ≤ secured * 100) && tvContract

/-- Source: DL 25/2018 [corpo] art. 33 n.º 2 e 3 (vigor 1900-01-01). A coproducing operator: the contract must
separate coproduction and broadcasting-rights values and the work must remain an independent production. -/
def coproductionOK (operatorCoproduces valuesSeparated stillIndependent : Bool) : Bool :=
  !operatorCoproduces || (valuesSeparated && stillIndependent)

/-- Source: DL 25/2018 [corpo] art. 33 n.º 4 (vigor 1900-01-01). Exclusive national broadcasting rights ceded for at
most seven years. -/
def rightsCessionOK (exclusive : Bool) (months : Nat) : Bool := !exclusive || decide (months ≤ 7 * 12)

/-! ## Article 49 -/

/-- Source: DL 25/2018 [corpo] art. 49 n.º 6 (vigor 1900-01-01). Registration may be refused only if the request is
incomplete or the documents suggest falsity or nonconformity. -/
def mayRefuseRegistration (incomplete suspicious : Bool) : Bool := incomplete || suspicious

/-- Source: DL 25/2018 [corpo] art. 49 n.º 2 a 4 (vigor 1900-01-01). Documents required by kind of applicant. -/
def registrationDocsOK (forProfit legalPerson commercialCert ircDecl statutes idDocs : Bool) : Bool :=
  if !legalPerson then idDocs else if forProfit then commercialCert && ircDecl else statutes

/-- Source: DL 25/2018 [corpo] art. 49 n.º 7 (vigor 1900-01-01). Changes must be communicated within 10 days of their
occurrence, on pain of lapse of the registration (day kind `c`). -/
def registrationLapsed (c : Nat → Bool) (changed communicated : Nat) : Bool :=
  decide (addC c changed 10 < communicated)

/-! ## Article 58 -/

/-- Source: DL 25/2018 [corpo] art. 58 n.º 3 e 4 (vigor 1900-01-01). End of a provisional registration of six months
renewed `k` times for equal periods, each renewal running from the end of the previous one. -/
def provisionalExpiry (start : Date) : Nat → Date
  | 0 => addMonths start 6
  | k + 1 => addMonths (provisionalExpiry start k) 6

/-- Source: DL 25/2018 [corpo] art. 58 n.º 3 (vigor 1900-01-01). A provisional registration lapses if neither
converted nor renewed within its validity. -/
def provisionalLapsed (start : Date) (renewals : Nat) (converted : Bool) (today : Date) : Bool :=
  !converted && decide (provisionalExpiry start renewals < today)

/-- Source: DL 25/2018 [corpo] art. 58 n.º 5 (vigor 1900-01-01). Cancellation on extinction of the registered rights
or charges, or by final judicial decision. -/
def cancelled (rightsExtinct finalJudgment : Bool) : Bool := rightsExtinct || finalJudgment

/-- Renewals drift: from 31 August 2026, one renewal ends on 28 August 2027, three days before twelve months. -/
theorem renewal_drift :
    provisionalExpiry ⟨2026, 8, 31⟩ 1 = ⟨2027, 8, 28⟩ ∧ addMonths ⟨2026, 8, 31⟩ 12 = ⟨2027, 8, 31⟩ := by decide

end Law.Acts.DL_25_2018.P007
