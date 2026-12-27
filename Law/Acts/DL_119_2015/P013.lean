import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 119/2015 (Regulamento da Caixa de Previdência dos Advogados e Solicitadores, CPAS), batch 013

## Articles formalized
* [decreto] 3: lapse of benefits dropped by the new Regulamento (n.º 1), restart of the exercise period of kept
  benefits at entry into force (n.º 2), old contribution rate until 2016-12-31 (n.º 3), old escalões kept for the two
  months after the publication month (n.º 4), the transitional choice of escalão (deadline, effect window, the two
  official fallbacks) (n.º 5), effect of the art. 79 n.º 3 obligation from 2015-07-01 (n.º 6).
* [anexo] 5, 16: composition of the direção (4 advogados + 1 solicitador) and of the conselho de fiscalização (3 + 3,
  one of each profession), three-year terms, CF term coinciding with the direção's, CF president, CF monthly meetings.
* [anexo] 6: eligibility to the direção (a)–i)), 15 / 10 years of contributions for president / member.
* [anexo] 11: at least three meetings a week, majority decisions.
* [anexo] 14: dismissal of a director by two thirds of the conselho geral members in office on grounds i)–iii); the
  30-day designation of a substitute respecting art. 5 n.º 1 and art. 6 n.º 2; 3-member remuneration committee.
* [anexo] 17: CF election, ROC designation within 15 days, fallback designation when the election is deserted.
* [anexo] 20: electorate (categories, no debt at 31 October, full rights), single vote of dual members and the 30-day
  communication.
* [anexo] 23: candidacies by 15 October, documents (birth certificate < 90 days), 120/40 (direção) and 60/20 (CF)
  proposers regularised on 15 October, 3 working days for eligibility check and substitution, A4 manifesto limit.
* [anexo] 25: compulsory vote, fine set by the conselho geral (parameter), five days to pay or justify.
* [anexo] 26: convening thresholds 120/40 (plenary), half of those (sections).
* [anexo] 37: ten-day communication by the professional associations.
* [anexo] 40: right to retirement (65, 15 or 10 years, no debt, application).
* [anexo] 41: pension formula `PR = (2 % × T) × (R / (14 × T))`, update index clamp, late-paid remunerations,
  sustainability factor `FS = EMV / EMV(i−1)`.
* [anexo] 41-A: `MM = (0,7 × RP) / (EMV(idade x) × 14)` and its start month.
* [anexo] 43: old-regime months count as one RMMG; the 1974 and June-1983 valuation rules.
* [anexo] 47: pension subsidies/updates need an actuarial opinion and a favourable opinion of 2/3 of the CG members.
* [anexo] 49, 57 n.º 3: one-year prescription of pension instalments.
* [anexo] 50: invalidity subsidy (10 years, no debt, definitive incapacity, application), 30-day appeal to a
  three-doctor board.
* [anexo] 54: re-examination every three years while under 65, unless another date was set or the direção orders it.
* [anexo] 56: conversion into invalidity retirement pension at 65 with the sustainability factor.
* [anexo] 57: suspension (no proof of life, continued practice), extinction (found fit), prescription.
* [anexo] 58, 60: death subsidy (5 years, no debt; spouse, else children), one-year claim period.

## Modelling choices and readings
* Money in cents (`Nat` where amounts are non-negative); rates in milli-percent (`Law.Rate`).
  Life expectancies (EMV) are in hundredths of a year. Where the text gives a formula without rounding, the floor
  of the exact value is used and the exact identity is proved alongside.
* "no prazo de N dias" is counted in calendar days from the trigger (trigger excluded), and an end
  on a Sunday or holiday passes to the next working day (Código Civil, arts. 279 e) and 296,
  `passaFim`). The same for the year of art. 60 n.º 1 and for the 15 October of art. 23 n.º 1.
  "dias úteis" use `Law.Prazos` (`addC pt.biz`). "um ano" is `Law.Prazos.addMonths t 12`.
  Art. 17 n.º 2 «15 dias» is counted as fifteen days; in the other reading (Código Civil, art.
  279 d)) they are two weeks. For the acts of the organs (arts. 14 n.º 2, 17 n.º 2, 37) the other
  reading counts working days (CPA art. 87).
* Arts. 49 n.º 1 and 57 n.º 3: an end of the year of prescription on a Sunday or holiday passes to
  the next working day (Código Civil, arts. 279 e) and 296, `passaFim`). The other reading: a
  prescription is a duration, and its end does not pass.
* Entry into force: [decreto] art. 5 ("primeiro dia do mês seguinte ao da sua publicação", read in this session);
  publication 2015-06-29 is the DR date in the DB header. Hence entry into force 2015-07-01.
* Judgment facts (pleno uso dos direitos, zelo, risco de conflito de interesses, justified absence of vote,
  "situações expressamente reguladas") are `Bool` inputs.
* "maioria de dois terços" is read as "at least 2/3" (`3 * f ≥ 2 * n`).
* Art. 41: `T` cancels: for every `T > 0` the pension is `R / 700` (`pr_indep_of_T`). Not a finding: `R` itself
  grows with the career. n.º 1 says R is updated "nos termos dos n.os 4 e 5" although the update is in n.º 3 (n.º 4
  carries it by reference, n.º 5 is the sustainability factor applied to the pension anyway): a drafting slip with
  no effect.
* Art. 41 n.º 3: update = `min (max ipc 0) cap` with `cap` the RMMG increase of the year. With a zero RMMG increase
  the update is zero whatever the inflation (`update_zero_if_rmmg_frozen`); the order of the two limits matters
  only if `cap < 0` (`clamp_orders_differ_iff`).
* Art. 41-A: the formula simplifies to `MM = 5 × RP / EMV_h`, i.e. `RP / (20 × EMV)` (`mm_simplified`).
* Art. 43 n.os 3–4 overlap for years ≤ 1974; n.º 3 is read as the special rule. For 1974 both give the same value
  (`rmmg_rules_agree_1974`).
* Art. 14 n.º 1 c) and art. 47: 14 counts "membros em efetividade de funções", 47 "membros do conselho geral";
  with vacancies the art. 47 threshold is never easier (`art47_never_easier`).

## Findings
None.

## Notes (not findings)
* [decreto] 3 n.º 6 cites "a obrigação de contribuir prevista no n.º 3 do artigo 79.º"; the current art. 79 n.º 3
  (read in this session, vigor 2019-01-01) is an exemption for trainees with optional payment, so the cross-reference
  points to a later-amended paragraph. The rule is spent (it fixed an effect date in 2015); modelled as a date.
* [decreto] 3 n.º 5 b): a beneficiary who does not communicate keeps the escalão corresponding to the 2015 one, with
  no check against the art. 80 n.º 2 minimum, whereas a communicated choice below the minimum is raised to it
  (`silent_can_stay_below_minimum`). Whether this ever happened depends on the old art. 72 table (not in the DB);
  spent rule (Sep–Dec 2015).
* [decreto] 3 n.os 4–5 tile July–December 2015 with no gap or overlap (`transition_windows_tile`), and n.º 3 hands
  over to the art. 79 n.º 2 schedule that starts in 2017 (`old_rate_hands_over_to_art79`).
* Art. 14 n.º 1 c) i) re-checks a)–f) and h) of art. 6 n.º 2 but not i) (membership of OA/CS organs): joining such an
  organ during the mandate is not a ground under i) (`joining_oa_organ_not_ground_i`); ground iii) may or may not
  cover it ("instituições"). Left as a note.
* Art. 17 n.º 3 applies art. 6 n.º 2 to the ROC member "com as necessárias adaptações" (g) cannot apply literally to
  a ROC firm); art. 20 n.º 3–4 give no default assembly for a dual member who does not communicate.
* Art. 23 n.º 1 documents cover art. 6 n.º 2 c)–f), g), h), i) but not a)–b); the mesa still checks eligibility.
* Art. 60 n.º 3 points to art. 63 (outside the batch): not encoded here.

## Left out
* The art. 80 table (outside the batch, "ver documento original") and the old Portaria 487/83 tables.
* The content of the benefits regulated elsewhere (arts. 46, 63, 101–103 are only inputs).
-/

namespace Law.Acts.DL_119_2015.P013

open Law Law.Date Law.Prazos

/-! ## Calendar helpers -/

/-- Deadline of a period of `n` calendar days counted from `t` (trigger day excluded), the end
passed from a Sunday or holiday. -/
def dayDeadline (t : Date) (n : Nat) : Date := passaFim (addDays t n)

/-- Act `a` done within `n` calendar days of trigger `t`. -/
def withinDays (t a : Date) (n : Nat) : Bool := decide (t ≤ a) && decide (a ≤ dayDeadline t n)

/-- One year after `t` (CC 279 c) style, via `Law.Prazos.addMonths`). -/
def oneYearAfter (t : Date) : Date := addMonths t 12

/-- First day of the `k`-th month after the month of `t`. -/
def firstOfMonthAfter (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, 1⟩

/-- Day `d` of the `k`-th month after the month of `t`. -/
def dayOfMonthAfter (t : Date) (k d : Nat) : Date :=
  let f := firstOfMonthAfter t k
  ⟨f.y, f.m, d⟩

/-! ## [decreto] art. 3 — transition -/

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Publication of DL 119/2015 (DR n.º 124/2015, Série I, 2015-06-29, DB header). -/
def publication : Date := ⟨2015, 6, 29⟩

/-- Source: DL 119/2015 [decreto] art. 5 (vigor 1900-01-01). Entry into force on the first day of the month
following publication. -/
def entryIntoForce : Date := firstOfMonthAfter publication 1

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 7, 1⟩ := by decide

/-- Source: DL 119/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). A benefit of the old Regulamento that the new one
no longer provides lapses on entry into force, unless the situation is expressly regulated. `true` = still held. -/
def oldBenefitHeld (keptInNewReg expresslyRegulated : Bool) (d : Date) : Bool :=
  keptInNewReg || expresslyRegulated || decide (d < entryIntoForce)

/-- Source: DL 119/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). For a kept benefit, the period for exercising it
restarts on entry into force: its start is the entry-into-force date, whatever the old start. -/
def keptBenefitPeriodStart (_oldStart : Date) : Date := entryIntoForce

/-- Source: DL 119/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The old art. 72 n.º 1 contribution rate applies
up to 2016-12-31. -/
def oldRateApplies (d : Date) : Bool := decide (d ≤ ⟨2016, 12, 31⟩)

/-- Source: DL 119/2015 [anexo] art. 79 n.º 2 (vigor 2019-01-01). Contribution rate by year (milli-percent):
2017 19 %, 2018 21 %, 2019 23 %, 2020 and later 24 %; `none` before 2017. -/
def art79Rate (y : Nat) : Option Rate :=
  if y < 2017 then none
  else if y = 2017 then some 19000
  else if y = 2018 then some 21000
  else if y = 2019 then some 23000
  else some 24000

/-- The old rate ends exactly when the art. 79 n.º 2 schedule begins: every year has exactly one regime. -/
theorem old_rate_hands_over_to_art79 (y : Nat) :
    (oldRateApplies ⟨y, 6, 1⟩ = true ↔ art79Rate y = none) := by
  unfold oldRateApplies art79Rate
  by_cases h : y < 2017
  · simp [h]; show (y * 10000 + 6 * 100 + 1 ≤ 2016 * 10000 + 12 * 100 + 31); omega
  · simp only [h, if_false]
    constructor
    · intro hd; simp at hd; exact absurd (show y * 10000 + 6 * 100 + 1 ≤ 2016 * 10000 + 12 * 100 + 31 from hd)
        (by omega)
    · intro hn; split at hn <;> (try split at hn) <;> (try split at hn) <;> simp at hn

/-- Source: DL 119/2015 [decreto] art. 3 n.º 4 (vigor 1900-01-01). For beneficiaries enrolled by entry into force,
the old art. 72 escalões are kept during the two months after the publication month. -/
def oldEscaloesKept (enrolledByEntry : Bool) (d : Date) : Bool :=
  enrolledByEntry && decide (firstOfMonthAfter publication 1 ≤ d) && decide (d < firstOfMonthAfter publication 3)

/-- Source: DL 119/2015 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Deadline (day 15 of the second month after
publication) to communicate the new escalão. -/
def transitionChoiceDeadline : Date := dayOfMonthAfter publication 2 15

/-- Source: DL 119/2015 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The chosen escalão applies from day 1 of the third
month after publication to 2015-12-31. -/
def transitionEscalaoWindow (d : Date) : Bool :=
  decide (firstOfMonthAfter publication 3 ≤ d) && decide (d ≤ ⟨2015, 12, 31⟩)

/-- Source: DL 119/2015 [decreto] art. 3 n.º 5 a), b) (vigor 1900-01-01). Escalão for Sep–Dec 2015: the communicated
one (timely), raised to the art. 80 n.º 2 minimum `minEsc` (an input) if below it (a); without communication, the
escalão corresponding to the one fixed for 2015 (b). -/
def transitionEscalao (communicated : Option Nat) (minEsc prev2015 : Nat) : Nat :=
  match communicated with
  | some e => if e < minEsc then minEsc else e
  | none => prev2015

theorem transition_dates :
    transitionChoiceDeadline = ⟨2015, 8, 15⟩ ∧ firstOfMonthAfter publication 3 = ⟨2015, 9, 1⟩ := by decide

/-- July–December 2015: each day is in exactly one of the n.º 4 window and the n.º 5 window. -/
theorem transition_windows_tile (d : Date) (hv : d.valid = true) (hy : d.y = 2015) (hm : 7 ≤ d.m) :
    oldEscaloesKept true d = !(transitionEscalaoWindow d) := by
  unfold valid at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hv
  have hd : d.d ≤ 31 := by unfold daysInMonth at h4; split at h4 <;> (try split at h4) <;> omega
  rw [Bool.eq_iff_iff]
  simp only [oldEscaloesKept, transitionEscalaoWindow, firstOfMonthAfter, publication, date_le_iff,
    date_lt_iff, key, Bool.true_and, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true',
    Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- A communicated choice never ends below the minimum. -/
theorem communicated_respects_minimum (e minEsc p : Nat) :
    minEsc ≤ transitionEscalao (some e) minEsc p := by
  show minEsc ≤ (if e < minEsc then minEsc else e); split <;> omega

/-- Note: the silent beneficiary keeps the 2015-equivalent escalão even below the minimum. -/
theorem silent_can_stay_below_minimum :
    transitionEscalao none 5 3 < transitionEscalao (some 1) 5 3 := by decide

/-- Source: DL 119/2015 [decreto] art. 3 n.º 6 (vigor 1900-01-01). The contribution obligation referred to in
art. 79 n.º 3 takes effect from 2015-07-01. -/
def art79n3EffectFrom : Date := ⟨2015, 7, 1⟩

theorem art79n3_effect_is_entry : art79n3EffectFrom = entryIntoForce := by decide

/-! ## [anexo] arts. 5, 11, 16 — composition, terms, meetings -/

inductive Profession | advogado | solicitador | roc
  deriving DecidableEq, Repr

def countP (p : Profession) (l : List Profession) : Nat := (l.filter (· == p)).length

/-- Source: DL 119/2015 [anexo] art. 5 n.º 1 (vigor 1900-01-01). The direção has five members: four advogados and one
associado da Câmara dos Solicitadores. -/
def directionComposed (l : List Profession) : Bool :=
  l.length == 5 && countP .advogado l == 4 && countP .solicitador l == 1

/-- Source: DL 119/2015 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Three-year term; members stay in office until the
next direção takes office (so office lasts `max` of term end and next taking of office). -/
def directionTermYears : Nat := 3
def directionInOffice (termStartYear : Nat) (nextTookOffice : Bool) (y : Nat) : Bool :=
  decide (termStartYear ≤ y) && (decide (y < termStartYear + directionTermYears) || !nextTookOffice)

/-- Source: DL 119/2015 [anexo] art. 11 (vigor 1900-01-01). At least three meetings each week; a decision passes by
majority (read: more votes for than half of those voting). -/
def directionMeetingsOk (meetingsThisWeek : Nat) : Bool := decide (3 ≤ meetingsThisWeek)
def directionDecision (votesFor voting : Nat) : Bool := decide (2 * votesFor > voting)

/-- Source: DL 119/2015 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The CF has three effective and three substitute
members, each group one advogado, one solicitador and one ROC (or ROC firm). -/
def cfGroupOk (l : List Profession) : Bool :=
  l.length == 3 && countP .advogado l == 1 && countP .solicitador l == 1 && countP .roc l == 1
def cfComposed (effective substitutes : List Profession) : Bool := cfGroupOk effective && cfGroupOk substitutes

/-- Source: DL 119/2015 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Three-year term coinciding with the direção's. -/
def cfTermYears : Nat := 3
theorem cf_term_matches_direction : cfTermYears = directionTermYears := rfl

/-- Source: DL 119/2015 [anexo] art. 16 n.º 3, 4 (vigor 1900-01-01). The president is the effective advogado
member; at least one meeting a month, majority decisions. -/
def cfPresidentEligible (effectiveMember : Bool) (p : Profession) : Bool := effectiveMember && p == .advogado
def cfMeetingsOk (meetingsThisMonth : Nat) : Bool := decide (1 ≤ meetingsThisMonth)

/-- A valid CF has exactly one person eligible as president among the effective members. -/
theorem cf_president_unique (l : List Profession) (h : cfGroupOk l = true) :
    (l.filter (fun p => cfPresidentEligible true p)).length = 1 := by
  unfold cfGroupOk countP at h
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  simpa [cfPresidentEligible] using h.1.1.2

/-! ## [anexo] art. 6 — eligibility to the direção -/

structure Candidate where
  ordinaryBeneficiary : Bool
  fullRights : Bool            -- a)
  disciplinaryAboveCensure : Bool  -- b)
  convictedListedCrime : Bool  -- c)
  insolventLast5y : Bool       -- d)
  managerOfInsolventLast5y : Bool  -- e)
  financialBoardSeat : Bool    -- f)
  yearsContrib : Nat           -- g) years of enrolment with effective payment
  contribDebt : Bool           -- h)
  oaCsOrganThisMandate : Bool  -- i)

inductive Role | president | member
  deriving DecidableEq

/-- Source: DL 119/2015 [anexo] art. 6 n.º 2 g) (vigor 2021-12-24). 15 years for president, 10 for member. -/
def minYears : Role → Nat
  | .president => 15
  | .member => 10

/-- Source: DL 119/2015 [anexo] art. 6 n.º 2 a)–f), h) (vigor 2021-12-24). The conditions re-checked by art. 14
n.º 1 c) i). -/
def condAtoFH (c : Candidate) : Bool :=
  c.fullRights && !c.disciplinaryAboveCensure && !c.convictedListedCrime && !c.insolventLast5y &&
  !c.managerOfInsolventLast5y && !c.financialBoardSeat && !c.contribDebt

/-- Source: DL 119/2015 [anexo] art. 6 n.º 1, 2 (vigor 2021-12-24). Only ordinary beneficiaries meeting a)–i) at the
time the candidacy is filed can be elected. -/
def eligible (c : Candidate) (r : Role) : Bool :=
  c.ordinaryBeneficiary && condAtoFH c && decide (minYears r ≤ c.yearsContrib) && !c.oaCsOrganThisMandate

theorem president_eligible_imp_member (c : Candidate) :
    eligible c .president = true → eligible c .member = true := by
  unfold eligible minYears
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨⟨a, b⟩, h⟩, d⟩; exact ⟨⟨⟨a, b⟩, by omega⟩, d⟩

/-! ## [anexo] art. 14 — conselho geral powers over the direção -/

/-- Source: DL 119/2015 [anexo] art. 14 n.º 1 c) i)–iii) (vigor 2019-01-01). Grounds for dismissal: no longer meets
art. 6 n.º 2 a)–f), h) (i); lack of availability (ii, judgment); board seat with conflict risk (iii, judgment). -/
def dismissalGround (current : Candidate) (lacksZeal boardWithConflict : Bool) : Bool :=
  !condAtoFH current || lacksZeal || boardWithConflict

/-- Source: DL 119/2015 [anexo] art. 14 n.º 1 c) (vigor 2019-01-01). Dismissal requires two thirds of the members in
office of the conselho geral (read: at least 2/3) and a ground. -/
def canDismiss (inOffice votesFor : Nat) (current : Candidate) (lacksZeal boardWithConflict : Bool) : Bool :=
  decide (3 * votesFor ≥ 2 * inOffice) && dismissalGround current lacksZeal boardWithConflict

/-- Note: joining an OA/CS organ during the mandate (art. 6 n.º 2 i)) is not ground i). -/
theorem joining_oa_organ_not_ground_i :
    let c : Candidate := ⟨true, true, false, false, false, false, false, 20, false, true⟩
    eligible c .member = false ∧ dismissalGround c false false = false := by decide

/-- Source: DL 119/2015 [anexo] art. 14 n.º 2 (vigor 2019-01-01). After a dismissal the conselho geral designates the
substitute, on the direção's proposal, within 30 days, keeping the art. 5 n.º 1 composition and the art. 6 n.º 2
conditions. -/
def substituteOk (dismissal designation : Date) (newDirection : List Profession) (sub : Candidate) : Bool :=
  withinDays dismissal designation 30 && directionComposed newDirection && eligible sub .member

/-- Source: DL 119/2015 [anexo] art. 14 n.º 4 (vigor 2019-01-01). The remuneration committee has three members who
in earlier terms sat on the conselho geral, the direção and the conselho de fiscalização. -/
def remunerationCommitteeOk (members : List (Bool × Bool × Bool)) : Bool :=
  members.length == 3 && members.all (fun (g, d, f) => g && d && f)

/-- Source: DL 119/2015 [anexo] art. 47 (vigor 1900-01-01). Pension subsidies/updates need an actuarial opinion and a
favourable opinion by two thirds of the members of the conselho geral. -/
def subsidyAllowed (actuarialOpinion : Bool) (cgMembers favourable : Nat) : Bool :=
  actuarialOpinion && decide (3 * favourable ≥ 2 * cgMembers)

/-- Art. 47 counts all members, art. 14 those in office: art. 47 is never easier. -/
theorem art47_never_easier (members inOffice f : Nat) (h : inOffice ≤ members) :
    subsidyAllowed true members f = true → 3 * f ≥ 2 * inOffice := by
  unfold subsidyAllowed; simp; omega

/-! ## [anexo] art. 17 — CF election -/

/-- Source: DL 119/2015 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The ROC member is designated by the Ordem dos ROC
within 15 days of the election. -/
def rocDesignationTimely (election designation : Date) : Bool := withinDays election designation 15

/-- Source: DL 119/2015 [anexo] art. 17 n.º 1, 4 (vigor 1900-01-01). Who fills the advogado/solicitador CF seats: the
assemblies that elected the direção, or, if the election is deserted, the conselho geral of the OA / of the CS. -/
inductive CfAppointer | assemblies | oaCsGeneralCouncil
  deriving DecidableEq
def cfAppointer (deserted : Bool) : CfAppointer := if deserted then .oaCsGeneralCouncil else .assemblies

/-! ## [anexo] art. 20 — electorate -/

inductive Kind | ordinario | extraordinario | reformado | invalidez | outro
  deriving DecidableEq

/-- Source: DL 119/2015 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Electors: ordinary, extraordinary, retired or
invalidity-subsidy beneficiaries with no contribution debt on 31 October of the election year and in full rights. -/
def elector (k : Kind) (debtOn31Oct fullRights : Bool) : Bool :=
  k != .outro && !debtOn31Oct && fullRights

/-- Source: DL 119/2015 [anexo] art. 20 n.º 3, 4 (vigor 1900-01-01). A dual member votes in one assembly only and
must notify both mesa presidents by registered letter within 30 days of enrolling in the second association. -/
def dualVotesOk (assembliesVotedIn : Nat) : Bool := decide (assembliesVotedIn ≤ 1)
def dualCommunicationTimely (secondEnrolment letter : Date) : Bool := withinDays secondEnrolment letter 30

/-! ## [anexo] art. 23 — candidacies -/

inductive Body | direcao | conselhoFiscalizacao
  deriving DecidableEq
inductive Assembly | advogados | solicitadores
  deriving DecidableEq

/-- Source: DL 119/2015 [anexo] art. 23 n.º 2, 6 (vigor 1900-01-01). Minimum proposers: direção 120 (advogados) /
40 (solicitadores); CF 60 / 20. -/
def minProposers : Body → Assembly → Nat
  | .direcao, .advogados => 120
  | .direcao, .solicitadores => 40
  | .conselhoFiscalizacao, .advogados => 60
  | .conselhoFiscalizacao, .solicitadores => 20

/-- Source: DL 119/2015 [anexo] art. 23 n.º 1, 2 (vigor 1900-01-01). A list is admissible if filed
by 15 October of the election year (passed from a Sunday or holiday), with a birth certificate under
90 days old, all documents, the candidates' acceptance and enough proposers regularised on 15
October. -/
def candidacyAdmissible (b : Body) (a : Assembly) (electionYear : Nat) (filed certIssued : Date)
    (docsComplete acceptances : Bool) (proposersRegularOn15Oct : Nat) : Bool :=
  decide (filed ≤ passaFim ⟨electionYear, 10, 15⟩) &&
  decide (filed.toDays < certIssued.toDays + 90) &&
  decide (certIssued ≤ filed) && docsComplete && acceptances &&
  decide (minProposers b a ≤ proposersRegularOn15Oct)

/-- Source: DL 119/2015 [anexo] art. 23 n.º 3, 4 (vigor 1900-01-01). The mesa checks eligibility within the three
working days after filing; within the same period proposers may replace ineligible candidates, otherwise the
proposal is annulled. -/
def checkDeadline (filed : Date) : Nat := addC pt.biz filed.toDays 3
def proposalSurvives (filed : Date) (allEligible : Bool) (replacedOn : Option Date) : Bool :=
  allEligible || match replacedOn with
    | some r => decide (r.toDays ≤ checkDeadline filed)
    | none => false

/-- Source: DL 119/2015 [anexo] art. 23 n.º 5 (vigor 1900-01-01). The Caixa sends manifestos not longer than one A4
sheet. -/
def manifestoSent (a4Sheets : Nat) : Bool := decide (a4Sheets ≤ 1)

/-- 15 October 2025 is a Wednesday; the three working days end on Monday 20 October. -/
example : checkDeadline ⟨2025, 10, 15⟩ = Date.toDays ⟨2025, 10, 20⟩ := by decide

/-- 15 October 2023 is a Sunday: a list filed on Monday the 16th is still in time. -/
example : [16, 17].map (fun d => candidacyAdmissible .direcao .advogados 2023 ⟨2023, 10, d⟩
    ⟨2023, 9, 1⟩ true true 120) = [true, false] := by
  decide +kernel

/-! ## [anexo] arts. 25, 26 — vote, convening -/

/-- Source: DL 119/2015 [anexo] art. 25 n.º 1, 3 (vigor 1900-01-01). Voting is compulsory; a non-voter notified by
registered letter has five days to pay the fine (amount fixed yearly by the conselho geral, `fine`) or to justify.
Returns the fine owed. -/
def fineOwed (fine : Nat) (voted : Bool) (notified : Date) (paidOrJustifiedOn : Option Date)
    (justificationAccepted : Bool) : Nat :=
  if voted then 0
  else match paidOrJustifiedOn with
    | some d => if withinDays notified d 5 && justificationAccepted then 0 else fine
    | none => fine

/-- Source: DL 119/2015 [anexo] art. 26 (vigor 1900-01-01). Other meetings: convened by the direção, CF or conselho
geral, or on request of at least 120 (advogados) / 40 (solicitadores) ordinary beneficiaries for plenary sessions,
half of those for sessions by sections. -/
def convenePlenaryMin : Assembly → Nat
  | .advogados => 120
  | .solicitadores => 40
def conveneMin (a : Assembly) (bySections : Bool) : Nat :=
  if bySections then convenePlenaryMin a / 2 else convenePlenaryMin a
def validConvening (byOrgan : Bool) (a : Assembly) (bySections : Bool) (requesters : Nat) : Bool :=
  byOrgan || decide (conveneMin a bySections ≤ requesters)

/-- The convening thresholds equal the candidacy thresholds: direção (plenary) and CF (sections). -/
theorem convening_matches_candidacy (a : Assembly) :
    conveneMin a false = minProposers .direcao a ∧ conveneMin a true = minProposers .conselhoFiscalizacao a := by
  cases a <;> decide

/-! ## [anexo] art. 37 — communications -/

/-- Source: DL 119/2015 [anexo] art. 37 (vigor 2019-01-01). The OA and OSAE communicate enrolment, suspension,
lifting of suspension, cancellation and re-enrolment to the direção within 10 days. -/
def communicationTimely (event comm : Date) : Bool := withinDays event comm 10

/-- Each of these periods ends on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example : fineOwed 100 false ⟨2026, 3, 3⟩ (some ⟨2026, 3, 9⟩) true = 0 ∧
    communicationTimely ⟨2026, 2, 26⟩ ⟨2026, 3, 9⟩ = true ∧
    dualCommunicationTimely ⟨2026, 2, 6⟩ ⟨2026, 3, 9⟩ = true ∧
    rocDesignationTimely ⟨2026, 2, 21⟩ ⟨2026, 3, 9⟩ = true ∧
    substituteOk ⟨2026, 2, 6⟩ ⟨2026, 3, 9⟩
      [.advogado, .advogado, .advogado, .advogado, .solicitador]
      ⟨true, true, false, false, false, false, false, 20, false, false⟩ = true := by
  decide +kernel

/-! ## [anexo] art. 40 — retirement -/

/-- Source: DL 119/2015 [anexo] art. 40 n.º 3 (vigor 2019-01-01). Guarantee period: 10 years for beneficiaries
enrolled from 2015-07-01 or outside arts. 101–103 (input), otherwise 15. -/
def guaranteeYears (enrolment : Date) (inArts101to103 : Bool) : Nat :=
  if decide (⟨2015, 7, 1⟩ ≤ enrolment) || !inArts101to103 then 10 else 15

/-- Source: DL 119/2015 [anexo] art. 40 n.º 1, 2 (vigor 2019-01-01). Right to retirement: age ≥ 65, career ≥ the
guarantee period, no debt, and an application. -/
def retirementRight (age careerYears : Nat) (enrolment : Date) (in101to103 debt applied : Bool) : Bool :=
  decide (65 ≤ age) && decide (guaranteeYears enrolment in101to103 ≤ careerYears) && !debt && applied

theorem guarantee_only_15_or_10 (e : Date) (b : Bool) :
    guaranteeYears e b = 10 ∨ guaranteeYears e b = 15 := by
  unfold guaranteeYears; split <;> simp

/-! ## [anexo] art. 41 — pension -/

/-- Source: DL 119/2015 [anexo] art. 41 n.º 1, 2 (vigor 1900-01-01). `PR = (2 % × T) × (R / (14 × T))` in cents
(floor of the exact value); `T` = complete years (12 months of contributions), `R` = updated total career
remunerations. -/
def pensionMonthly (T R : Nat) : Nat := (2 * T * R) / (1400 * T)

/-- `T` cancels: the pension is `R / 700` for any positive `T`. -/
theorem pr_indep_of_T (T R : Nat) (hT : 0 < T) : pensionMonthly T R = R / 700 := by
  unfold pensionMonthly
  have h1 : 2 * T * R = (2 * T) * R := rfl
  have h2 : 1400 * T = (2 * T) * 700 := by omega
  rw [h1, h2, Nat.mul_div_mul_left R 700 (by omega)]

/-- Complete years from months of contributions (n.º 2). -/
def completeYears (months : Nat) : Nat := months / 12

/-- Source: DL 119/2015 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Yearly update rate: CPI without housing, floored
at zero and capped at the percentage increase of the RMMG in the year (milli-percent). -/
def updateRate (ipc rmmgIncrease : Rate) : Rate := min (max ipc 0) rmmgIncrease

theorem update_zero_if_rmmg_frozen (ipc : Rate) : updateRate ipc 0 = 0 := by
  unfold updateRate; unfold Rate at *; omega

/-- The other order of the two limits differs only when the cap is negative. -/
theorem clamp_orders_differ_iff (ipc cap : Rate) :
    min (max ipc 0) cap ≠ max (min ipc cap) 0 ↔ cap < 0 := by
  unfold Rate at *; omega

/-- Source: DL 119/2015 [anexo] art. 41 n.º 4 (vigor 1900-01-01). A remuneration whose contribution was paid late
gets a yearly update only if the update falls in or after the month of payment (months as indices). -/
def updateApplies (paidLate : Bool) (paymentMonth updateMonth : Nat) : Bool :=
  !paidLate || decide (paymentMonth ≤ updateMonth)

/-- Source: DL 119/2015 [anexo] art. 41 n.º 5–7 (vigor 1900-01-01). `FS = EMV / EMV(i−1)` applied to the pension at
start (or conversion): `EMV` at 65 in the year before the Regulamento's entry into force, `EMV(i−1)` in the year
before the pension start; both INE values, hundredths of a year. -/
def withSustainability (pr emvBase emvPrev : Nat) : Nat := pr * emvBase / emvPrev

theorem sustainability_cuts_when_emv_rises (pr b p : Nat) (h : b ≤ p) :
    withSustainability pr b p ≤ pr := by
  unfold withSustainability
  apply Nat.div_le_of_le_mul
  calc pr * b ≤ pr * p := Nat.mul_le_mul_left pr h
    _ = p * pr := Nat.mul_comm _ _

/-! ## [anexo] art. 41-A — improvement -/

/-- Source: DL 119/2015 [anexo] art. 41-A n.º 2 (vigor 2019-01-01). `MM = (0,7 × RP) / (EMV(idade x) × 14)`, cents
(floor), `RP` the last 12-month group of contributions after retirement, `emvH` in hundredths of a year. -/
def improvementMonthly (rp emvH : Nat) : Nat := (70 * rp * 100) / (emvH * 1400)

theorem mm_simplified (rp emvH : Nat) : improvementMonthly rp emvH = 5 * rp / emvH := by
  unfold improvementMonthly
  have h1 : 70 * rp * 100 = (1400) * (5 * rp) := by omega
  have h2 : emvH * 1400 = 1400 * emvH := Nat.mul_comm _ _
  rw [h1, h2, Nat.mul_div_mul_left _ _ (by omega)]

/-- Source: DL 119/2015 [anexo] art. 41-A n.º 1, 3 (vigor 2019-01-01). Only complete 12-month groups paid by retired
beneficiaries still enrolled count; each improvement is paid from the month after the group is completed. -/
def improvementGroups (stillEnrolled : Bool) (monthsPaidAfterRetirement : Nat) : Nat :=
  if stillEnrolled then monthsPaidAfterRetirement / 12 else 0
def improvementStart (groupCompletedMonth : Nat) : Nat := groupCompletedMonth + 1

/-! ## [anexo] art. 43 — contribution records -/

/-- Source: DL 119/2015 [anexo] art. 43 n.º 2–4 (vigor 1900-01-01). RMMG value to use for a pre-Portaria 487/83 month
(each counts as one RMMG): up to 1974 the highest RMMG of 1974 (n.º 3, special); up to June 1983 the highest RMMG
of the year (n.º 4). `rmmgMax y` = highest RMMG of year `y` (input). -/
def oldMonthValue (rmmgMax : Nat → Nat) (y m : Nat) : Option Nat :=
  if y ≤ 1974 then some (rmmgMax 1974)
  else if y < 1983 ∨ (y = 1983 ∧ m ≤ 6) then some (rmmgMax y)
  else none

theorem rmmg_rules_agree_1974 (f : Nat → Nat) (m : Nat) : oldMonthValue f 1974 m = some (f 1974) := by
  simp [oldMonthValue]

/-! ## [anexo] arts. 49, 57 n.º 3 — prescription -/

/-- Source: DL 119/2015 [anexo] art. 49 n.º 1 (vigor 1900-01-01). A pension instalment prescribes
one year after it falls due, the end passed from a Sunday or holiday (value goes to the assistance
fund, n.º 2). Also art. 57 n.º 3 for the invalidity subsidy and pension. -/
def prescribed (due claim : Date) : Bool := decide (passaFim (oneYearAfter due) < claim)

/-- Source: DL 119/2015 [anexo] art. 57 n.º 3 (vigor 1900-01-01). Invalidity subsidy/pension prescribe as in
art. 49. -/
def invalidityPrescribed (due claim : Date) : Bool := prescribed due claim

/-- Art. 57 n.º 1 a): suspension does not stop prescription, so an instalment withheld for lack of proof of life
and claimed after a year is lost. -/
example : invalidityPrescribed ⟨2024, 3, 31⟩ ⟨2025, 4, 1⟩ = true := by decide +kernel

/-- Due on 8 March 2025: 8 March 2026 is a Sunday, and Monday the 9th is still in time. -/
example : [9, 10].map (fun d => prescribed ⟨2025, 3, 8⟩ ⟨2026, 3, d⟩) = [false, true] := by
  decide +kernel

/-! ## [anexo] arts. 50, 54, 56, 57 — invalidity -/

/-- Source: DL 119/2015 [anexo] art. 50 n.º 1, 3 (vigor 1900-01-01). Invalidity subsidy: career ≥ 10 years, no debt,
definitive incapacity for the profession found by the Caixa's medical board, and an application. -/
def invalidityRight (careerYears : Nat) (debt incapacityFound applied : Bool) : Bool :=
  decide (10 ≤ careerYears) && !debt && incapacityFound && applied

/-- Source: DL 119/2015 [anexo] art. 50 n.º 2 (vigor 1900-01-01). Appeal to a new three-doctor board within 30 days. -/
def invalidityAppealTimely (decision appeal : Date) : Bool := withinDays decision appeal 30
def appealBoardSize : Nat := 3

/-- The 30 days end on Sunday, 8 March 2026: an appeal of Monday the 9th is in time. -/
example : [9, 10].map (fun d => invalidityAppealTimely ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 119/2015 [anexo] art. 54 n.º 1, 3 (vigor 1900-01-01). While under 65, a holder must undergo a new board
three years after the last (or at another date set in the last report), or whenever the direção orders it. -/
def reexamDue (age : Nat) (lastBoardYear : Nat) (otherYear : Option Nat) (direcaoOrders : Bool) (y : Nat) : Bool :=
  decide (age < 65) &&
    (direcaoOrders || decide (y ≥ (match otherYear with | some o => o | none => lastBoardYear + 3)))

/-- Source: DL 119/2015 [anexo] art. 56 (vigor 1900-01-01). At 65 the subsidy is converted into invalidity retirement
pension, with the sustainability factor of art. 41 n.º 5–7. -/
def convertedPension (age subsidy emvBase emvPrev : Nat) : Option Nat :=
  if 65 ≤ age then some (withSustainability subsidy emvBase emvPrev) else none

/-- Re-examination duties (art. 54) end exactly when conversion (art. 56) starts. -/
theorem reexam_and_conversion_disjoint (age l y : Nat) (o : Option Nat) (d : Bool) (b p s : Nat) :
    reexamDue age l o d y = true → convertedPension age s b p = none := by
  unfold reexamDue convertedPension
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h, _⟩; simp; omega

/-- Source: DL 119/2015 [anexo] art. 57 n.º 1, 2 (vigor 1900-01-01). Subsidy status: extinct if the board declares the
holder fit; suspended without annual proof of life (art. 46) or if the holder keeps practising. -/
inductive Status | paid | suspended | extinct
  deriving DecidableEq
def invalidityStatus (foundFit proofOfLife practising : Bool) : Status :=
  if foundFit then .extinct else if !proofOfLife || practising then .suspended else .paid

/-! ## [anexo] arts. 58, 60 — death subsidy -/

inductive Claimant | spouse | children | none
  deriving DecidableEq

/-- Source: DL 119/2015 [anexo] art. 58 (vigor 1900-01-01). On the death of a beneficiary with ≥ 5 years of career and
no debt, the surviving spouse or, failing one, the children may claim. -/
def deathClaimant (careerYears : Nat) (debt spouseExists childrenExist : Bool) : Claimant :=
  if 5 ≤ careerYears && !debt then
    (if spouseExists then .spouse else if childrenExist then .children else .none)
  else .none

/-- Source: DL 119/2015 [anexo] art. 60 n.º 1 (vigor 1900-01-01). The claim must be made within one year of the
death, under penalty of lapse; the end passes from a Sunday or holiday. -/
def deathClaimTimely (death claim : Date) : Bool :=
  decide (death ≤ claim) && decide (claim ≤ passaFim (oneYearAfter death))

/-- The year from 8 March 2025 ends on a Sunday: a claim of Monday, 9 March 2026, is in time. -/
example : [9, 10].map (fun d => deathClaimTimely ⟨2025, 3, 8⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- The career thresholds are nested: death subsidy (5) < invalidity (10) ≤ every retirement guarantee period. -/
theorem career_thresholds_nested (e : Date) (b : Bool) :
    5 < 10 ∧ 10 ≤ guaranteeYears e b := by
  rcases guarantee_only_15_or_10 e b with h | h <;> omega

end Law.Acts.DL_119_2015.P013
