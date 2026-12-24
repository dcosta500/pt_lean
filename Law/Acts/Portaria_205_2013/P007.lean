import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 205/2013, batch 007: Programa OTL (Ocupação de Tempos Livres), regulation in the annex

## Articles formalized
* art. 8 (promotores): who may apply for short- and long-duration projects; ages 18–30 of jovens monitores and
  dinamizadores; partnership requirement; no unemployment benefit for dinamizadores; authorship of the project;
  the 80 % floor guaranteed by a for-profit partner; no cumulation with other occupational programmes except
  volunteering.
* art. 9 (jovens participantes): age 12–17 and residence, enrolment at least 5 working days before the start,
  legal representative's authorisation, first-come selection, acceptance until 3 days before the start.
* art. 11 (duration and limits): 5–10 days, 20 days per youth, 10–15 youths, 264–396 hours, daily 3–6 h (long) and
  at most 5 h (short).
* art. 12 (submission): calendar (10 Feb / 10 May; 1 Apr–30 Nov and 30 working days before the start), certified
  monitors, ratio of one monitor to at most 15 participants, required identification of the dinamizador, partner's
  declaration.
* art. 13 (appraisal): the priority order of long-duration projects (four tiers, the five preferences inside the
  first tier) and the tie-break.
* art. 14 (approval): decision by 25 Feb / 25 May (short) and 15 working days before the start (long).
* art. 15 (support): the two bolsa formulas, loss of the whole day for an unjustified absence, annulment above
  20 % absence, payment 30 days after the attendance map, insurance.
* art. 16 (duties, wording of Portaria 325/2013): the promoter's and partner's duties with their deadlines
  (20 working days for the final report, 5 days for the monitors' attendance map, 5 working days of the following
  month for the dinamizadores' map).
* art. 19 (penalties): two years of ineligibility for missing documents or abandonment.

## Modelling choices and readings
* "Idades compreendidas entre os 18 e os 30 anos" / "entre os 12 e os 17 anos" are read inclusively, on age in
  completed years at the relevant moment (an input).
* Working days: `workingDaysBefore holiday start n` counts the working days (Monday–Friday, not a holiday given
  as input) among the `n` days immediately before `start`. "Até N dias úteis antes do início" is read as: at least
  N working days in [date, start). The two periods of art. 16 end on their last working day.
* Plain "dias" (art. 9 n.º 6, art. 15 n.º 5, art. 16 n.º 2 c)) are calendar days via `Date.addDays`.
* Art. 15 n.º 4: "superior a 20 %" is strict; the unit of the "período acordado" (hours or days) is left to the
  caller, the same unit for absences and total. Bolsa amounts are in cents; the hourly value is a parameter
  (fixed yearly by despacho).
* Art. 13 n.º 2 b) 1.º: the five requisites "por ordem decrescente de preferência" are read lexicographically:
  unemployed first, then first-job seekers, then older, then closer residence, then earlier enrolment. Distance is a
  natural-number input.
* Art. 19: the start of the two-year period is not stated; it is an input date (e.g. the IPDJ decision). The end is
  the same calendar day two years later.
* Art. 12 n.º 1 a) leaves the duration of each submission period to the Regional Directorates; only the closing
  dates are encoded.

## Findings
* Art. 15 n.º 6 a) (wrong reference): the IPDJ provides the insurance «salvo no caso referido no
  n.º 5 do artigo 8.º», but art. 8 n.º 5 is the ban on cumulating programmes (with the volunteering
  exception). The case in which someone else pays the insurance is art. 8 n.º 4, where the
  for-profit partner owes «o pagamento, na totalidade, do seguro de acidentes pessoais». The defect
  is only the number, n.º 5 instead of n.º 4; `insuranceByIPDJ_intended` has the right one.
  `ipdj_literal_true_with_for_profit_partner` and `ipdj_literal_differs_from_intended_for_volunteer`
  only illustrate the slip: nobody is insured twice or left without insurance because of it.

## Notes (not findings)
* Art. 8 n.º 4 cites "alínea a) do n.º 5 do artigo 15.º" for the insurance; art. 15 n.º 5 has no alíneas and is
  about bank transfer; the insurance is art. 15 n.º 6 a). The description makes the meaning clear (the two
  references look shifted by one paragraph).
* Art. 12 n.º 4 (one monitor for at most 15 participants) never requires more than one monitor, since art. 11
  n.º 3 caps a short project at 15 youths (`one_monitor_always_suffices`).
* Art. 9 n.º 3 (legal representative's authorisation) always applies: every participant is 12–17 years old.
* A long project lasts at least 44 and at most 132 days of occupation (`long_project_days_bounds`); a youth can do
  at most two maximum-length short projects (`short_projects_per_youth`).
* The duties of art. 16 other than deadlines are `Bool` inputs.

## Left out
* Art. 9 n.º 5 and art. 14 n.º 2 (communication of the placement, publication of the projects).
* Art. 12 n.º 2 (elements of the form), art. 13 n.º 1 (appraisal factors, defined yearly by the
  IPDJ) and art. 13 n.º 2 a) (experience of monitors, a weighting factor).
* Art. 15 n.º 6 b) (certificate of the project, issued by the IPDJ).
-/

namespace Law.Acts.Portaria_205_2013.P007

open Law
open Law.Prazos (dentroDeDiasUteis dentroDeUteis semFeriados)

/-! ## Working days -/

/-- Working day: Monday–Friday and not a holiday (holiday calendar is an input). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool :=
  t.weekday < 5 && !holiday t

/-- Number of working days among the `n` calendar days immediately before `start`. -/
def workingDaysBefore (holiday : Date → Bool) (start : Date) : Nat → Nat
  | 0 => 0
  | n + 1 => workingDaysBefore holiday start n +
      (if isWorkingDay holiday (Date.ofDays (start.toDays - (n + 1))) then 1 else 0)

/-- "Até `k` dias úteis antes de `start`": at least `k` working days in [t, start). -/
def atLeastWorkingDaysBefore (holiday : Date → Bool) (k : Nat) (t start : Date) : Prop :=
  t.toDays < start.toDays ∧ k ≤ workingDaysBefore holiday start (start.toDays - t.toDays)

instance (holiday : Date → Bool) (k : Nat) (t start : Date) :
    Decidable (atLeastWorkingDaysBefore holiday k t start) := by
  unfold atLeastWorkingDaysBefore; exact inferInstance

theorem workingDaysBefore_mono (h : Date → Bool) (s : Date) (n m : Nat) :
    workingDaysBefore h s n ≤ workingDaysBefore h s (n + m) := by
  induction m with
  | zero => exact Nat.le_refl _
  | succ m ih =>
    show _ ≤ workingDaysBefore h s (n + m) + _
    exact Nat.le_trans ih (Nat.le_add_right _ _)

/-- Earlier is always safe: a date meeting a working-day deadline still meets it if moved earlier. -/
theorem earlier_still_on_time (h : Date → Bool) (k : Nat) (t t' start : Date)
    (ht : atLeastWorkingDaysBefore h k t start) (hle : t'.toDays ≤ t.toDays) :
    atLeastWorkingDaysBefore h k t' start := by
  obtain ⟨h1, h2⟩ := ht
  refine ⟨by omega, ?_⟩
  have e : start.toDays - t'.toDays = (start.toDays - t.toDays) + (t.toDays - t'.toDays) := by omega
  rw [e]
  exact Nat.le_trans h2 (workingDaysBefore_mono h start _ _)

/-! ## Art. 8 — promoters -/

inductive Modality | short | long
  deriving DecidableEq, Repr

/-- Entity types of art. 8 n.º 1 b) (non-profit list) plus for-profit private entities (n.º 2 a)). -/
inductive EntityKind
  | youthAssociationRNAJ | sportsBody | ngo | ipssMisericordiaMutual | municipality | otherNonProfit
  | forProfit
  deriving DecidableEq, Repr

/-- Source: Portaria 205/2013 [anexo] art. 8 n.º 1 b) (vigor 1900-01-01). Entities listed in n.º 1 b): all but for-profit. -/
def listedNonProfit : EntityKind → Bool
  | .forProfit => false
  | _ => true

/-- Source: Portaria 205/2013 [anexo] art. 8 n.º 1 a) (vigor 1900-01-01). Ages 18 to 30 (inclusive) for monitors and dinamizadores. -/
def youngAdultAge (age : Nat) : Bool := 18 ≤ age && age ≤ 30

/-- Applicant for a project. -/
inductive Promoter
  | entity (k : EntityKind) (pursuesArt6Goals inArt7Areas : Bool)
  | youth (age : Nat) (partner : EntityKind) (partnerPursuesArt6 partnerInArt7 : Bool)
      (receivesUnemploymentBenefit isAuthorAndResponsible : Bool)

/-- Source: Portaria 205/2013 [anexo] art. 8 n.º 1-3 (vigor 1900-01-01). Eligibility of a promoter for each modality:
short — n.º 1 b) entities, or a monitor aged 18-30 in partnership with one; long — n.º 1 b) entities and for-profit
entities pursuing art. 6 goals in art. 7 areas, or a dinamizador aged 18-30, partnered with one of them, without
unemployment benefit and author/responsible of the project (n.º 3). -/
def promoterEligible : Modality → Promoter → Bool
  | .short, .entity k _ _ => listedNonProfit k
  | .short, .youth age p _ _ _ _ => youngAdultAge age && listedNonProfit p
  | .long, .entity k g a => listedNonProfit k || (k == .forProfit && g && a)
  | .long, .youth age p g a ub auth =>
      youngAdultAge age && (listedNonProfit p || (p == .forProfit && g && a)) && !ub && auth

/-- For-profit entities may only promote long projects. -/
theorem forProfit_never_short (g a : Bool) :
    promoterEligible .short (.entity .forProfit g a) = false := rfl

/-- Source: Portaria 205/2013 [anexo] art. 8 n.º 4 (vigor 1900-01-01). With a for-profit partner, the share of the
IPDJ bolsa the partner must guarantee: 80 % (cents, rounded down). Non-profit partner: no obligation (0). -/
def partnerGuaranteedBolsa (partner : EntityKind) (ipdjBolsa : Cents) : Cents :=
  if partner = .forProfit then ipdjBolsa * 80 / 100 else 0

/-- Source: Portaria 205/2013 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Monitors / dinamizadores may not be in another
publicly promoted or funded occupational programme at the same time, except in volunteering projects. -/
def cumulationAllowed (volunteeringProject inOtherPublicProgramme : Bool) : Bool :=
  volunteeringProject || !inOtherPublicProgramme

/-! ## Art. 9 — participants -/

/-- Source: Portaria 205/2013 [anexo] art. 9 n.º 1-3 (vigor 1900-01-01). A youth may take part in a short project:
age 12-17, resident in Portugal, enrolled at least 5 working days before the start, authorised by the legal
representative. -/
def participantAdmissible (holiday : Date → Bool) (age : Nat) (residentPT : Bool)
    (enrolment start : Date) (legalRepAuthorised : Bool) : Prop :=
  12 ≤ age ∧ age ≤ 17 ∧ residentPT = true ∧
    atLeastWorkingDaysBefore holiday 5 enrolment start ∧ legalRepAuthorised = true

/-- Source: Portaria 205/2013 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Selection by order of enrolment: the youth
at position `rank` (0-based, by enrolment date) is placed iff fewer than `capacity` precede them. -/
def selectedByOrder (rank capacity : Nat) : Bool := rank < capacity

/-- Source: Portaria 205/2013 [anexo] art. 9 n.º 6 (vigor 1900-01-01). Acceptance confirmed with the promoter until
3 days before the start. -/
def acceptanceOnTime (confirm start : Date) : Bool :=
  confirm.toDays + 3 ≤ start.toDays

/-! ## Art. 11 — durations and limits -/

/-- Source: Portaria 205/2013 [anexo] art. 11 n.º 1, n.º 3, n.º 6 (vigor 1900-01-01). Short project: 5-10 days in
school holidays, 10-15 youths, at most 5 hours of daily occupation. -/
def shortProjectValid (days youths dailyHours : Nat) (inSchoolHolidays : Bool) : Bool :=
  5 ≤ days && days ≤ 10 && inSchoolHolidays && 10 ≤ youths && youths ≤ 15 && dailyHours ≤ 5

/-- Source: Portaria 205/2013 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Each youth: at most 20 days of short projects. -/
def youthShortDaysOk (projectDays : List Nat) : Bool := projectDays.foldl (· + ·) 0 ≤ 20

/-- Source: Portaria 205/2013 [anexo] art. 11 n.º 4-5 (vigor 1900-01-01). Long project: 264-396 hours in total,
daily occupation 3-6 hours. -/
def longProjectValid (totalHours dailyHours : Nat) : Bool :=
  264 ≤ totalHours && totalHours ≤ 396 && 3 ≤ dailyHours && dailyHours ≤ 6

/-- A valid long project, run at a constant daily load, lasts between 44 and 132 occupation days. -/
theorem long_project_days_bounds (days daily : Nat)
    (h : longProjectValid (days * daily) daily = true) : 44 ≤ days ∧ days ≤ 132 := by
  simp [longProjectValid] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  constructor
  · by_cases hd : days < 44
    · have : days * daily ≤ 43 * 6 := Nat.mul_le_mul (by omega) h4
      omega
    · omega
  · by_cases hd : days > 132
    · have : 133 * 3 ≤ days * daily := Nat.mul_le_mul (by omega) h3
      omega
    · omega

/-- At most two short projects of maximum length (10 days) fit in a youth's 20 days. -/
theorem short_projects_per_youth :
    youthShortDaysOk [10, 10] = true ∧ youthShortDaysOk [10, 10, 5] = false := by decide

/-! ## Art. 12 — submission -/

/-- Source: Portaria 205/2013 [anexo] art. 12 n.º 1 a) (vigor 1900-01-01). Short projects: first period closes on
10 February, second on 10 May (of the year of the project). -/
def shortSubmissionOnTime (period : Fin 2) (year : Nat) (submitted : Date) : Bool :=
  let deadline : Date := if period = 0 then ⟨year, 2, 10⟩ else ⟨year, 5, 10⟩
  decide (submitted ≤ deadline)

/-- Source: Portaria 205/2013 [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). Long projects: submitted between 1 April
and 30 November of the year, and at least 30 working days before the start. -/
def longSubmissionOnTime (holiday : Date → Bool) (submitted start : Date) : Prop :=
  (⟨submitted.y, 4, 1⟩ : Date) ≤ submitted ∧ submitted ≤ (⟨submitted.y, 11, 30⟩ : Date) ∧
    atLeastWorkingDaysBefore holiday 30 submitted start

/-- Source: Portaria 205/2013 [anexo] art. 12 n.º 3-4 (vigor 1900-01-01). Short projects need certified monitors,
one monitor for at most 15 participants. -/
def monitorsOk (certifiedMonitors participants : Nat) : Bool :=
  1 ≤ certifiedMonitors && participants ≤ 15 * certifiedMonitors

/-- Source: Portaria 205/2013 [anexo] art. 12 n.º 5-6 (vigor 1900-01-01). Long projects of an entity must identify the
dinamizador; projects of a youth monitor / dinamizador must carry the partner's declaration. -/
def identificationOk (byYouth : Bool) (modality : Modality) (dinamizadorIdentified partnerDeclaration : Bool) : Bool :=
  (byYouth || modality != .long || dinamizadorIdentified) && (!byYouth || partnerDeclaration)

/-- The ratio of art. 12 n.º 4 never binds beyond one monitor, given the cap of art. 11 n.º 3. -/
theorem one_monitor_always_suffices (days youths daily : Nat) (hol : Bool)
    (h : shortProjectValid days youths daily hol = true) : monitorsOk 1 youths = true := by
  simp [shortProjectValid] at h
  simp [monitorsOk]
  omega

/-! ## Art. 13 — priority of long projects -/

/-- Source: Portaria 205/2013 [anexo] art. 13 n.º 2 b) (vigor 1900-01-01). Tiers 1.º-4.º (lower is better):
1 dinamizador's project; 2 youth/sports association; 3 other public or non-profit; 4 for-profit. -/
inductive Tier | dinamizador | youthOrSportsAssoc | otherPublicOrNonProfit | forProfit
  deriving DecidableEq, Repr

def Tier.rank : Tier → Nat
  | .dinamizador => 1 | .youthOrSportsAssoc => 2 | .otherPublicOrNonProfit => 3 | .forProfit => 4

structure LongApplication where
  tier : Tier
  unemployed : Bool
  firstJobSeeker : Bool
  age : Nat
  distance : Nat          -- residence to project site
  enrolment : Nat         -- day index of enrolment
  partnerRNAJorSports : Bool
  arrival : Nat           -- order of arrival at IPDJ

/-- Source: Portaria 205/2013 [anexo] art. 13 n.º 2 b) and n.º 3 (vigor 1900-01-01). Sort key (lexicographic,
smaller first): tier; inside tier 1 unemployed, first-job seeker, older, closer, earlier enrolment; then the
tie-break: partnership with an RNAJ youth association or sports body, then order of arrival. -/
def priorityKey (a : LongApplication) : List Nat :=
  let inTier1 := a.tier = .dinamizador
  [a.tier.rank,
   if inTier1 then (if a.unemployed then 0 else 1) else 0,
   if inTier1 then (if a.firstJobSeeker then 0 else 1) else 0,
   if inTier1 then 1000 - a.age else 0,
   if inTier1 then a.distance else 0,
   if inTier1 then a.enrolment else 0,
   if a.partnerRNAJorSports then 0 else 1,
   a.arrival]

/-- Lexicographic strict order on keys of equal length. -/
def lexLt : List Nat → List Nat → Bool
  | x :: xs, y :: ys => x < y || (x == y && lexLt xs ys)
  | _, _ => false

/-- Application `a` is supported before `b`. -/
def prefers (a b : LongApplication) : Bool := lexLt (priorityKey a) (priorityKey b)

/-- Any dinamizador project outranks any for-profit project, whatever the other data. -/
theorem dinamizador_beats_forProfit (a b : LongApplication)
    (ha : a.tier = .dinamizador) (hb : b.tier = .forProfit) : prefers a b = true := by
  simp [prefers, priorityKey, ha, hb, lexLt, Tier.rank]

/-! ## Art. 14 — decision -/

/-- Source: Portaria 205/2013 [anexo] art. 14 n.º 1 (vigor 1900-01-01). IPDJ communicates approval / refusal:
short — by 25 February (1st period) / 25 May (2nd); long — at least 15 working days before the start. -/
def decisionOnTime (holiday : Date → Bool) : Modality → Fin 2 → Date → Date → Prop
  | .short, period, decided, start =>
      decided ≤ (if period = 0 then (⟨start.y, 2, 25⟩ : Date) else ⟨start.y, 5, 25⟩)
  | .long, _, decided, start => atLeastWorkingDaysBefore holiday 15 decided start

/-! ## Art. 15 — bolsas -/

/-- Source: Portaria 205/2013 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Monitor bolsa: value/hour × hours × youths. -/
def monitorBolsa (hourly : Cents) (hours youths : Nat) : Cents := hourly * hours * youths

/-- Source: Portaria 205/2013 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Dinamizador bolsa: value/hour × hours. -/
def dinamizadorBolsa (hourly : Cents) (hours : Nat) : Cents := hourly * hours

/-- Source: Portaria 205/2013 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Each day with an unjustified absence of any
length loses the whole day's bolsa: pay only for the days without one. -/
def bolsaAfterAbsences (dayValues : List (Cents × Bool)) : Cents :=
  (dayValues.filter (fun p => !p.2)).foldl (fun acc p => acc + p.1) 0

/-- Source: Portaria 205/2013 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Absence above 20 % of the agreed period
(continuous or not) annuls the project and the bolsa is not paid (from the month of the decision). -/
def projectAnnulled (absent total : Nat) : Bool := absent * 100 > 20 * total

/-- Source: Portaria 205/2013 [anexo] art. 15 n.º 5 (vigor 1900-01-01). Bolsa paid by bank transfer within 30 days
of receipt of the attendance map. -/
def paymentOnTime (mapReceived paid : Date) : Bool := paid.toDays ≤ mapReceived.toDays + 30

/-- Exactly 20 % does not annul; one more unit over 20 % does. -/
theorem annulment_cliff : projectAnnulled 20 100 = false ∧ projectAnnulled 21 100 = true := by decide

/-- On a short project the monitor bolsa is at most 750 hourly values (10 days × 5 h × 15 youths). -/
theorem monitor_bolsa_max (hourly : Cents) (hh : 0 ≤ hourly) (days daily youths : Nat) (hol : Bool)
    (h : shortProjectValid days youths daily hol = true) :
    monitorBolsa hourly (days * daily) youths ≤ hourly * 750 := by
  simp [shortProjectValid] at h
  have hd : days * daily ≤ 50 := Nat.le_trans (Nat.mul_le_mul (by omega) (by omega)) (by decide : 10 * 5 ≤ 50)
  have hy : days * daily * youths ≤ 750 :=
    Nat.le_trans (Nat.mul_le_mul hd (by omega)) (by decide : 50 * 15 ≤ 750)
  unfold monitorBolsa
  rw [Int.mul_assoc]
  apply Int.mul_le_mul_of_nonneg_left _ hh
  have : ((days * daily : Nat) : Int) * (youths : Int) = ((days * daily * youths : Nat) : Int) := by
    push_cast; rfl
  rw [this]; omega

/-- Source: Portaria 205/2013 [anexo] art. 15 n.º 6 a) (vigor 1900-01-01). With the wrong number
taken to the letter, «salvo no caso referido no n.º 5 do artigo 8.º»: IPDJ insures the youth unless
a volunteering-project youth is cumulating another programme. Only an illustration of the slip. -/
def insuranceByIPDJ_literal (_partner : EntityKind) (volunteering inOtherProgramme : Bool) : Bool :=
  !(volunteering && inOtherProgramme)

/-- Source: Portaria 205/2013 [anexo] art. 15 n.º 6 a) (vigor 1900-01-01). With the reference
corrected: the exception is the for-profit partner of art. 8 n.º 4, who pays the insurance in
full. -/
def insuranceByIPDJ_intended (partner : EntityKind) (_volunteering _inOtherProgramme : Bool) : Bool :=
  partner != .forProfit

/-- Source: Portaria 205/2013 [anexo] art. 8 n.º 4 (vigor 1900-01-01). The for-profit partner pays the personal
accident insurance in full. -/
def insuranceByPartner (partner : EntityKind) : Bool := partner == .forProfit

/-- Finding (wrong reference), an illustration: with the number 5 taken to the letter, both IPDJ and
a for-profit partner would insure. By art. 8 n.º 4 only the partner does. -/
theorem ipdj_literal_true_with_for_profit_partner :
    insuranceByIPDJ_literal .forProfit false false = true ∧ insuranceByPartner .forProfit = true := by decide

/-- Finding (wrong reference), an illustration: with the number 5 taken to the letter, a
volunteering youth also in another programme, with a non-profit partner, would be insured by nobody.
With the reference corrected, IPDJ insures the youth. -/
theorem ipdj_literal_differs_from_intended_for_volunteer :
    insuranceByIPDJ_literal .ngo true true = false ∧ insuranceByPartner .ngo = false ∧
      insuranceByIPDJ_intended .ngo true true = true := by decide

/-! ## Art. 16 — duties and their deadlines -/

/-- Source: Portaria 205/2013 [anexo] art. 16 n.º 1 e) (vigor 2013-11-04). Final evaluation report within 20 working
days after the conclusion. -/
def finalReportOnTime (holiday : Date → Bool) (conclusion sent : Date) : Prop :=
  dentroDeDiasUteis (semFeriados holiday) conclusion 20 sent = true

/-- Source: Portaria 205/2013 [anexo] art. 16 n.º 2 c) (vigor 2013-11-04). Monitors' attendance map within 5 days
after conclusion. -/
def monitorMapOnTime (conclusion sent : Date) : Bool := sent.toDays ≤ conclusion.toDays + 5

/-- Source: Portaria 205/2013 [anexo] art. 16 n.º 2 d) (vigor 2013-11-04). Dinamizadores' monthly map within the
first 5 working days of the following month, day 1 included. -/
def dinamizadorMapOnTime (holiday : Date → Bool) (monthYear month : Nat) (sent : Date) : Prop :=
  let first : Date := if month = 12 then ⟨monthYear + 1, 1, 1⟩ else ⟨monthYear, month + 1, 1⟩
  first.toDays ≤ sent.toDays ∧
    dentroDeUteis (semFeriados holiday) (first.toDays - 1) 5 sent.toDays = true

/-- Concluded on Friday, 9 January 2026: the report is due by Friday, 6 February, which is also the
fifth working day of the month after January. The Saturday is late for both. -/
example :
    finalReportOnTime (fun _ => false) ⟨2026, 1, 9⟩ ⟨2026, 2, 6⟩ ∧
    ¬ finalReportOnTime (fun _ => false) ⟨2026, 1, 9⟩ ⟨2026, 2, 7⟩ ∧
    dinamizadorMapOnTime (fun _ => false) 2026 1 ⟨2026, 2, 6⟩ ∧
    ¬ dinamizadorMapOnTime (fun _ => false) 2026 1 ⟨2026, 2, 7⟩ := by
  unfold finalReportOnTime dinamizadorMapOnTime
  decide +kernel

/-- Source: Portaria 205/2013 [anexo] art. 16 n.º 1 a)-d), f), n.º 2 a), b), e), f) (vigor 2013-11-04). Remaining
duties as inputs; short-project-only duties (questionnaires n.º 1 d), accompaniment n.º 1 f)) apply to short projects. -/
def otherDutiesMet (m : Modality) (complies notifiesChanges usesLogo questionnaires accompanies
    partnerAccompanies partnerDistributes partnerSendsForms partnerPublicises : Bool) : Bool :=
  complies && notifiesChanges && usesLogo && (m != .short || (questionnaires && accompanies)) &&
    partnerAccompanies && partnerDistributes && partnerSendsForms && partnerPublicises

/-! ## Art. 19 — penalties -/

/-- Source: Portaria 205/2013 [anexo] art. 19 n.º 1-2 (vigor 1900-01-01). Missing attendance map, questionnaires or
final report, or abandonment by the monitor / dinamizador, makes any project submitted to IPDJ ineligible for two
years from `penaltyStart`. -/
def ineligibleAt (missingDocuments abandoned : Bool) (penaltyStart submitted : Date) : Bool :=
  (missingDocuments || abandoned) &&
    decide (penaltyStart ≤ submitted) && decide (submitted < (⟨penaltyStart.y + 2, penaltyStart.m, penaltyStart.d⟩ : Date))

/-- The two-year ineligibility of art. 19
ends on the same calendar day two years later. -/
theorem ineligibility_ends (s : Date) (miss ab : Bool) :
    ineligibleAt miss ab s ⟨s.y + 2, s.m, s.d⟩ = false := by
  have : ¬ ((⟨s.y + 2, s.m, s.d⟩ : Date) < ⟨s.y + 2, s.m, s.d⟩) := Nat.lt_irrefl _
  simp only [ineligibleAt, decide_eq_false this, Bool.and_false]

end Law.Acts.Portaria_205_2013.P007
