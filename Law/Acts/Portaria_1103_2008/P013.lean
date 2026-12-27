import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 1103/2008, batch 013: the INOV measures (INOV-JOVEM, INOV Contacto, INOV Vasco da Gama, INOV-ART)

## Articles formalized
* [decreto] art. 11: period of validity (day after publication on 2008-10-02, until 2013-12-31).
* [anexo] (Anexo I, INOV-JOVEM) arts. 4, 5, 6, 8, 9, 10, 11, 12: recipients, beneficiary PME (size and CAE
  codes), promoters, application deadlines, stage profile, eligible expenses, public share, payment schedule.
* [anexo3] (Anexo II, INOV Contacto) arts. 4, 7, 9: recipients, duration and phases, eligible expenses.
* [anexo4] (Anexo III, INOV Vasco da Gama) arts. 4, 6, 7, 9: recipients, annual selection caps, phase lengths,
  eligible expenses.
* [anexo5] (Anexo IV, INOV-ART) arts. 4, 5-A, 7-A, 7-B, 7-C, 8, 10, 14: recipients and exclusions, documentation
  deadline, hearing periods, eliminatory selection, 50/50 ranking, acceptance period, stage duration, grants,
  reports.

## Modelling choices and readings
* "há mais de um ano à data de início das candidaturas" (anexo5 art. 4 n.º 1 a)) is counted from the
  day the legal residence began to that date, from date to date (DL 47344/1966 [anexo] art. 279 c)):
  from the day after the one on which the year ends.
* Money is `Cents`; percentages of the IAS are kept exact by comparing in units of 10⁻⁵ cent
  (`cents * 100000` against `ias * rate`, rate in milli-percent). The IAS is a parameter.
* Working-day and day periods are counts given as inputs (no holiday calendar); "no prazo de N dias" means the count
  from the stated trigger is at most N.
* Judgment terms ("motivos justificados", "experiência internacional significativa", "potencial de
  internacionalização", the despacho adding areas or sectors) are `Bool` inputs.
* CAE codes (anexo art. 5) are given as the 5-digit subclass; division, group and class are its first 2, 3, 4 digits.
* Anexo art. 10 n.º 2 d): the 12,5 % IAS ceiling sits after the alternative "ou ... um subsídio de transporte". Reading
  A applies it to both the collective-transport cost and the transport subsidy; reading B only to the subsidy.
  `transport_readings_differ` gives the cases (collective cost above 12,5 % IAS).
* Anexo art. 11 n.º 2: "majorada nos seguintes valores" 20 % / 10 %. Reading A (used): percentage points added to
  the 60 % (max 90 %); reading B: a relative increase of the 60 %. `share_readings_differ`.
  The public share is computed on the bolsa of art. 10 n.º 1 (2 × IAS), not on a higher amount paid under n.º 5.
* Anexo art. 12: remainder after closing is `max 0 (due − advances)`; recovery of overpayments is not in this article.
* Anexo5 art. 4 n.º 1 b): "maiores de idade" uses the age of majority as a parameter (`majorityAge`).
* The act is spent: by [decreto] art. 11 it was in force only until 2013-12-31 (`notInForceAfter2013`). The rules are
  formalized as they stood; the expiry is not a triage reason here because each article carries a computable rule.

## Findings
none.

## Notes (not findings)
* Anexo art. 5 n.º 1: tourism alínea f) lists division 79 and group 771, both already inside "divisões ... 69 a 82" of
  alínea g) (`tourism_79_771_redundant`). Only the declared-tourism classes (9004, 9311, 9313, 9321, 9329, subclass
  86905) add anything (`tourism_interest_matters`). Redundant, harmless.
* Anexo art. 10 n.º 3 calls the 30 % orientador compensation a "limite" after fixing the 20 % as a "valor mensal";
  read as a fixed value in both cases.
* Anexo art. 12 n.º 1 b): the second 40 % advance needs paid expenses of only 80 % of the first advance, i.e. 32 % of the
  approved support (`second_advance_threshold`), so 80 % can be advanced against 32 % spent. A design choice.
* Anexo3 art. 9 n.º 1 b) adds the alínea a) items abroad, including the meal subsidy, while b) i) says the lodging
  subsidy "inclui o subsídio de refeição"; read as no double meal subsidy abroad.
* Anexo5 art. 7-C: silence for five days only makes the award lapse (n.º 4), while an express refusal excludes the
  candidate from the edition (n.º 5) (`silence_milder_than_refusal`). Practical effect within a closed edition is small.
* Anexo5 art. 14 n.º 1 covers stages of three months and of more than three months; a stage reduced below three months
  under art. 8 n.º 9 falls under neither alínea (`reduced_stage_no_report`). Art. 8 n.º 2 sets three months as the
  minimum, so this arises only after a DGArtes reduction.

## Left out
* Organisational content: duties of promoters (anexo art. 6 n.º 3), orientador tasks (art. 9 n.º 7), AICEP/DGArtes
  disclaimers and placement powers, pre-selection criteria (anexo5 art. 7-A n.º 1 b)), funding sources.
* The annex of qualification areas (anexo art. 4 n.º 4) is an input (`areaInAnnex`).
-/

namespace Law.Acts.Portaria_1103_2008.P013

open Law

/-! ## Generic helper -/

/-- If every entry is at most `c`, the sum is at most `c · length`. -/
theorem sum_le_of_all_le (c : Nat) : ∀ l : List Nat, (∀ x ∈ l, x ≤ c) → l.sum ≤ c * l.length
  | [], _ => by simp
  | x :: xs, h => by
    have hx := h x (by simp)
    have ih := sum_le_of_all_le c xs (fun y hy => h y (by simp [hy]))
    simp only [List.sum_cons, List.length_cons, Nat.mul_succ]
    omega

/-- `amount` (cents) is at most `r` milli-percent of the IAS (exact). -/
def withinIas (amount ias : Cents) (r : Rate) : Bool := decide (amount * 100000 ≤ ias * r)

/-! ## [decreto] art. 11: period of validity -/

/-- Publication date in the DR (DR n.º 191/2008, Série I, 2008-10-02). -/
def publication : Date := ⟨2008, 10, 2⟩

/-- Source: Portaria 1103/2008 [decreto] art. 11 (vigor 2011-03-17). Entry into force the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: Portaria 1103/2008 [decreto] art. 11 (vigor 2011-03-17). Last day of validity: 31 December 2013. -/
def lastDay : Date := ⟨2013, 12, 31⟩

/-- Source: Portaria 1103/2008 [decreto] art. 11 (vigor 2011-03-17). The portaria is in force on `d`. -/
def inForce (d : Date) : Bool := decide (entryIntoForce ≤ d) && decide (d ≤ lastDay)

theorem entryIntoForce_eq : entryIntoForce = ⟨2008, 10, 3⟩ := by decide +kernel

/-- Nothing in the portaria applies after 2013. -/
theorem notInForceAfter2013 (d : Date) (h : 2014 ≤ d.y) : inForce d = false := by
  simp only [inForce, lastDay, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right
  show ¬ (d.y * 10000 + d.m * 100 + d.d ≤ 2013 * 10000 + 12 * 100 + 31)
  omega

/-! ## [anexo] INOV-JOVEM -/

/-- Inputs about a young candidate to INOV-JOVEM. -/
structure JovemCandidate where
  notEmployed : Bool
  availableForWork : Bool
  activelySeeking : Bool
  /-- registration at a job centre or own declaration -/
  seekingProven : Bool
  ageAtStageStart : Nat
  disabled : Bool
  higherEducationDiploma : Bool
  /-- area listed in the annex of the regulation (n.º 4) -/
  areaInAnnex : Bool
  /-- area added by despacho of the Minister on IEFP proposal (n.º 5) -/
  areaByDespacho : Bool

/-- Source: Portaria 1103/2008 [anexo] art. 4 n.º 2 (vigor 1900-01-01). "Desempregado": not employed, available,
actively seeking, proven by job-centre registration or own declaration. -/
def JovemCandidate.unemployed (c : JovemCandidate) : Bool :=
  c.notEmployed && c.availableForWork && c.activelySeeking && c.seekingProven

/-- Source: Portaria 1103/2008 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Cumulative requirements: unemployed, at most
35 at stage start (lifted for disabled persons, n.º 3), higher-education diploma in an eligible area (n.ºs 4-5). -/
def JovemCandidate.eligible (c : JovemCandidate) : Bool :=
  c.unemployed && (c.disabled || decide (c.ageAtStageStart ≤ 35)) && c.higherEducationDiploma
    && (c.areaInAnnex || c.areaByDespacho)

/-- For a disabled candidate, age plays no role (n.º 3). -/
theorem disabled_age_irrelevant (c : JovemCandidate) (h : c.disabled = true) (a : Nat) :
    ({ c with ageAtStageStart := a } : JovemCandidate).eligible = c.eligible := by
  simp [JovemCandidate.eligible, JovemCandidate.unemployed, h]

/-- Source: Portaria 1103/2008 [anexo] art. 5 n.º 1 (vigor 1900-01-01). CAE Rev. 3 activities eligible, given the
5-digit subclass; `tourismInterest` = activity declared of interest for tourism (alínea f)). -/
def caeEligible (sub : Nat) (tourismInterest : Bool) : Bool :=
  let dv := sub / 1000
  let grp := sub / 100
  let cls := sub / 10
  -- a) to d)
  (decide (1 ≤ dv ∧ dv ≤ 3)) || (decide (5 ≤ dv ∧ dv ≤ 33)) || (decide (41 ≤ dv ∧ dv ≤ 43))
    || (decide (45 ≤ dv ∧ dv ≤ 47))
  -- e)
    || grp == 494
  -- f)
    || dv == 55 || dv == 56 || dv == 79 || grp == 771
    || (tourismInterest && ([9004, 9311, 9313, 9321, 9329].contains cls || sub == 86905))
  -- g)
    || otherServices sub
where
  /-- alínea g) -/
  otherServices (sub : Nat) : Bool :=
    let dv := sub / 1000
    let grp := sub / 100
    [58, 59, 62, 63, 68].contains dv || decide (69 ≤ dv ∧ dv ≤ 82)
      || [381, 382, 601, 662, 812].contains grp

/-- Division 79 and group 771 of alínea f) are already inside alínea g). -/
theorem tourism_79_771_redundant (sub : Nat) (h : sub / 1000 = 79 ∨ sub / 100 = 771) :
    caeEligible.otherServices sub = true := by
  simp only [caeEligible.otherServices, Bool.or_eq_true, decide_eq_true_eq]
  left; right
  omega

/-- The declaration of tourism interest matters, e.g. for class 9004 (subclass 90040). -/
theorem tourism_interest_matters : caeEligible 90040 false = false ∧ caeEligible 90040 true = true := by decide

/-- Source: Portaria 1103/2008 [anexo] art. 5 (vigor 1900-01-01). Beneficiary PME: at most 250 persons and an
eligible CAE activity (n.º 1), or another sector admitted by despacho on IEFP proposal (n.º 2). -/
def beneficiaryPME (persons sub : Nat) (tourismInterest otherSectorByDespacho : Bool) : Bool :=
  decide (persons ≤ 250) && (caeEligible sub tourismInterest || otherSectorByDespacho)

/-- Kinds of promoter. -/
inductive PromoterKind
  | pme
  | nonProfitOrPublic
  deriving DecidableEq, Repr

/-- Source: Portaria 1103/2008 [anexo] art. 6 n.ºs 1-2 (vigor 1900-01-01). A PME promoter must be a beneficiary PME of
art. 5 n.º 1; a non-profit or public promoter must apply to organise at least 10 stages in beneficiary firms. -/
def isPromoter (k : PromoterKind) (isArt5Pme appliesForStages : Bool) (stagesApplied : Nat) : Bool :=
  match k with
  | .pme => isArt5Pme && appliesForStages
  | .nonProfitOrPublic => appliesForStages && decide (10 ≤ stagesApplied)

/-- Source: Portaria 1103/2008 [anexo] art. 8 n.º 2 b) (vigor 1900-01-01). IEFP decides within 30 working days of the
application. -/
def decisionTimely (workingDaysSinceApplication : Nat) : Bool := decide (workingDaysSinceApplication ≤ 30)

/-- Source: Portaria 1103/2008 [anexo] art. 8 n.ºs 3-4 (vigor 1900-01-01). Deadline (working days from signature of the
acknowledgement of receipt of the approval) to return the signed acceptance: 15, or a longer period authorised by
IEFP for justified reasons. -/
def acceptanceDeadline (justified authorised : Bool) (extendedTo : Nat) : Nat :=
  if justified && authorised then max 15 extendedTo else 15

/-- Source: Portaria 1103/2008 [anexo] art. 8 n.ºs 3-4 (vigor 1900-01-01). The acceptance is returned in time. -/
def acceptanceTimely (wd : Nat) (justified authorised : Bool) (extendedTo : Nat) : Bool :=
  decide (wd ≤ acceptanceDeadline justified authorised extendedTo)

theorem acceptanceDeadline_ge (j a : Bool) (e : Nat) : 15 ≤ acceptanceDeadline j a e := by
  unfold acceptanceDeadline; split <;> omega

/-- Source: Portaria 1103/2008 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Stage length in months, including one month of
holidays. -/
def stageMonths : Nat := 12
/-- Source: Portaria 1103/2008 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Holiday month included in the stage. -/
def holidayMonths : Nat := 1

/-- Inputs describing one INOV-JOVEM stage. -/
structure JovemStage where
  months : Nat
  curricular : Bool
  /-- training contract signed with the beneficiary PME and visado by IEFP -/
  contractVisado : Bool
  orientadorDesignated : Bool
  /-- trainees in the charge of this stage's orientador -/
  orientadorLoad : Nat

/-- Source: Portaria 1103/2008 [anexo] art. 9 n.ºs 1-4, 6 (vigor 1900-01-01). A stage conforms: 12 months, not
curricular, contract visado by IEFP, an orientador designated who has at most three trainees. -/
def JovemStage.conforms (s : JovemStage) : Bool :=
  s.months == stageMonths && !s.curricular && s.contractVisado && s.orientadorDesignated
    && decide (s.orientadorLoad ≤ 3)

/-- With at most three trainees each, `o` orientadores cover at most `3·o` trainees. -/
theorem orientadores_needed (loads : List Nat) (h : ∀ x ∈ loads, x ≤ 3) :
    loads.sum ≤ 3 * loads.length := sum_le_of_all_le 3 loads h

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Monthly stage grant: twice the IAS. -/
def jovemBolsa (ias : Cents) : Cents := 2 * ias

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 2 b)-d) (vigor 1900-01-01). Months for which meal, lodging and
transport support are eligible. -/
def ancillaryMonths : Nat := 11

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 2 c) (vigor 1900-01-01). Lodging subsidy condition: stage at 50 km or
more from residence, or no collective transport compatible with the stage hours. -/
def lodgingEligible (distanceKm : Nat) (compatibleTransport : Bool) : Bool :=
  decide (50 ≤ distanceKm) || !compatibleTransport

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 2 c) (vigor 1900-01-01). Monthly lodging subsidy, in 10⁻⁵ cent:
the claim, capped at 30 % of the IAS, if eligible. -/
def lodgingSubsidy (ias claim : Cents) (distanceKm : Nat) (compatibleTransport : Bool) : Int :=
  if lodgingEligible distanceKm compatibleTransport then min (claim * 100000) (ias * 30000) else 0

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 2 d) (vigor 1900-01-01). Monthly transport support, in 10⁻⁵ cent,
reading A: only without lodging subsidy; collective cost or (if collective transport impossible) a subsidy, both
capped at 12,5 % IAS. -/
def transportA (ias cost : Cents) (receivesLodging : Bool) : Int :=
  if receivesLodging then 0 else min (cost * 100000) (ias * 12500)

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 2 d) (vigor 1900-01-01). Reading B: the 12,5 % IAS cap applies only
to the subsidy paid when collective transport cannot be used. -/
def transportB (ias cost : Cents) (receivesLodging collectivePossible : Bool) : Int :=
  if receivesLodging then 0
  else if collectivePossible then cost * 100000 else min (cost * 100000) (ias * 12500)

theorem transport_readings_differ (ias cost : Cents) :
    transportA ias cost false ≠ transportB ias cost false true ↔ ias * 12500 < cost * 100000 := by
  simp only [transportA, transportB, ite_false, ite_true, Bool.false_eq_true]
  unfold Cents at *
  constructor
  · intro h; apply Classical.byContradiction; intro h'; apply h; omega
  · intro h; omega

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Monthly orientador compensation per trainee,
in 10⁻⁵ cent: 20 % of the IAS, 30 % for a disabled trainee. -/
def orientadorCompensation (ias : Cents) (disabledTrainee : Bool) : Int :=
  ias * (if disabledTrainee then 30000 else 20000)

/-- Source: Portaria 1103/2008 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Compensation to art. 6 n.º 2 promoters:
225 euros per approved stage. -/
def promoterCompensation (approvedStages : Nat) : Cents := 22500 * approvedStages

/-- Source: Portaria 1103/2008 [anexo] art. 11 n.ºs 1-2 (vigor 1900-01-01). Public share of the bolsa in milli-percent,
reading A: 60 % plus 20 points (disabled trainee) plus 10 points (under-represented gender). -/
def publicShareA (disabled genderInsertion : Bool) : Rate :=
  60000 + (if disabled then 20000 else 0) + (if genderInsertion then 10000 else 0)

/-- Reading B of art. 11 n.º 2: the majorations increase the 60 % share relatively. -/
def publicShareB (disabled genderInsertion : Bool) : Rate :=
  60000 * (100 + (if disabled then 20 else 0) + (if genderInsertion then 10 else 0)) / 100

theorem publicShareA_le (d g : Bool) : 60000 ≤ publicShareA d g ∧ publicShareA d g ≤ 90000 := by
  cases d <;> cases g <;> decide

theorem share_readings_differ :
    publicShareA true false = 80000 ∧ publicShareB true false = 72000 ∧
    publicShareA true true = 90000 ∧ publicShareB true true = 78000 := by decide

/-- Source: Portaria 1103/2008 [anexo] art. 11 (vigor 1900-01-01). Monthly public funding, in 10⁻⁵ cent: the share of
the art. 10 n.º 1 bolsa (2 × IAS) plus, in full, the art. 10 n.ºs 2, 3 and 6 expenses (`fullyFunded`, 10⁻⁵ cent). -/
def publicFunding (ias : Cents) (disabled genderInsertion : Bool) (fullyFunded : Int) : Int :=
  jovemBolsa ias * publicShareA disabled genderInsertion + fullyFunded

/-- The public share never exceeds the bolsa. -/
theorem publicShare_le_bolsa (ias : Cents) (h : 0 ≤ ias) (d g : Bool) :
    jovemBolsa ias * publicShareA d g ≤ jovemBolsa ias * 100000 := by
  have := (publicShareA_le d g).2
  unfold jovemBolsa
  unfold Cents Rate at *
  exact Int.mul_le_mul_of_nonneg_left (by omega) (by omega)

/-- Source: Portaria 1103/2008 [anexo] art. 12 n.º 1 a) (vigor 1900-01-01). First advance, in 10⁻⁵ cent: 40 % of the
approved support, once the stage has effectively started (written information). -/
def firstAdvance (approved : Cents) (started : Bool) : Int := if started then approved * 40000 else 0

/-- Source: Portaria 1103/2008 [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). Second advance, 40 % of the approved
support, on request, if expenses made and paid reach at least 80 % of the first advance. -/
def secondAdvance (approved paid : Cents) (started requested : Bool) : Int :=
  if started && requested && decide (paid * 100000 * 100 ≥ firstAdvance approved started * 80)
  then approved * 40000 else 0

/-- Source: Portaria 1103/2008 [anexo] art. 12 n.º 1 c) (vigor 1900-01-01). Remainder paid after closing of accounts,
if any (`due` in 10⁻⁵ cent). -/
def remainder (due advances : Int) : Int := max 0 (due - advances)

/-- The second-advance condition amounts to having paid 32 % of the approved support. -/
theorem second_advance_threshold (approved paid : Cents) :
    (paid * 100000 * 100 ≥ firstAdvance approved true * 80) ↔ paid * 100 ≥ approved * 32 := by
  simp only [firstAdvance, ite_true]
  unfold Cents at *
  omega

/-- Advances never exceed 80 % of the approved support. -/
theorem advances_le (approved paid : Cents) (h : 0 ≤ approved) (s r : Bool) :
    firstAdvance approved s + secondAdvance approved paid s r ≤ approved * 80000 := by
  unfold secondAdvance firstAdvance
  unfold Cents at *
  cases s <;> simp only [Bool.false_and, Bool.true_and, ite_false, ite_true, Bool.false_eq_true] <;>
    (try split) <;> omega

/-- Source: Portaria 1103/2008 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The art. 10 n.º 6 compensation is paid to the
promoter once the training contracts are visado by IEFP. -/
def promoterPaymentDue (contractsVisado : Bool) (approvedStages : Nat) : Cents :=
  if contractsVisado then promoterCompensation approvedStages else 0

/-! ## [anexo3] INOV Contacto -/

/-- Inputs about an INOV Contacto candidate. -/
structure ContactoCandidate where
  legallyInPortugal : Bool
  ageAtStageStart : Nat
  licenciaturaOrEquivalent : Bool
  fluentPtEnAndOther : Bool
  itUserSkills : Bool
  availableAbroad : Bool

/-- Source: Portaria 1103/2008 [anexo3] art. 4 (vigor 1900-01-01). Requirements, including age at most 30 at the start
of the stage. -/
def ContactoCandidate.eligible (c : ContactoCandidate) : Bool :=
  c.legallyInPortugal && decide (c.ageAtStageStart ≤ 30) && c.licenciaturaOrEquivalent && c.fluentPtEnAndOther
    && c.itUserSkills && c.availableAbroad

/-- Source: Portaria 1103/2008 [anexo3] art. 7 n.º 2 (vigor 1900-01-01). Stage duration between six and nine months. -/
def contactoDurationOk (months : Nat) : Bool := decide (6 ≤ months ∧ months ≤ 9)

/-- Source: Portaria 1103/2008 [anexo3] art. 7 n.ºs 1 b), 3 (vigor 1900-01-01). The stage abroad starts after the end of
the stage in Portugal, or, for a multinational host without physical structure in Portugal, after the campus. -/
def contactoAbroadStartOk (start endPortugalStage endCampus : Date) (multinationalNoPT : Bool) : Bool :=
  decide ((if multinationalNoPT then endCampus else endPortugalStage) < start)

/-- Monthly claims for an INOV Contacto stage (cents). -/
structure ContactoClaims where
  mealSubsidy : Cents
  workAccidentInsurance : Cents
  personalAccidentInsurance : Cents
  internet : Cents
  lodging : Cents
  healthInsurance : Cents

/-- Source: Portaria 1103/2008 [anexo3] art. 9 n.º 1 (vigor 1900-01-01). Monthly supported amount: bolsa 2 × IAS, meal
subsidy after the campus, work-accident insurance, personal-accident insurance up to 25 €, internet up to 50 €; abroad
also the lodging subsidy (which includes the meal subsidy) and health insurance up to 60 € where no reciprocal
health-care agreement exists. The return trip is a one-off item outside this sum. -/
def contactoMonthly (ias : Cents) (c : ContactoClaims) (afterCampus abroad reciprocalAgreement : Bool) : Cents :=
  2 * ias + (if afterCampus && !abroad then c.mealSubsidy else 0) + c.workAccidentInsurance
    + min c.personalAccidentInsurance 2500 + min c.internet 5000
    + (if abroad then c.lodging + (if reciprocalAgreement then 0 else min c.healthInsurance 6000) else 0)

/-! ## [anexo4] INOV Vasco da Gama -/

/-- Inputs about a direct recipient of INOV Vasco da Gama. -/
structure VdGCandidate where
  /-- national PME with proven internationalisation potential or outlined project, enrolled in the measure -/
  firmQualifies : Bool
  linkedToFirmOrOwner : Bool
  legallyInPortugal : Bool
  ageAtPlanStart : Nat
  higherEducationDiploma : Bool
  relevantExperienceCV : Bool
  experienceMonths : Nat
  fluentPtEnAndOther : Bool
  itUserSkills : Bool
  availableAbroad : Bool
  significantInternationalExperience : Bool

/-- Source: Portaria 1103/2008 [anexo4] art. 4 (vigor 1900-01-01). Requirements: qualifying firm, age at most 35 at the
start of the plan, diploma or relevant experience, at least two years of experience, no significant international
experience, and the rest. -/
def VdGCandidate.eligible (c : VdGCandidate) : Bool :=
  c.firmQualifies && c.linkedToFirmOrOwner && c.legallyInPortugal && decide (c.ageAtPlanStart ≤ 35)
    && (c.higherEducationDiploma || c.relevantExperienceCV) && decide (24 ≤ c.experienceMonths)
    && c.fluentPtEnAndOther && c.itUserSkills && c.availableAbroad && !c.significantInternationalExperience

/-- Source: Portaria 1103/2008 [anexo4] art. 6 n.º 2 (vigor 1900-01-01). Annual selection: at most 150 persons, at most
five per firm (list = persons selected per firm). -/
def vdgSelectionOk (perFirm : List Nat) : Bool :=
  decide (perFirm.sum ≤ 150) && perFirm.all (· ≤ 5)

/-- Filling all 150 places needs at least 30 firms. -/
theorem vdg_full_needs_30_firms (perFirm : List Nat) (h : vdgSelectionOk perFirm = true)
    (hfull : perFirm.sum = 150) : 30 ≤ perFirm.length := by
  simp only [vdgSelectionOk, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  have := sum_le_of_all_le 5 perFirm (fun x hx => by simpa using h.2 x hx)
  omega

/-- Source: Portaria 1103/2008 [anexo4] art. 7 n.º 1 (vigor 1900-01-01). Phase lengths: preparation seminar at most two
days, practical action abroad at most three months, closing seminar one day. -/
def vdgPhasesOk (prepDays abroadMonths closingDays : Nat) : Bool :=
  decide (prepDays ≤ 2) && decide (abroadMonths ≤ 3) && closingDays == 1

/-- Source: Portaria 1103/2008 [anexo4] art. 9 n.º 1 b) (vigor 1900-01-01). Monthly capped items abroad: personal
accident insurance up to 25 €, health insurance up to 60 € without reciprocal agreement, e-communication up to 50 €. -/
def vdgMonthlyCapped (accident health comms : Cents) (reciprocalAgreement : Bool) : Cents :=
  min accident 2500 + (if reciprocalAgreement then 0 else min health 6000) + min comms 5000

/-! ## [anexo5] INOV-ART -/

/-- Inputs about an INOV-ART candidate (dates measured at the start of the application period). -/
structure ArtCandidate where
  /-- legally resident in Portugal since this day; `none`, no legal residence -/
  residentSince : Option Date
  /-- the day the applications open -/
  applicationsOpen : Date
  residenceCertificate : Bool
  age : Nat
  unemployedSeeking : Bool
  qualifiedInArea : Bool
  fluentPtAndOtherEU : Bool
  itUserSkills : Bool
  availableAbroad : Bool
  /-- months since the last benefit under this or another INOV measure, `none` if never -/
  monthsSincePriorINOV : Option Nat
  coincidingOtherGrant : Bool
  /-- duration in months of a previous professional relation with the host, 0 if none -/
  priorRelationWithHostMonths : Nat

/-- Source: Portaria 1103/2008 [anexo5] art. 4 n.ºs 2-3 (vigor 2011-03-17). "Primeiro emprego" if there are no
social-security earnings records, "novo emprego" otherwise. -/
def seeksFirstJob (hasSSRecords : Bool) : Bool := !hasSSRecords

/-- Source: Portaria 1103/2008 [anexo5] art. 4 (vigor 2011-03-17). Requirements of n.º 1 (more than one year of legal
residence, adult and at most 30, unemployed, qualification, languages, IT, availability) and exclusions of n.º 4
(INOV benefit in the three preceding years, coinciding grant) and n.º 5 (prior relation of three months or more). -/
def ArtCandidate.eligible (majorityAge : Nat) (c : ArtCandidate) : Bool :=
  (c.residentSince.any fun d => decide (Law.Prazos.addMonths d 12 < c.applicationsOpen))
    && c.residenceCertificate && decide (majorityAge ≤ c.age ∧ c.age ≤ 30)
    && c.unemployedSeeking && c.qualifiedInArea && c.fluentPtAndOtherEU && c.itUserSkills && c.availableAbroad
    && (match c.monthsSincePriorINOV with | none => true | some m => decide (36 ≤ m))
    && !c.coincidingOtherGrant && decide (c.priorRelationWithHostMonths < 3)

/-- Resident since 10 January 2025: eligible if applications open on 11 January 2026. -/
example : [10, 11].map (fun d => ArtCandidate.eligible 18 ⟨some ⟨2025, 1, 10⟩, ⟨2026, 1, d⟩,
    true, 25, true, true, true, true, true, none, false, 0⟩) = [false, true] := by decide

/-- Accepted documentation languages. -/
inductive DocLanguage
  | pt | en | fr | es | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1103/2008 [anexo5] art. 5-A n.º 1 (vigor 2011-03-17). Portuguese and English official, French and
Castilian also accepted. -/
def docLanguageAccepted : DocLanguage → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 1103/2008 [anexo5] art. 5-A n.º 3 (vigor 2011-03-17). A period fixed by DGArtes for documents is
valid only if at least two working days. -/
def docPeriodValid (workingDays : Nat) : Bool := decide (2 ≤ workingDays)

/-- Source: Portaria 1103/2008 [anexo5] art. 5-A n.º 3 (vigor 2011-03-17). Breach (which may lead to exclusion or
cancellation): documents not submitted within a validly fixed period. -/
def docBreach (fixedWorkingDays submittedOnWorkingDay : Nat) (submitted : Bool) : Bool :=
  docPeriodValid fixedWorkingDays && !(submitted && decide (submittedOnWorkingDay ≤ fixedWorkingDays))

/-- Source: Portaria 1103/2008 [anexo5] art. 7-A n.º 2 (vigor 2011-03-17). Prior hearing on exclusion at pre-selection:
answer within 10 days of the notification. -/
def preselectionHearingTimely (daysSinceNotice : Nat) : Bool := decide (daysSinceNotice ≤ 10)

/-- CEFR levels. -/
inductive Cefr
  | a1 | a2 | b1 | b2 | c1 | c2
  deriving DecidableEq, Repr

/-- Rank of a CEFR level. -/
def Cefr.rank : Cefr → Nat
  | .a1 => 0 | .a2 => 1 | .b1 => 2 | .b2 => 3 | .c1 => 4 | .c2 => 5

/-- Source: Portaria 1103/2008 [anexo5] art. 7-B n.º 1 (vigor 2011-03-17). Eliminatory stages: language at least B1
(waived with a valid certificate), personal and social skills, specific skills; all must be passed. -/
def artSelectionPassed (level : Cefr) (validCertificate socialOk specificOk : Bool) : Bool :=
  (validCertificate || decide (Cefr.b1.rank ≤ level.rank)) && socialOk && specificOk

/-- Source: Portaria 1103/2008 [anexo5] art. 7-C n.º 1 (vigor 2011-03-17). Ranking score: 50 % candidate, 50 % host
(kept as twice the weighted score, both on the same scale). -/
def artScore2 (candidate host : Nat) : Nat := candidate + host

/-- Outcome of an award notification. -/
inductive AwardResponse
  | accepted (day : Nat)
  | refused
  | silent
  deriving DecidableEq, Repr

/-- Effect of a response. -/
inductive AwardEffect
  | granted
  | lapsed
  | excludedFromEdition
  deriving DecidableEq, Repr

/-- Source: Portaria 1103/2008 [anexo5] art. 7-C n.ºs 4-5 (vigor 2011-03-17). Acceptance within five days, otherwise the
decision lapses; refusal excludes the candidate from the edition. -/
def awardEffect : AwardResponse → AwardEffect
  | .accepted d => if d ≤ 5 then .granted else .lapsed
  | .refused => .excludedFromEdition
  | .silent => .lapsed

theorem silence_milder_than_refusal :
    awardEffect .silent = .lapsed ∧ awardEffect .refused = .excludedFromEdition := ⟨rfl, rfl⟩

/-- Source: Portaria 1103/2008 [anexo5] art. 7-C n.º 6 (vigor 2011-03-17). Prior hearing for non-selected candidatures:
answer within 10 days. -/
def selectionHearingTimely (daysSinceNotice : Nat) : Bool := decide (daysSinceNotice ≤ 10)

/-- Source: Portaria 1103/2008 [anexo5] art. 8 n.ºs 2, 4, 5 (vigor 2011-03-17). Stage abroad: three to six months,
continuous, in a single host, average 35 hours a week, never partial, not transferred. -/
def artStageOk (months avgWeeklyHours hosts : Nat) (continuous transferred : Bool) : Bool :=
  decide (3 ≤ months ∧ months ≤ 6) && continuous && hosts == 1 && avgWeeklyHours == 35 && !transferred

/-- Source: Portaria 1103/2008 [anexo5] art. 10 n.º 1 a), c) (vigor 2011-03-17). Seminar subsidy: 30 € per day,
meal subsidy included. -/
def artSeminarSubsidy (days : Nat) : Cents := 3000 * days

/-- Source: Portaria 1103/2008 [anexo5] art. 10 n.º 1 b) iii) (vigor 2011-03-17). Travel subsidy: 300 € within Europe,
600 € outside. -/
def artTravelSubsidy (european : Bool) : Cents := if european then 30000 else 60000

/-- Source: Portaria 1103/2008 [anexo5] art. 10 n.º 1 b) i)-ii) (vigor 2011-03-17). Monthly amounts abroad: bolsa 2 × IAS
and lodging subsidy capped at 660 €. -/
def artMonthlyAbroad (ias lodgingClaim : Cents) : Cents := 2 * ias + min lodgingClaim 66000

/-- Source: Portaria 1103/2008 [anexo5] art. 10 n.ºs 2-3 (vigor 2011-03-17). A day counts for the bolsa only within the
stage, without unauthorised absence or other breach, and while the host keeps its activity. -/
def artBolsaDayPayable (withinStage unauthorisedAbsence breach hostInterrupted : Bool) : Bool :=
  withinStage && !unauthorisedAbsence && !breach && !hostInterrupted

/-- Reports due. -/
structure ReportsDue where
  interim : Bool
  final : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 1103/2008 [anexo5] art. 14 n.º 1 (vigor 2011-03-17). Three-month stage: final report; longer stage:
interim and final report. -/
def reportsDue (months : Nat) : ReportsDue :=
  if months = 3 then ⟨false, true⟩ else if 3 < months then ⟨true, true⟩ else ⟨false, false⟩

/-- Source: Portaria 1103/2008 [anexo5] art. 14 n.ºs 2-3 (vigor 2011-03-17). Interim report within five days after the
first quarter abroad; final report within 10 days after the end of the stage abroad. -/
def reportTimely (interim : Bool) (daysAfterTrigger : Nat) : Bool :=
  decide (daysAfterTrigger ≤ if interim then 5 else 10)

/-- A stage reduced below three months (art. 8 n.º 9) falls under neither alínea of art. 14 n.º 1. -/
theorem reduced_stage_no_report (m : Nat) (h : m < 3) : reportsDue m = ⟨false, false⟩ := by
  unfold reportsDue
  rw [if_neg (by omega), if_neg (by omega)]

/-- Every stage of valid length (art. 8 n.º 2) owes a final report. -/
theorem valid_stage_final_report (m h : Nat) (c t : Bool) (n : Nat)
    (hok : artStageOk m h n c t = true) : (reportsDue m).final = true := by
  simp only [artStageOk, Bool.and_eq_true, decide_eq_true_eq] at hok
  unfold reportsDue
  split
  · rfl
  · rw [if_pos (by omega)]

end Law.Acts.Portaria_1103_2008.P013
