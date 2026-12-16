import Law.Common

/-!
# Varios batch 1920 — DL 117/2009, DL 98/2011, DL 203/2012, DL 136/2012, DL 2/2018, DL 50/2019,
# DL 5/2019, DL 57-A/2024

## Articles formalized
* DL 117/2009 [decreto] art. 7: recruitment pool of zone team leaders / guards, 3-year commission renewable at
  most twice, termination at any time with 30 days' notice, automatic end at the end of the school year in which
  the holder turns 67, immediate end / suspension on statutory grounds.
* DL 98/2011 [corpo] art. 9: 9-member consultative council, at least two ordinary meetings a year, extraordinary
  meeting when convened by the president or requested by one third of the members, guests without vote.
* DL 98/2011 [corpo] art. 23 n.º 1: FDTI organs must promote extinction within 30 business days.
* DL 203/2012 [corpo] art. 7: IGFCSS consultative council size and voting members, 3-year renewable term,
  no remuneration.
* DL 203/2012 [corpo] art. 15: department directors paid 80 % of the board member's base pay and representation.
* DL 203/2012 [corpo] art. 15-A: at most four multidisciplinary teams at once, coordinator pay up to 80 % of a
  board member's, with option for the original salary.
* DL 203/2012 [corpo] art. 16: FEFSS capital roll-forward (n.os 5–7), two-year pension coverage objective (n.º 8),
  calendar-year accounts (n.º 12), netting of derivatives / accrued interest into a revenue line (n.º 11 a)–b)).
* DL 136/2012 [corpo] art. 13: INE intermediate managers' pay percentages (75 / 65 / 55 / 50 %) and the CSE
  secretary (= director of services, 3-year renewable commission).
* DL 2/2018 [corpo] art. 7: evaluation within 12 months of 2019-01-01 (effects date read from art. 8 n.º 1).
* DL 50/2019 [corpo] art. 3 n.º 3 b)–d): routes for RLL / RLR replacement engines (cut-off 2011-12-31) and the
  cumulative conditions of d) (project advanced on 2016-10-06, disproportionate cost).
* DL 50/2019 [corpo] art. 14 n.os 3–4: cotton-harvester engines exempt from the prior legislation and outside
  the Regulation until 2026-09-17.
* DL 5/2019 [decreto] arts. 3–6: eligibility for debt-settlement agreements (no debt falling due after
  2018-12-31 left unpaid; prior agreements up to 2018-12-31), 25-year cap, cut to 5 years without assignment in
  12 months, interest = 2017 OT-10y average + 1.5 pp, 30 % interest reduction lost retroactively on default,
  revised rate never above the current one, assignment effective only from notification, minimum account balance
  of six months of debt service, transfer orders by the end of the following month, set-off / retention of
  dividends on default.
* DL 57-A/2024 [corpo] art. 1 (school year 2024-2025, support until 2027-07-31, consistent with art. 18 n.º 2),
  art. 5 (minimum 5 business-day opening, mandatory contents a)–k) of the notice), art. 8 (internal mobility open
  5 business days after the definitive list), art. 12 (presentation in 5 business days, impediment report,
  annulment), art. 13 (career entry: definitive / provisional, 4-year consolidation, extension up to 2 years).

## Modelling choices and readings
* Business days: Monday–Friday not in a user-supplied `holiday` predicate, counted from the day after the trigger.
  DL 98/2011 art. 23 and DL 57-A/2024 art. 12 n.º 2 do not state the trigger of their periods: it is an input.
* Years are added on the calendar (`addYears`); a 29 February start is left as an invalid date (not resolved).
* DL 117/2009 art. 7 n.º 5: "fim do ano lectivo" is not defined in the article; the school-year end is a function
  input. N.º 6 "razões estatutárias" is a Bool input.
* DL 5/2019 art. 3 n.º 1: "não tenham qualquer dívida que se tenha vencido e não tenha sido paga ... após 31 de
  dezembro de 2018" read as: every debt falling due after 2018-12-31 has been paid.
* DL 5/2019 art. 6 n.º 2: "seis meses do serviço da dívida" is the sum of the next six monthly instalments (input).
* DL 203/2012 art. 16 n.º 8 is an objective ("tem por objetivo"), modelled as a test, not as a constraint.
* Pay: `scaled base r` in 10⁻⁵ cent, exact.

## Findings
None.

## Notes (not findings)
* DL 5/2019 art. 4 n.º 5 grants the 30 % reduction for debts "previstas nos n.os 2 e 3 do artigo anterior";
  art. 3 n.º 2 was revoked by Lei 2/2020 art. 128 n.º 13. Read literally the reduction now only reaches n.º 3
  debts (`reduction_literal_only_n3`). The original n.º 2 text is not in the DB, and Lei 2/2020 art. 128 n.º 14
  separately grants the 30 % reduction for 2020 agreements, so this is recorded as a note.
* DL 5/2019 art. 4 n.º 2 still says "cumulativamente" though only a) survives (b), c) revoked): harmless.
* DL 5/2019 art. 7 is truncated in the DB ("celebrados até 31 de dezembro de"): triaged data-gap.
* DL 50/2019 art. 14 n.os 3–4: cotton-harvester engines are under neither regime until 2026-09-17
  (`cotton_harvester_gap`); this is the Regulation's own derogation (art. 58 n.º 12), and the date has passed.
* DL 2/2018 art. 7: the deadline (2020-01-01) is spent before the DB snapshot (`evaluation_deadline_spent`).
* DL 203/2012: the art. 15-A coordinator cap equals the art. 15 director pay (both 80 %).

## Left out (triaged)
DL 117/2009 arts. 3, 12; DL 98/2011 art. 21-A; DL 5/2019 art. 7 (data-gap).
-/

namespace Law.Acts.Varios.P1920
open Law

/-! ## Calendar helpers -/

/-- A business day: Monday–Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- The `n`-th business day after `t` (counting starts the next day); `fuel` bounds the search. -/
def addBusinessDaysAux (holiday : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | _ + 1, t, 0 => t
  | fuel + 1, t, n + 1 =>
    let t' := t.addDays 1
    if isBusinessDay holiday t' then addBusinessDaysAux holiday fuel t' n
    else addBusinessDaysAux holiday fuel t' (n + 1)

def addBusinessDays (holiday : Date → Bool) (t : Date) (n : Nat) : Date :=
  addBusinessDaysAux holiday (7 * n + 400) t n

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-- Last day of the month following (y, m). -/
def endOfNextMonth (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 31⟩ else ⟨y, m + 1, Date.daysInMonth y (m + 1)⟩

/-! ## DL 117/2009 — chefes de equipa de zona e vigilantes -/

/-- Background of a candidate (n.º 1). -/
inductive Background
  | securityForces | armedForces | criminalPolice | other
  deriving DecidableEq, Repr

/-- Source: DL 117/2009 [decreto] art. 7 n.º 1 (vigor 2015-08-11). Recruited exclusively from retired members or
reservists out of active service (or equivalent) of the security forces, armed forces or criminal police bodies. -/
def mayBeRecruited (retiredOrReservistOutOfService : Bool) (b : Background) : Bool :=
  retiredOrReservistOutOfService && b != .other

/-- Source: DL 117/2009 [decreto] art. 7 n.º 3 (vigor 2015-08-11). Each commission lasts three years and may be
renewed at most twice: a renewal is allowed only while fewer than two have taken place. -/
def mayRenew (renewalsSoFar : Nat) : Bool := decide (renewalsSoFar < 2)

/-- Source: DL 117/2009 [decreto] art. 7 n.º 3 (vigor 2015-08-11). End of the current term after `renewals`
renewals (each term 3 years, counted from the start of the first). -/
def termEnd (start : Date) (renewals : Nat) : Date := addYears start (3 * (renewals + 1))

/-- Source: DL 117/2009 [decreto] art. 7 n.º 4 (vigor 2015-08-11). Termination at any time by the head of
service or the worker takes effect 30 days after the notice. -/
def noticeEnd (notice : Date) : Date := notice.addDays 30

/-- Source: DL 117/2009 [decreto] art. 7 n.º 5 (vigor 2015-08-11). The commission ends at the end of the school
year in which the holder turns 67 (`schoolYearEnd d` = end of the school year containing `d`, an input). -/
def ageCapEnd (schoolYearEnd : Date → Date) (birth : Date) : Date := schoolYearEnd (addYears birth 67)

/-- Source: DL 117/2009 [decreto] art. 7 n.os 3-6 (vigor 2015-08-11). Date the commission ends: the earliest of
the term end, the age cap and any notice; immediately (`today`) if statutory grounds make it untenable (n.º 6). -/
def commissionEnd (schoolYearEnd : Date → Date) (start birth today : Date) (renewals : Nat)
    (notice : Option Date) (statutoryBar : Bool) : Date :=
  if statutoryBar then today
  else
    let base := dmin (termEnd start renewals) (ageCapEnd schoolYearEnd birth)
    match notice with
    | none => base
    | some n => dmin base (noticeEnd n)

/-- At most three terms in total: no renewal after the second one. -/
theorem no_third_renewal (r : Nat) (h : mayRenew r = true) : r + 1 ≤ 2 := by
  simp [mayRenew] at h; omega

/-- The longest possible commission is nine years. -/
theorem max_nine_years (s : Date) (r : Nat) (h : r ≤ 2) : (termEnd s r).y ≤ s.y + 9 := by
  simp [termEnd, addYears]; omega

theorem dmin_le_left (a b : Date) : dmin a b ≤ a := by
  unfold dmin; split
  · show a.key ≤ a.key; exact Nat.le_refl _
  · rename_i h; have h' : ¬ a.key ≤ b.key := h; show b.key ≤ a.key; omega

theorem dmin_le_right (a b : Date) : dmin a b ≤ b := by
  unfold dmin; split
  · assumption
  · show b.key ≤ b.key; exact Nat.le_refl _

theorem ends_by_age_cap (sye : Date → Date) (s b t : Date) (r : Nat) (n : Option Date) :
    commissionEnd sye s b t r n false ≤ ageCapEnd sye b := by
  simp only [commissionEnd, Bool.false_eq_true, ↓reduceIte]
  cases n with
  | none => exact dmin_le_right _ _
  | some n =>
    have h1 := dmin_le_left (dmin (termEnd s r) (ageCapEnd sye b)) (noticeEnd n)
    have h2 := dmin_le_right (termEnd s r) (ageCapEnd sye b)
    exact Nat.le_trans h1 h2

/-! ## DL 98/2011 — IPDJ -/

/-- Source: DL 98/2011 [corpo] art. 9 n.º 2 (vigor 2014-09-04). The consultative council has nine members
(president plus eight designated representatives, a)–i)). -/
def ipdjCouncilMembers : Nat := 1 + 8

/-- Source: DL 98/2011 [corpo] art. 9 n.º 4 (vigor 2014-09-04). At least two ordinary meetings a year. -/
def ordinaryMeetingsOk (meetingsInYear : Nat) : Bool := decide (2 ≤ meetingsInYear)

/-- Source: DL 98/2011 [corpo] art. 9 n.º 4 (vigor 2014-09-04). An extraordinary meeting is due when convened by
the president or requested by one third of the members. -/
def extraordinaryMeetingDue (convenedByPresident : Bool) (requesters members : Nat) : Bool :=
  convenedByPresident || decide (members ≤ 3 * requesters)

/-- Source: DL 98/2011 [corpo] art. 9 n.º 5 (vigor 2014-09-04). Guests called by the president take part without
vote: only members vote. -/
def votes (isMember : Bool) : Bool := isMember

/-- With nine members, three requesters suffice and two do not. -/
theorem ipdj_three_requesters :
    extraordinaryMeetingDue false 3 ipdjCouncilMembers = true ∧
    extraordinaryMeetingDue false 2 ipdjCouncilMembers = false := by decide

/-- Source: DL 98/2011 [corpo] art. 23 n.º 1 (vigor 2014-09-04). The FDTI organs must promote the steps toward
extinction within 30 business days; the start of the period is not stated in the article (input). -/
def fdtiExtinctionDeadline (holiday : Date → Bool) (start : Date) : Date :=
  addBusinessDays holiday start 30

example : fdtiExtinctionDeadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2027, 1, 22⟩ := by decide +kernel

/-! ## DL 203/2012 — IGFCSS -/

/-- Source: DL 203/2012 [corpo] art. 7 n.º 2 (vigor 2026-03-01). Members: three institutional representatives
(a), one per CPCS social partner (b), one IGFCSS representative (c), three personalities (d). -/
def igfcssCouncilSize (socialPartners : Nat) : Nat := 3 + socialPartners + 1 + 3

/-- Source: DL 203/2012 [corpo] art. 7 n.º 4 (vigor 2026-03-01). The IGFCSS representative (c) has no vote. -/
def igfcssVotingMembers (socialPartners : Nat) : Nat := igfcssCouncilSize socialPartners - 1

/-- Source: DL 203/2012 [corpo] art. 7 n.º 2 (vigor 2026-03-01). Members are designated for three years,
renewable. -/
def igfcssMandateEnd (designation : Date) : Date := addYears designation 3

/-- Source: DL 203/2012 [corpo] art. 7 n.º 6 (vigor 2026-03-01). Participation is unpaid. -/
def igfcssCouncilPay : Cents := 0

theorem igfcss_voting (p : Nat) : igfcssVotingMembers p = 6 + p := by
  simp [igfcssVotingMembers, igfcssCouncilSize]; omega

/-- Source: DL 203/2012 [corpo] art. 15 n.º 2 (vigor 2026-03-01). Department directors (1st-degree intermediate
managers): base pay and representation = 80 % of the board member's, in 10⁻⁵ cent. -/
def igfcssDirectorPay (vogalAmount : Cents) : Int := scaled vogalAmount 80000

/-- Source: DL 203/2012 [corpo] art. 15-A n.º 1 (vigor 2026-03-01). A new multidisciplinary team needs exceptional,
reasoned grounds and fewer than four already in operation. -/
def mayCreateTeam (justified : Bool) (teamsRunning : Nat) : Bool := justified && decide (teamsRunning < 4)

/-- Source: DL 203/2012 [corpo] art. 15-A n.º 4 (vigor 2026-03-01). Coordinator pay: up to 80 % of the board
member's pay, unless the coordinator opts for the original salary. -/
def coordinatorPayOk (optsOrigin : Bool) (offered originPay vogalPay : Cents) : Bool :=
  if optsOrigin then offered == originPay else decide (offered * 100000 ≤ scaled vogalPay 80000)

theorem never_five_teams (j : Bool) (n : Nat) (h : mayCreateTeam j n = true) : n + 1 ≤ 4 := by
  simp [mayCreateTeam] at h; omega

/-- Cross-check art. 15 / 15-A: a coordinator (not opting for origin pay) never earns more than a director. -/
theorem coordinator_le_director (o v : Cents) (h : coordinatorPayOk false o 0 v = true) :
    o * 100000 ≤ igfcssDirectorPay v := by
  simpa [coordinatorPayOk, igfcssDirectorPay] using h

/-- Source: DL 203/2012 [corpo] art. 16 n.os 5-7 (vigor 1900-01-01). FEFSS capital roll-forward: plus amounts
allocated by law / order and the year's results (capitalisation), minus stabilisation transfers. -/
def fefssCapitalNext (capital allocations results transfers : Cents) : Cents :=
  capital + allocations + results - transfers

/-- Source: DL 203/2012 [corpo] art. 16 n.º 8 (vigor 1900-01-01). Objective: capital covers foreseeable pension
expenditure for at least two years. -/
def fefssCoverageMet (capital annualPensionExpense : Cents) : Bool :=
  decide (2 * annualPensionExpense ≤ capital)

/-- Source: DL 203/2012 [corpo] art. 16 n.º 11 a)-b) (vigor 1900-01-01). Derivative (or accrued-interest)
receipts net of the matching expenses; the balance is always booked as revenue (it can be negative). -/
def fefssNettedRevenue (receipts expenses : Cents) : Cents := receipts - expenses

/-- Source: DL 203/2012 [corpo] art. 16 n.º 12 (vigor 1900-01-01). The financial year is the calendar year;
accounts close on 31 December. -/
def fefssAccountsClose (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Results-only growth: with no allocations or transfers, the coverage objective is kept when results are ≥ 0. -/
theorem coverage_kept (c r e : Cents) (hc : fefssCoverageMet c e = true) (hr : 0 ≤ r) :
    fefssCoverageMet (fefssCapitalNext c 0 r 0) e = true := by
  simp only [fefssCoverageMet, fefssCapitalNext, decide_eq_true_eq] at *
  have h1 : (2 : Int) * e ≤ c := hc
  have h2 : (0 : Int) ≤ r := hr
  show (2 : Int) * e ≤ c + 0 + r - 0
  omega

/-! ## DL 136/2012 — INE -/

/-- Posts of art. 13. -/
inductive InePost
  | departmentDirector | deputyDirector | servicesDirector | nucleusDirector | cseSecretary
  deriving DecidableEq, Repr

/-- Source: DL 136/2012 [corpo] art. 13 n.os 1-2 (vigor 2026-12-01). Degree of intermediate management; the CSE
secretary is equated to a director of services (n.º 5). -/
def ineDegree : InePost → Nat
  | .departmentDirector | .deputyDirector => 1
  | .servicesDirector | .nucleusDirector | .cseSecretary => 2

/-- Source: DL 136/2012 [corpo] art. 13 n.os 3 e 5 (vigor 2026-12-01). Base pay as a share of the board member's
(milli-percent): 75 / 65 / 55 / 50 %; the CSE secretary as director of services. -/
def inePct : InePost → Rate
  | .departmentDirector => 75000
  | .deputyDirector => 65000
  | .servicesDirector => 55000
  | .nucleusDirector => 50000
  | .cseSecretary => 55000

/-- Source: DL 136/2012 [corpo] art. 13 n.os 3-4 (vigor 2026-12-01). Base pay and representation expenses use
the same percentage of the board member's corresponding amount (10⁻⁵ cent). -/
def inePay (p : InePost) (vogalAmount : Cents) : Int := scaled vogalAmount (inePct p)

/-- Source: DL 136/2012 [corpo] art. 13 n.º 5 (vigor 2026-12-01). The CSE secretary's commission lasts three
years, renewable. -/
def cseSecretaryTermEnd (appointment : Date) : Date := addYears appointment 3

def inePosts : List InePost :=
  [.departmentDirector, .deputyDirector, .servicesDirector, .nucleusDirector, .cseSecretary]

/-- Every 2nd-degree post is paid a lower share than every 1st-degree post. -/
theorem ine_degrees_ordered :
    inePosts.all (fun a => inePosts.all (fun b =>
      !(ineDegree a == 1 && ineDegree b == 2) || decide (inePct b < inePct a))) = true := by decide

/-! ## DL 2/2018 -/

/-- Source: DL 2/2018 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The decree produces effects on 2019-01-01. -/
def dl2_2018Effects : Date := ⟨2019, 1, 1⟩

/-- Source: DL 2/2018 [corpo] art. 7 (vigor 1900-01-01). The changes to the self-employed contribution regime
are evaluated within 12 months after the effects date of art. 8 n.º 1. -/
def evaluationDeadline : Date := addYears dl2_2018Effects 1

theorem evaluation_deadline_spent : evaluationDeadline = ⟨2020, 1, 1⟩ ∧ evaluationDeadline < snapshot := by
  decide

/-! ## DL 50/2019 — motores para máquinas móveis não rodoviárias -/

/-- Route for an RLL / RLR replacement engine. -/
inductive ReplacementRoute
  | technicalDifficulty   -- n.º 3 b)
  | sameLimits            -- n.º 3 c)
  deriving DecidableEq, Repr

/-- Source: DL 50/2019 [corpo] art. 3 n.º 3 b)-c) (vigor 1900-01-01). Engines replacing RLL / RLR engines placed
on the market up to 2011-12-31 go through the technical-difficulty assessment; later ones through the
same-limits authorisation. -/
def replacementRoute (originalPlaced : Date) : ReplacementRoute :=
  if originalPlaced ≤ ⟨2011, 12, 31⟩ then .technicalDifficulty else .sameLimits

/-- Source: DL 50/2019 [corpo] art. 3 n.º 3 b)-c) (vigor 1900-01-01). Authorisation of a replacement engine:
b) when significant technical difficulties are found (judgement), c) when it meets the limits the replaced
engine met when first placed on the market. -/
def replacementAuthorised (originalPlaced : Date) (significantDifficulties meetsOriginalLimits : Bool) : Bool :=
  match replacementRoute originalPlaced with
  | .technicalDifficulty => significantDifficulties
  | .sameLimits => meetsOriginalLimits

/-- Source: DL 50/2019 [corpo] art. 3 n.º 3 d) (vigor 1900-01-01). RLL / RLR engines meeting the latest DL
236/2005 limits, part of a project in an advanced stage on 2016-10-06, with disproportionate compliance cost. -/
def railEngineAuthorised (meetsLatestDl236Limits advancedProjectOn20161006 disproportionateCost : Bool) : Bool :=
  meetsLatestDl236Limits && advancedProjectOn20161006 && disproportionateCost

theorem replacement_cutoff :
    replacementRoute ⟨2011, 12, 31⟩ = .technicalDifficulty ∧ replacementRoute ⟨2012, 1, 1⟩ = .sameLimits := by
  decide

/-- Source: DL 50/2019 [corpo] art. 14 n.º 4 (vigor 1900-01-01). The Regulation does not apply to engines in cotton
harvesters until 2026-09-17 (inclusive). -/
def regulationApplies (cottonHarvester : Bool) (d : Date) : Bool :=
  !cottonHarvester || decide ((⟨2026, 9, 17⟩ : Date) < d)

/-- Source: DL 50/2019 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Cotton-harvester engines are exempt from the
legislation applicable before the Regulation. -/
def priorLegislationApplies (cottonHarvester : Bool) : Bool := !cottonHarvester

/-- Up to 2026-09-17 a cotton-harvester engine is under neither regime. -/
theorem cotton_harvester_gap (d : Date) (h : d ≤ ⟨2026, 9, 17⟩) :
    regulationApplies true d = false ∧ priorLegislationApplies true = false := by
  refine ⟨?_, rfl⟩
  simp only [regulationApplies, Bool.not_true, Bool.false_or, decide_eq_false_iff_not]
  intro hlt
  have h1 : d.key ≤ (⟨2026, 9, 17⟩ : Date).key := h
  have h2 : (⟨2026, 9, 17⟩ : Date).key < d.key := hlt
  omega

/-! ## DL 5/2019 — Acordos de Regularização de Dívida -/

/-- A debt of a user entity: due date and whether paid. -/
structure Debt where
  due : Date
  paid : Bool

/-- Source: DL 5/2019 [decreto] art. 3 n.º 1 (vigor 2020-04-01). An entity may settle its debts under an agreement
only if no debt falling due after 2018-12-31 is left unpaid. -/
def entityEligible (debts : List Debt) : Bool :=
  debts.all (fun x => !(decide ((⟨2018, 12, 31⟩ : Date) < x.due)) || x.paid)

/-- Source: DL 5/2019 [decreto] art. 3 n.º 3 (vigor 2020-04-01). Debts under a prior payment agreement may join
the regime if that agreement was concluded up to 2018-12-31 and a new agreement is concluded. -/
def priorAgreementEligible (concluded : Date) (newAgreement : Bool) : Bool :=
  decide (concluded ≤ ⟨2018, 12, 31⟩) && newAgreement

/-- Source: DL 5/2019 [decreto] art. 4 n.º 2 (vigor 2020-04-01). The agreement takes effect only with the
favourable deliberation of the municipal organs (b) and c) revoked). -/
def agreementEffective (favourableDeliberation : Bool) : Bool := favourableDeliberation

/-- Source: DL 5/2019 [decreto] art. 4 n.os 3 e 8 (vigor 2020-04-01). Maximum term in years: 25; reduced to five
when the managing entity does not assign the credit within 12 months and the agreed term was longer. -/
def maxTermYears (agreed : Nat) (assignedWithin12Months : Bool) : Nat :=
  let t := min agreed 25
  if !assignedWithin12Months && 5 < t then 5 else t

/-- Source: DL 5/2019 [decreto] art. 4 n.º 4 (vigor 2020-04-01). Interest rate: 2017 average daily yield of 10-year
Portuguese Treasury bonds (input) plus 1.5 % a year. -/
def ardRate (ot10Avg2017 : Rate) : Rate := ot10Avg2017 + 1500

/-- Basis of the debt in art. 3. -/
inductive DebtBasis | n1 | n3
  deriving DecidableEq, Repr

/-- Source: DL 5/2019 [decreto] art. 4 n.º 5 (vigor 2020-04-01). The 30 % reduction of interest due at 2018-12-31
covers debts "previstas nos n.os 2 e 3 do artigo anterior"; n.º 2 is revoked, so literally only n.º 3 debts. -/
def reductionApplies : DebtBasis → Bool
  | .n1 => false
  | .n3 => true

/-- Source: DL 5/2019 [decreto] art. 4 n.os 5-7 (vigor 2020-04-01). Reduction (10⁻⁵ cent): 30 % of the interest
due at 2018-12-31; it is lost retroactively on default and the amount is added back to the debt. -/
def interestReduction (basis : DebtBasis) (interestDue : Cents) (defaulted : Bool) : Int :=
  if reductionApplies basis && !defaulted then scaled interestDue 30000 else 0

/-- Source: DL 5/2019 [decreto] art. 4 n.º 9 (vigor 2020-04-01). After assignment, the revised rate may not exceed
the rate in force at the date the assignment takes effect. -/
def revisedRateAllowed (revised current : Rate) : Bool := decide (revised ≤ current)

theorem reduction_literal_only_n3 (i : Cents) (d : Bool) : interestReduction .n1 i d = 0 := by
  simp [interestReduction, reductionApplies]

theorem default_loses_reduction (b : DebtBasis) (i : Cents) : interestReduction b i true = 0 := by
  simp [interestReduction]

/-- Without timely assignment no agreement runs longer than five years. -/
theorem no_assignment_five_years (a : Nat) : maxTermYears a false ≤ 5 := by
  simp only [maxTermYears]; split <;> simp_all <;> omega

theorem term_le_25 (a : Nat) (b : Bool) : maxTermYears a b ≤ 25 := by
  simp only [maxTermYears]; split <;> omega

/-- Source: DL 5/2019 [decreto] art. 5 n.os 2-3 (vigor 1900-01-01). The assignment needs no consent of the user
entity, but has effect against it only from the date it is notified. -/
def assignmentEffectiveAgainstUser (notified : Option Date) (d : Date) (_userConsent : Bool) : Bool :=
  match notified with
  | none => false
  | some n => decide (n ≤ d)

/-- Source: DL 5/2019 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Further assignable credits: a) judgment debts
after an agreement is concluded; b) credits under a payment agreement concluded up to 2018-12-31 not yet assigned. -/
def extraCreditAssignable (judgmentDebt agreementConcluded : Bool) (priorAgreement : Option Date)
    (alreadyAssigned : Bool) : Bool :=
  (judgmentDebt && agreementConcluded) ||
  (match priorAgreement with
   | some c => decide (c ≤ ⟨2018, 12, 31⟩) && !alreadyAssigned
   | none => false)

/-- Source: DL 5/2019 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Minimum balance of the dedicated account: six
months of debt service (sum of the next six instalments). -/
def minBalance (nextInstalments : List Cents) : Cents := ((nextInstalments.take 6).foldl (· + ·) 0)

def balanceOk (balance : Cents) (nextInstalments : List Cents) : Bool :=
  decide (minBalance nextInstalments ≤ balance)

/-- Source: DL 5/2019 [decreto] art. 6 n.os 1 e 7 (vigor 1900-01-01). Transfer orders (of collected revenue, or of
retained dividends) are due by the end of the month following the month of computation. -/
def transferOrderDeadline (y m : Nat) : Date := endOfNextMonth y m

/-- Source: DL 5/2019 [decreto] art. 6 n.os 4-6 (vigor 1900-01-01). On default the managing entity may set off
the debt against dividends (or, after assignment, retain them) until the debt is fully paid. -/
def mayUseDividends (defaulted : Bool) (outstanding : Cents) : Bool := defaulted && decide (0 < outstanding)

theorem transfer_deadline_december : transferOrderDeadline 2026 12 = ⟨2027, 1, 31⟩ := by decide

theorem eligible_with_old_unpaid :
    entityEligible [⟨⟨2018, 12, 31⟩, false⟩] = true ∧ entityEligible [⟨⟨2019, 1, 1⟩, false⟩] = false := by
  decide

/-! ## DL 57-A/2024 — concurso externo extraordinário -/

/-- Source: DL 57-A/2024 [corpo] art. 1 n.º 2 (vigor 2025-09-20). The extraordinary travel support lasts until
2027-07-31. -/
def supportEndArt1 : Date := ⟨2027, 7, 31⟩

/-- Source: DL 57-A/2024 [corpo] art. 1 n.º 1 (vigor 2025-09-20). The extraordinary competition takes place in
school year 2024-2025 (start year). -/
def competitionSchoolYear : Nat × Nat := (2024, 2025)

/-- Source: DL 57-A/2024 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The chapter III support is in force until
2027-07-31. -/
def supportEndArt18 : Date := ⟨2027, 7, 31⟩

theorem object_matches_vigencia : supportEndArt1 = supportEndArt18 := rfl

/-- Source: DL 57-A/2024 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The application period runs at least five
business days after the notice is published. -/
def openingPeriodOk (holiday : Date → Bool) (published closes : Date) : Bool :=
  decide (addBusinessDays holiday published 5 ≤ closes)

/-- Mandatory elements a)–k) of the notice (n.º 4). -/
inductive NoticeElement
  | types | requirements | vacancies | applicationEntity | listsPlace | form | disabilityQuota
  | electronicForms | exclusionGrounds | lockedFields | calendar
  deriving DecidableEq, Repr

def allNoticeElements : List NoticeElement :=
  [.types, .requirements, .vacancies, .applicationEntity, .listsPlace, .form, .disabilityQuota,
   .electronicForms, .exclusionGrounds, .lockedFields, .calendar]

/-- Source: DL 57-A/2024 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The notice must contain every element a)–k). -/
def noticeComplete (has : NoticeElement → Bool) : Bool := allNoticeElements.all has

/-- Source: DL 57-A/2024 [corpo] art. 8 (vigor 1900-01-01). Internal mobility opens after publication of the
definitive placement list and stays open five business days. -/
def mobilityWindow (holiday : Date → Bool) (listPublished opens : Date) : Option (Date × Date) :=
  if listPublished < opens then some (opens, addBusinessDays holiday opens 5) else none

/-- Source: DL 57-A/2024 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Presentation within five business days counted
from the business day after publication of the definitive lists. -/
def presentationDeadline (holiday : Date → Bool) (listsPublished : Date) : Date :=
  addBusinessDays holiday listsPublished 5

/-- Source: DL 57-A/2024 [corpo] art. 12 n.os 2-3 (vigor 1900-01-01). The placement is annulled unless the
candidate presented on time, or, being impeded (holidays, parenthood, illness, force majeure, other justified
reason), reported it with proof within five business days. -/
def placementAnnulled (presentedOnTime impeded reportedWithProofOnTime : Bool) : Bool :=
  !(presentedOnTime || (impeded && reportedWithProofOnTime))

theorem impediment_without_report_annuls : placementAnnulled false true false = true := rfl

/-- Outcome of art. 13 for a placed teacher. -/
inductive CareerEntry
  | definitive (effects : Date)
  | provisional (consolidateBy : Date)
  | none
  deriving DecidableEq, Repr

/-- Source: DL 57-A/2024 [corpo] art. 13 n.os 1-2 (vigor 1900-01-01). Qualified teachers who accept and present
enter the career with effects from the publication of the definitive lists; unqualified teachers enter
provisionally and must consolidate within four years of the opening of the first matching courses. -/
def careerEntry (qualified acceptedAndPresented : Bool) (listsPublished firstCoursesOpen : Date) : CareerEntry :=
  if qualified then (if acceptedAndPresented then .definitive listsPublished else .none)
  else .provisional (addYears firstCoursesOpen 4)

/-- Source: DL 57-A/2024 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Failure to consolidate annuls the placement,
unless not attributable to the teacher, in which case the deadline may be extended by up to two years. -/
def consolidationDeadlineMax (firstCoursesOpen : Date) (notAttributable : Bool) : Date :=
  addYears firstCoursesOpen (if notAttributable then 6 else 4)

def provisionalAnnulled (firstCoursesOpen consolidated : Date) (notAttributable : Bool) (extension : Nat) : Bool :=
  let ext := if notAttributable then min extension 2 else 0
  decide (addYears firstCoursesOpen (4 + ext) < consolidated)

/-- Even with the extension, consolidation more than six years after the courses open always annuls. -/
theorem six_year_ceiling (c d : Date) (na : Bool) (e : Nat) (h : addYears c 6 < d) :
    provisionalAnnulled c d na e = true := by
  unfold provisionalAnnulled
  apply decide_eq_true
  have h' : (addYears c 6).key < d.key := h
  show (addYears c _).key < d.key
  simp only [addYears, Date.key] at h' ⊢
  cases na <;> simp <;> omega

example : presentationDeadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 18⟩ := by decide +kernel

end Law.Acts.Varios.P1920
