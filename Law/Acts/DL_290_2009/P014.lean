import Law.Common

/-!
# DL 290/2009 (regime jurídico de apoio ao emprego de pessoas com deficiência e incapacidade), batch 014

## Articles formalized
Corpo: 74 (procedure for the initial assessment of work capacity), 77 (review of the assessment),
78 (Marca Entidade Empregadora Inclusiva: nature and eligibility), 79 (levels of distinction),
93 (transitional provision), 96 (entry into force).

## Triaged
None.

## Modelling choices and readings
* Art. 74 n.º 1-2: the team has three technicians, at least one from the technical team of the centro de emprego
  protegido or of the promoting entity; "em casos especiais e devidamente justificados" (a `Bool` input) lets up to
  two more technicians join, so the size is 3 (ordinary) or 3-5 (justified). n.º 3 is a "designadamente" list of
  contents and is not encoded. n.º 5-7 are encoded as an ordering: the parecer of n.º 7 may only be issued once the
  report of n.º 5 and the validated report of n.º 6 d) exist; n.º 6 c) (risk analysis "efetuada por médico") is a
  `Bool` input to the centre's report. n.º 8: "não deve ultrapassar os dois meses" is start + 2 calendar months,
  clamped to the last day of the month when that day does not exist (the statute gives no counting rule).
* Art. 77 n.º 1: times are whole years from integration. a) first review at year 3; b) from then on every five years,
  "num máximo de três reavaliações". Two readings of that cap: (A) three reviews after the first one (years 8, 13, 18),
  (B) three reviews in all counting the first (years 3, 8, 13). `cap_readings_differ` shows they differ exactly at
  year 18. The periodic schedule is anchored on the year-3 review of a); a review on "alterações relevantes" (n.º 2)
  is an extra, unscheduled review and is not counted against the cap (the text does not say it is).
  c) sends to art. 71 n.º 4 (read from the DB): when a b) review leads to the 1st escalão, a new review is due at the
  end of its concession period, which art. 71 n.º 3 sets at three years. `art71_review_precedes_next_periodic` shows
  that review always falls two years before the next b) review.
* Art. 78/79: the Marca is awarded every two years (the first award year is not in the text: a parameter). Eligibility
  needs compliance with art. 5 (an input; its requisites are encoded elsewhere), contribution to an inclusive labour
  market (an input), evidence of open and inclusive practices in at least one of the four domains of art. 78 n.º 2 in
  the two years before the candidacy year (art. 79 n.º 1), and the jury's decision (art. 78 n.º 3). Art. 78 n.º 2
  ("se distingam ... nos seguintes domínios") could be read as requiring all four domains; art. 79 n.º 1 ("em, pelo
  menos, um dos domínios") settles it as at least one, and is followed. Excellence (art. 79 n.º 2) needs the Marca
  plus exemplary practices in all four domains.
* Art. 96: "30 dias após a data da sua publicação" is publication (2009-10-12, DR n.º 197/2009 as shown in the DB
  header) + 30 days, i.e. 2009-11-11. Art. 93 n.º 1: existing centres and enclaves stay under DL 40/83 during the 90
  days following entry into force, i.e. through 2010-02-09 (read as entry + 90, inclusive). That window is spent;
  it is still encoded because it is a dated rule. n.º 3: application of art. 5 n.º 2-3 depends on the technical
  conditions being met (an input).

## Findings
None.

## Left out
Art. 74 n.º 3-4 and n.º 6 a)-b) (contents of the assessment), art. 77 n.º 3-5 (procedure by reference to arts. 74-76
and articulation with the entities' teams), art. 93 n.º 2 (IEFP's duty to adapt cooperation instruments).
-/

namespace Law.Acts.DL_290_2009.P014

open Law

/-! ## Art. 74: initial assessment -/

/-- Source: DL 290/2009 [corpo] art. 74 n.º 1 (vigor 2013-09-12). The assessment team: base technicians,
how many of them belong to the CEP / promoting entity team, and complementary technicians added under n.º 2. -/
structure Team where
  base : Nat
  fromCepOrEntity : Nat
  complementary : Nat
  deriving Repr

/-- Source: DL 290/2009 [corpo] art. 74 n.º 1 e n.º 2 (vigor 2013-09-12). Lawful composition: exactly three base
technicians, at least one of them from the CEP / promoting entity team; up to two complementary technicians only in
special, duly justified cases. -/
def teamLawful (t : Team) (specialJustified : Bool) : Bool :=
  t.base == 3 && 1 ≤ t.fromCepOrEntity && t.fromCepOrEntity ≤ t.base &&
  (if specialJustified then t.complementary ≤ 2 else t.complementary == 0)

def Team.size (t : Team) : Nat := t.base + t.complementary

theorem team_size_bounds (t : Team) (s : Bool) (h : teamLawful t s = true) :
    3 ≤ t.size ∧ t.size ≤ 5 ∧ (s = false → t.size = 3) := by
  unfold teamLawful at h
  cases s <;> simp_all [Team.size] <;> omega

/-- Last day of a month, clamped day arithmetic for "N meses". -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 290/2009 [corpo] art. 74 n.º 8 (vigor 2013-09-12). The procedure for determining work capacity
must not last more than two months from its start. -/
def procedureInTime (start finish : Date) : Bool :=
  decide (finish ≤ addMonths start 2)

example : addMonths ⟨2025, 12, 31⟩ 2 = ⟨2026, 2, 28⟩ := by decide
example : procedureInTime ⟨2025, 1, 15⟩ ⟨2025, 3, 15⟩ = true := by decide
example : procedureInTime ⟨2025, 1, 15⟩ ⟨2025, 3, 16⟩ = false := by decide

/-- Source: DL 290/2009 [corpo] art. 74 n.º 5, n.º 6 c)-d) e n.º 7 (vigor 2013-09-12). State of the procedure. -/
structure Procedure where
  teamReportSent : Bool        -- n.º 5: report sent to the centro de recursos
  medicalRiskAnalysis : Bool   -- n.º 6 c): risk analysis done by a doctor
  jointValidation : Bool       -- n.º 6 d): validated jointly with the team, reasoned report drawn up

/-- Source: DL 290/2009 [corpo] art. 74 n.º 6 e n.º 7 (vigor 2013-09-12). The team may issue its parecer on the work
capacity only on the basis of the n.º 5 report and the n.º 6 d) report, which itself rests on the n.º 5 report and
includes the medical risk analysis of n.º 6 c). -/
def parecerMayIssue (p : Procedure) : Bool :=
  p.teamReportSent && p.medicalRiskAnalysis && p.jointValidation

theorem no_parecer_without_doctor (p : Procedure) (h : p.medicalRiskAnalysis = false) :
    parecerMayIssue p = false := by
  simp [parecerMayIssue, h]

/-! ## Art. 77: review of the assessment -/

/-- Source: DL 290/2009 [corpo] art. 77 n.º 1 a) (vigor 2015-06-22). First review after the first three years of
integration. -/
def firstReviewYear : Nat := 3

/-- Source: DL 290/2009 [corpo] art. 77 n.º 1 b) (vigor 2015-06-22). Periodic reviews every five years after the
first review, at most three. `countsFirst = false`: reading (A), three reviews besides the first;
`countsFirst = true`: reading (B), three in all. -/
def periodicReviewDue (countsFirst : Bool) (year : Nat) : Bool :=
  if year = firstReviewYear then true
  else if year > firstReviewYear ∧ (year - firstReviewYear) % 5 = 0 then
    let k := (year - firstReviewYear) / 5   -- k-th review after the first
    if countsFirst then k ≤ 2 else k ≤ 3
  else false

/-- Source: DL 290/2009 [corpo] art. 71 n.º 3 (vigor 2015-06-22). The 1st-escalão comparticipação is granted for
three years. -/
def firstEscalaoPeriod : Nat := 3

/-- Source: DL 290/2009 [corpo] art. 77 n.º 1 c) (vigor 2015-06-22), art. 71 n.º 4 (vigor 2015-06-22). After a b)
review at year `t` that moves the worker to the 1st escalão, a new review is due at the end of the concession period. -/
def art71ReviewYear (t : Nat) : Nat := t + firstEscalaoPeriod

/-- Source: DL 290/2009 [corpo] art. 77 n.º 1 e n.º 2 (vigor 2015-06-22). A review is due in `year` if it is a
periodic one, an art. 71 n.º 4 one (`firstEscalaoAfter = some t` for the b) review year `t`), or relevant changes
occurred. -/
def reviewDue (countsFirst : Bool) (firstEscalaoAfter : Option Nat) (relevantChange : Bool) (year : Nat) : Bool :=
  periodicReviewDue countsFirst year ||
  (match firstEscalaoAfter with
   | some t => year == art71ReviewYear t
   | none => false) ||
  relevantChange

/-- The two readings of "num máximo de três reavaliações" coincide everywhere except year 18. -/
theorem cap_readings_differ (y : Nat) :
    periodicReviewDue true y ≠ periodicReviewDue false y ↔ y = 18 := by
  unfold periodicReviewDue firstReviewYear
  constructor
  · intro h
    by_cases h3 : y = 3
    · simp [h3] at h
    · by_cases hc : y > 3 ∧ (y - 3) % 5 = 0
      · simp only [h3, hc, if_false, if_true, and_self] at h
        by_cases hk : (y - 3) / 5 ≤ 2
        · have : (y - 3) / 5 ≤ 3 := by omega
          simp [hk, this] at h
        · by_cases hk3 : (y - 3) / 5 ≤ 3
          · omega
          · simp [hk, hk3] at h
      · simp [h3, hc] at h
  · intro h; subst h; decide

/-- Under reading (A) there is no periodic review after year 18; under (B) none after year 13. -/
theorem last_periodic_review (y : Nat) :
    (periodicReviewDue false y = true → y ≤ 18) ∧ (periodicReviewDue true y = true → y ≤ 13) := by
  unfold periodicReviewDue firstReviewYear
  constructor <;> intro h
  all_goals
    by_cases h3 : y = 3
    · omega
    · by_cases hc : y > 3 ∧ (y - 3) % 5 = 0
      · simp only [h3, hc, if_false, if_true] at h
        simp at h
        omega
      · simp [h3, hc] at h

/-- An art. 71 n.º 4 review after a periodic b) review always comes two years before the next periodic review. -/
theorem art71_review_precedes_next_periodic (t : Nat) :
    art71ReviewYear t + 2 = t + 5 := by
  simp [art71ReviewYear, firstEscalaoPeriod]

/-! ## Art. 78-79: Marca Entidade Empregadora Inclusiva -/

/-- Source: DL 290/2009 [corpo] art. 78 n.º 2 (vigor 2015-06-22). The four domains. -/
inductive Domain
  | recruitment   -- a) recrutamento, desenvolvimento e progressão
  | retention     -- b) manutenção e retoma
  | accessibility -- c) acessibilidades
  | community     -- d) serviço e relação com a comunidade
  deriving DecidableEq, Repr

def Domain.all : List Domain := [.recruitment, .retention, .accessibility, .community]

/-- Source: DL 290/2009 [corpo] art. 78 n.º 2 (vigor 2015-06-22). The Marca is awarded every two years; the first
award year is a parameter. -/
def isAwardYear (firstAward year : Nat) : Bool :=
  firstAward ≤ year && (year - firstAward) % 2 == 0

/-- Source: DL 290/2009 [corpo] art. 79 n.º 1 (vigor 2015-06-22). Open and inclusive practices evidenced in at
least one domain in the two years before the candidacy year. -/
def practicesEvidenced (practice : Nat → Domain → Bool) (candidacyYear : Nat) : Bool :=
  Domain.all.any fun d => practice (candidacyYear - 2) d || practice (candidacyYear - 1) d

/-- Source: DL 290/2009 [corpo] art. 78 n.º 2-3 (vigor 2015-06-22), art. 79 n.º 1 (vigor 2015-06-22). Award of the
Marca: award year, art. 5 compliance, contribution to an inclusive market, practices in at least one domain, jury. -/
def marcaAwarded (firstAward candidacyYear : Nat) (meetsArt5 contributesInclusive juryDecides : Bool)
    (practice : Nat → Domain → Bool) : Bool :=
  isAwardYear firstAward candidacyYear && meetsArt5 && contributesInclusive &&
  practicesEvidenced practice candidacyYear && juryDecides

/-- Source: DL 290/2009 [corpo] art. 79 n.º 2 (vigor 2015-06-22). Excellence: the Marca plus exemplary practices in
all four domains. -/
def excellenceAwarded (firstAward candidacyYear : Nat) (meetsArt5 contributesInclusive juryDecides : Bool)
    (practice : Nat → Domain → Bool) (exemplary : Domain → Bool) : Bool :=
  marcaAwarded firstAward candidacyYear meetsArt5 contributesInclusive juryDecides practice &&
  Domain.all.all exemplary

theorem excellence_implies_marca (f c : Nat) (a b j : Bool) (p : Nat → Domain → Bool) (e : Domain → Bool)
    (h : excellenceAwarded f c a b j p e = true) : marcaAwarded f c a b j p = true := by
  simp only [excellenceAwarded, Bool.and_eq_true] at h; exact h.1

theorem no_marca_without_art5 (f c : Nat) (b j : Bool) (p : Nat → Domain → Bool) :
    marcaAwarded f c false b j p = false := by
  simp [marcaAwarded]

/-- No two consecutive years are both award years. -/
theorem award_not_consecutive (f y : Nat) :
    ¬ (isAwardYear f y = true ∧ isAwardYear f (y + 1) = true) := by
  simp [isAwardYear]; omega

/-! ## Art. 93, 96: transitional provision and entry into force -/

/-- Source: DL 290/2009 [corpo] art. 96 (vigor 1900-01-01). Entry into force 30 days after publication (2009-10-12). -/
def publication : Date := ⟨2009, 10, 12⟩
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 290/2009 [corpo] art. 93 n.º 1 (vigor 2015-06-22). Centres and enclaves operating on entry into force
stay under DL 40/83 during the 90 days following that date. -/
def underOldRegime (operatingAtEntry : Bool) (d : Date) : Bool :=
  operatingAtEntry && decide (entryIntoForce ≤ d) && decide (d ≤ entryIntoForce.addDays 90)

/-- Source: DL 290/2009 [corpo] art. 93 n.º 3 (vigor 2015-06-22). Art. 5 n.º 2-3 (paperless procedure, document
dispensation) apply only once the technical conditions are met. -/
def art5DematerialisedApplies (technicalConditionsMet : Bool) : Bool := technicalConditionsMet

theorem entry_date : entryIntoForce = ⟨2009, 11, 11⟩ := by
  show Date.addDays ⟨2009, 10, 12⟩ 30 = _; decide
theorem old_regime_end : entryIntoForce.addDays 90 = ⟨2010, 2, 9⟩ := by
  rw [entry_date]; decide

/-- The transitional window is spent at the DB snapshot. -/
theorem old_regime_spent : underOldRegime true snapshot = false := by
  simp only [underOldRegime, old_regime_end]; decide

end Law.Acts.DL_290_2009.P014
