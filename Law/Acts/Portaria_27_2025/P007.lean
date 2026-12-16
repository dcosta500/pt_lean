import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 27/2025 — PEPAC support for advisory services and training of advisers (arts. 7–26, part)

All text from `data/dre.sqlite3`, Portaria 27/2025 [decreto].

## Articles formalized
* art. 7 (eligibility of advisory operations, section I): action plan of at most three years with
  four conditions (n.ºs 1 a), 2); operation starting after the notice date (n.º 1 c)), notice
  eligibility date not before 1 Jan 2025 (n.º 3); minimum thematic areas of the first agricultural
  (a, c, d, n of annex I) and forest (a, b, d, e of annex II) service (n.º 4); at most two services per
  final beneficiary within five years of the contract (n.º 5), a mixed agri+forest service counting as
  two (n.º 7); the second service covers the areas left out by the first (n.º 6).
* art. 9: non-refundable grant, unit costs, 100 % up to 25 000 € (agricultural) / 200 000 € (forest)
  per final beneficiary per three-year period.
* art. 12 (eligibility of adviser-training operations, section II): action plan ≤ 3 years with four
  conditions; temporal eligibility not before 1 Jan 2025.
* art. 14: unit cost per trained adviser, 100 %, cumulable with de minimis aid while the three-year
  total stays ≤ 300 000 € per beneficiary.
* art. 17: opinion within 45 working days and decision within 60 working days of the application
  deadline, notification within 5 working days of the decision (n.ºs 3, 6); missing requested
  documents are a ground for non-approval (n.º 2); hearing before decision (n.º 5).
* art. 18: acceptance term within 30 working days of notification, otherwise the approval lapses,
  unless a justified reason not imputable to the beneficiary is accepted (n.º 2).
* art. 19: document retention for the longer of three years and any national period (n.º 1 d));
  each advisory service concluded within six months of its contract (n.º 3); final report within 90
  consecutive days of the end of the plan (n.º 4), extendable (n.º 6), failure being a revocation
  ground (n.º 7); failure of art. 22 n.º 5 a revocation ground subject to art. 22 n.º 6 (n.º 8).
* art. 22: advance up to 50 % of the approved public expenditure against a 100 % guarantee (n.º 2),
  proportional regularisation (n.º 3); at most four requests a year, each ≥ 10 % (n.º 4); last request
  within 90 consecutive days of the end of the plan (n.º 5), extendable by IFAP (n.º 6), and in the
  PEPAC closing year at least six months before closure (n.º 7); validation of the last request
  conditional on the approval of the final report for section II (n.º 5).
* art. 23: opinion within 45 working days of submission (n.º 1); missing elements are a ground for
  non-approval (n.º 2).
* art. 26 n.ºs 3–4: difference > 10 % between declared and validated amounts: support reduced to the
  validated amount plus an additional reduction equal to the difference; total reductions capped at
  the full recovery of the support.

## Modelling choices
* Dates are `Date.toDays` day numbers. *Dias úteis* use the CPA regime `Law.Prazos.cpaEnd` (DL 4/2015
  art. 87) for any holiday calendar `C`; "dias seguidos" are plain day counts (no end transfer is
  modelled); months use `Law.Prazos.addMonths`.
* Amounts in cents. The support level is 100 % (arts. 9 n.º 3, 14 n.º 3), so support = eligible cost.
* Judgment inputs ("coerência técnica e financeira", "motivo justificado", "casos excecionais e
  devidamente justificados") are `Bool`s.
* art. 7 n.º 1 c) "após" is read strictly. art. 7 n.º 6 is read as "every area of the annex not covered
  by the first service is covered by the second" (`secondServiceOk`); the annex list is a parameter
  (annexes I–II are not reproduced in the batch).
* art. 26 n.º 3 does not say of what amount the "10 %" is taken: `exceedsV` (of the validated amount)
  and `exceedsD` (of the declared amount); `art26_readings_differ` gives a case where they disagree.

## Theorems
* `mixed_service_exhausts`: after a mixed agricultural/forest service no further service can be
  supported; `services_le_two`.
* `art9_support_le_cap`, `art9_forest_eight_times`.
* `opinion_before_decision`, `art17_notice_bound`: for every calendar the 45-day opinion deadline is
  not after the 60-day decision deadline; the notification is due no later than 5 working days after
  the decision deadline.
* `art26_payable_nonneg`, `art26_antitone` (more over-declaration never pays more), `art26_cliff`
  (at exactly 10 % no extra reduction, one cent above it the beneficiary loses the whole difference
  again), `art26_full_recovery` (declaring ≥ twice the validated amount loses everything),
  `art26_readings_differ`.
* `advance_regularisation_le`: the proportional regularisation of an advance ≤ 50 % never exceeds
  half of the request.

## Notes (not findings)
* art. 22 n.º 4 requires every payment request to be ≥ 10 % of the approved expenditure, with no
  exception for the last one (`small_residual_unclaimable`); a beneficiary can always plan its requests
  to avoid a residual below 10 %, so this is a drafting point, not a finding.
* art. 7 n.º 5 counts services over five years, art. 9 n.º 3 caps the amount over three years; they
  are different limits and do not conflict.
* art. 19 n.º 8 sends to art. 22 n.ºs 5–6 (deadline for the last request and its extension); consistent.
* art. 22 n.º 7 (closing year) is modelled as an extra bound applied together with n.ºs 5–6.

## Left out
art. 7 n.º 4 opening words (art. 14 of Portaria 151/2016, not read); art. 7 n.º 8 and art. 19 n.º 2 a)
(checked at each payment request: a procedural moment, recorded in docstrings); art. 9 n.º 2 and
art. 14 n.º 2 unit costs (published in each notice: parameters); art. 17 n.ºs 1, 4; art. 19 n.º 1 a)–c),
e)–j), n.ºs 2 b), 5 (conduct obligations, recorded as a checklist); art. 22 n.º 1; art. 23 n.ºs 3–5;
art. 26 n.ºs 1–2 (annex IV and EU / national rules: the annex reduction is an input).
-/

namespace Law.Acts.Portaria_27_2025.P007

open Law Law.Prazos

/-! ## Shared -/

/-- Source: Portaria 27/2025 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The temporal eligibility date set
by the notice may not be before 1 January 2025. Same rule: art. 12 n.º 2. -/
def earliestEligibility : Date := ⟨2025, 1, 1⟩

/-- Source: Portaria 27/2025 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Validity of the temporal
eligibility date fixed by a notice for a section II action plan (not before 1 January 2025). -/
def noticeDateValid (d : Date) : Bool := decide (earliestEligibility ≤ d)

/-! ## Art. 7 — eligibility of advisory operations (section I) -/

/-- Action plan of art. 7 n.º 2. -/
structure AdvisoryPlan where
  durationMonths : Nat
  calendarised : Bool
  /-- a) coerência técnica e financeira -/
  coherent : Bool
  /-- b) fontes de financiamento asseguradas -/
  fundingSecured : Bool
  /-- c) número de serviços por tipo, fundamentado nas necessidades -/
  servicesJustified : Bool
  /-- d) população-alvo e área geográfica -/
  targetIdentified : Bool

/-- Source: Portaria 27/2025 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Plan of up to three years,
calendarised, meeting conditions a)–d). -/
def advisoryPlanOk (p : AdvisoryPlan) : Bool :=
  decide (p.durationMonths ≤ 36) && p.calendarised && p.coherent && p.fundingSecured &&
    p.servicesJustified && p.targetIdentified

/-- Kind of advisory service. -/
inductive ServiceKind | agricultural | forest | mixed
  deriving DecidableEq, Repr

/-- Source: Portaria 27/2025 [decreto] art. 7 n.º 7 (vigor 1900-01-01). For the limit of n.º 5 a service
covering both agricultural and forest areas counts as two distinct services. -/
def serviceWeight : ServiceKind → Nat
  | .agricultural => 1 | .forest => 1 | .mixed => 2

/-- Source: Portaria 27/2025 [decreto] art. 7 n.º 4 a) (vigor 1900-01-01). The first agricultural
service covers at least areas a), c), d) and n) of annex I. -/
def firstAgriMinimum : List Char := ['a', 'c', 'd', 'n']

/-- Source: Portaria 27/2025 [decreto] art. 7 n.º 4 b) (vigor 1900-01-01). The first forest service
covers at least areas a), b), d) and e) of annex II. -/
def firstForestMinimum : List Char := ['a', 'b', 'd', 'e']

/-- Source: Portaria 27/2025 [decreto] art. 7 n.º 4 a)–b) (vigor 1900-01-01). The first service covers
the minimum areas (`agri` = areas of annex I covered, `forest` = areas of annex II covered); a mixed
service must meet both minima. -/
def firstServiceOk (k : ServiceKind) (agri forest : List Char) : Bool :=
  match k with
  | .agricultural => firstAgriMinimum.all agri.contains
  | .forest => firstForestMinimum.all forest.contains
  | .mixed => firstAgriMinimum.all agri.contains && firstForestMinimum.all forest.contains

/-- Source: Portaria 27/2025 [decreto] art. 7 n.º 6 (vigor 1900-01-01). A second service to the same final
beneficiary includes the areas of the annex (`annex`) not covered by the first. -/
def secondServiceOk (annex first second : List Char) : Bool :=
  annex.all (fun a => first.contains a || second.contains a)

/-- A supported service: contract day (`Date.toDays`) and kind. -/
structure Service where
  contract : Date
  kind : ServiceKind

/-- Source: Portaria 27/2025 [decreto] art. 7 n.ºs 5, 7 (vigor 1900-01-01). At most two services per final
beneficiary (a mixed one weighing two), within five years of the (first) advisory contract.
Verified at each payment request (n.º 8). -/
def servicesWithinLimit (first : Date) (svcs : List Service) : Bool :=
  decide ((svcs.map (fun s => serviceWeight s.kind)).sum ≤ 2) &&
    svcs.all (fun s => decide (s.contract.toDays ≤ (addMonths first 60).toDays))

/-- Source: Portaria 27/2025 [decreto] art. 7 n.ºs 1–3 (vigor 1900-01-01). Eligibility of an operation:
action plan per n.º 2, advisory services meeting n.º 4 (input), start strictly after the notice date,
which itself may not precede 1 Jan 2025. -/
def advisoryOperationEligible (p : AdvisoryPlan) (servicesMeetN4 : Bool)
    (noticeDate start : Date) : Bool :=
  advisoryPlanOk p && servicesMeetN4 && noticeDateValid noticeDate && decide (noticeDate < start)

theorem services_le_two (first : Date) (svcs : List Service)
    (h : servicesWithinLimit first svcs = true) : svcs.length ≤ 2 := by
  simp only [servicesWithinLimit, Bool.and_eq_true, decide_eq_true_eq] at h
  have key : ∀ l : List Service, l.length ≤ (l.map (fun s => serviceWeight s.kind)).sum := by
    intro l
    induction l with
    | nil => simp
    | cons x t ih =>
      simp only [List.length_cons, List.map_cons, List.sum_cons]
      have : 1 ≤ serviceWeight x.kind := by cases x.kind <;> decide
      omega
  exact Nat.le_trans (key svcs) h.1

/-- A mixed service uses up the whole allowance: nothing else can be supported alongside it. -/
theorem mixed_service_exhausts (first : Date) (s : Service) (rest : List Service)
    (hk : s.kind = .mixed) (h : servicesWithinLimit first (s :: rest) = true) : rest = [] := by
  simp only [servicesWithinLimit, Bool.and_eq_true, decide_eq_true_eq, List.map_cons,
    List.sum_cons, hk] at h
  have h2 : serviceWeight ServiceKind.mixed = 2 := rfl
  cases rest with
  | nil => rfl
  | cons y t =>
    simp only [List.map_cons, List.sum_cons] at h
    have : 1 ≤ serviceWeight y.kind := by cases y.kind <;> decide
    omega

/-! ## Art. 9 — form, level and cap of the advisory support -/

/-- Source: Portaria 27/2025 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Cap per final beneficiary per
three-year period: 25 000 € (agricultural advice), 200 000 € (forest advice). -/
def art9Cap : ServiceKind → Cents
  | .agricultural => 2_500_000
  | .forest => 20_000_000
  | .mixed => 2_500_000 + 20_000_000

/-- Source: Portaria 27/2025 [decreto] art. 9 n.ºs 1–3 (vigor 1900-01-01). Non-refundable grant at 100 % of
the unit-cost amount (`unitCostAmount`, from annex III / the notice), up to what remains of the
three-year cap after `priorInPeriod` already granted. (A mixed service is two services, n.º 7 of art. 7:
the caps add.) -/
def art9Support (k : ServiceKind) (unitCostAmount priorInPeriod : Cents) : Cents :=
  max 0 (min unitCostAmount (art9Cap k - priorInPeriod))

theorem art9_support_le_cap (k : ServiceKind) (u p : Cents) (hp : 0 ≤ p) :
    p + art9Support k u p ≤ max p (art9Cap k) := by
  unfold art9Support
  unfold Cents at *
  cases k <;> simp only [art9Cap] <;> omega

theorem art9_forest_eight_times : art9Cap .forest = 8 * art9Cap .agricultural := rfl

/-! ## Art. 12 — eligibility of adviser-training operations (section II) -/

/-- Action plan of art. 12 n.º 1. -/
structure TrainingPlan where
  durationMonths : Nat
  calendarised : Bool
  coherent : Bool
  fundingSecured : Bool
  /-- c) síntese das necessidades de formação dos conselheiros -/
  needsSummary : Bool
  /-- d) ações de formação e número de conselheiros abrangidos -/
  actionsIdentified : Bool

/-- Source: Portaria 27/2025 [decreto] art. 12 n.ºs 1–2 (vigor 1900-01-01). Plan up to three years,
calendarised, with conditions a)–d), and a notice eligibility date not before 1 Jan 2025. -/
def trainingOperationEligible (p : TrainingPlan) (noticeDate : Date) : Bool :=
  decide (p.durationMonths ≤ 36) && p.calendarised && p.coherent && p.fundingSecured &&
    p.needsSummary && p.actionsIdentified && noticeDateValid noticeDate

/-! ## Art. 14 — training support -/

/-- Source: Portaria 27/2025 [decreto] art. 14 n.º 3 (vigor 1900-01-01). De minimis three-year ceiling per
beneficiary for the cumulation: 300 000 €. -/
def deMinimisCeiling : Cents := 30_000_000

/-- Source: Portaria 27/2025 [decreto] art. 14 n.ºs 1–3 (vigor 1900-01-01). Grant at 100 % of the unit cost
per trained adviser (notice parameter); cumulation with other de minimis aid allowed only while the
three-year total (`otherDeMinimis` + this support) does not exceed 300 000 €. -/
def art14Support (advisersTrained : Nat) (unitCost : Cents) : Cents := advisersTrained * unitCost

/-- Source: Portaria 27/2025 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Cumulation test. -/
def art14CumulationOk (support otherDeMinimis : Cents) : Bool :=
  decide (support + otherDeMinimis ≤ deMinimisCeiling)

/-! ## Art. 17 — analysis and decision of applications (days = `Date.toDays`) -/

/-- Source: Portaria 27/2025 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Opinion within 45 working days of
the application deadline `s`. -/
def opinionDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 45

/-- Source: Portaria 27/2025 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Decision within 60 working days of
the application deadline, after hearing the management committee. -/
def decisionDeadline (C : Cal) (s : Nat) : Nat := cpaEnd C false s 60

/-- Source: Portaria 27/2025 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Decision notified within five
working days of the decision day `d`. -/
def notificationDeadline (C : Cal) (d : Nat) : Nat := cpaEnd C false d 5

/-- Source: Portaria 27/2025 [decreto] art. 17 n.ºs 2, 5 (vigor 1900-01-01). Grounds for refusal: failure to
deliver requested documents or to answer is a ground for non-approval; the hearing under the CPA must
precede the decision (a decision without it is procedurally irregular). -/
def art17MayRefuseForMissingDocs (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: Portaria 27/2025 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Final decision may be adopted only
after the hearing of the applicant. -/
def art17DecisionAllowed (heard : Bool) : Bool := heard

theorem opinion_before_decision (C : Cal) (s : Nat) : opinionDeadline C s ≤ decisionDeadline C s := by
  unfold opinionDeadline decisionDeadline cpaEnd
  simp only [Bool.false_eq_true, if_false]
  exact roll_mono C.opn (addC_mono_k C.biz s (by omega))

theorem art17_notice_bound (C : Cal) (s d : Nat) (h : d ≤ decisionDeadline C s) :
    notificationDeadline C d ≤ notificationDeadline C (decisionDeadline C s) := by
  unfold notificationDeadline cpaEnd
  simp only [Bool.false_eq_true, if_false]
  exact roll_mono C.opn (addC_mono_s C.biz h 5)

/-! ## Art. 18 — acceptance term -/

/-- Source: Portaria 27/2025 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Last day to submit the acceptance
term: 30 working days from the notification of its availability. -/
def acceptanceDeadline (C : Cal) (notif : Nat) : Nat := cpaEnd C false notif 30

/-- Source: Portaria 27/2025 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The approval lapses (caducidade)
if the term is not submitted by the deadline, unless a justified reason not imputable to the
beneficiary is accepted by the managing authority. `submitted = none`: never submitted. -/
def approvalLapses (C : Cal) (notif : Nat) (submitted : Option Nat)
    (justifiedNotImputable acceptedByAG : Bool) : Bool :=
  let late := match submitted with
    | none => true
    | some d => decide (acceptanceDeadline C notif < d)
  late && !(justifiedNotImputable && acceptedByAG)

/-! ## Art. 19 — obligations -/

/-- Source: Portaria 27/2025 [decreto] art. 19 n.º 1 d) (vigor 2026-09-09). Document retention period in
years: three years from closure, or the national / State-aid period if longer. -/
def retentionYears (otherPeriodYears : Nat) : Nat := max 3 otherPeriodYears

/-- Source: Portaria 27/2025 [decreto] art. 19 n.º 3 (vigor 2026-09-09). Section I: each advisory service
concluded within six months of its contract. -/
def serviceConcludedInTime (contract conclusion : Date) : Bool :=
  decide (conclusion.toDays ≤ (addMonths contract 6).toDays)

/-- Source: Portaria 27/2025 [decreto] art. 19 n.ºs 4, 6 (vigor 2026-09-09). Section II: final report due 90
consecutive days after the end of the plan (day number), plus any extension authorised by the
president of the managing authority in exceptional justified cases. -/
def finalReportDeadline (planEnd : Nat) (extensionDays : Nat) : Nat := planEnd + 90 + extensionDays

/-- Source: Portaria 27/2025 [decreto] art. 19 n.ºs 4, 7, 8 (vigor 2026-09-09). Grounds liable to determine
revocation of the approval: late (or no) final report (n.º 7), or breach of art. 22 n.º 5 (last request
late, given any art. 22 n.º 6 extension) (n.º 8). The revocation itself is discretionary. -/
def revocationGround (reportDay : Option Nat) (reportDeadline : Nat) (lastRequestLate : Bool) : Bool :=
  (match reportDay with
    | none => true
    | some d => decide (reportDeadline < d)) || lastRequestLate

/-! ## Art. 22 — payment requests -/

/-- Source: Portaria 27/2025 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Advance of at most 50 % of the
approved public expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (approved advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (2 * advance ≤ approved) && decide (advance ≤ guarantee)

/-- Source: Portaria 27/2025 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Proportional regularisation of the
advance in a request of amount `req` (floor division). -/
def advanceDeduction (approved advance req : Cents) : Cents :=
  if approved ≤ 0 then 0 else advance * req / approved

/-- Source: Portaria 27/2025 [decreto] art. 22 n.º 4 (vigor 1900-01-01). At most four requests per year
(advance excluded), each at least 10 % of the approved public expenditure. -/
def yearRequestsOk (approved : Cents) (reqs : List Cents) : Bool :=
  decide (reqs.length ≤ 4) && reqs.all (fun r => decide (10 * approved ≤ 100 * r))

/-- Source: Portaria 27/2025 [decreto] art. 22 n.ºs 5–7 (vigor 1900-01-01). Deadline (day number) for the
last request: 90 consecutive days after the end of the plan plus any IFAP extension (n.ºs 5–6); in the
PEPAC closing year also six months before the closing date (n.º 7). -/
def lastRequestDeadline (planEnd extensionDays : Nat) (closing : Option Date) : Nat :=
  let base := planEnd + 90 + extensionDays
  match closing with
  | none => base
  | some c =>
    let six := if c.m > 6 then (⟨c.y, c.m - 6, c.d⟩ : Date) else ⟨c.y - 1, c.m + 6, c.d⟩
    min base (⟨six.y, six.m, min six.d (Date.daysInMonth six.y six.m)⟩ : Date).toDays

/-- Source: Portaria 27/2025 [decreto] art. 22 n.º 5 (vigor 1900-01-01). For adviser-training support
(section II) the last request is validated only once the final report (art. 19 n.º 4) is approved. -/
def lastRequestValidatable (sectionII reportApproved : Bool) : Bool := !sectionII || reportApproved

theorem advance_regularisation_le (approved advance req : Cents) (hA : 0 < approved)
    (hadv : 0 ≤ advance) (h2 : 2 * advance ≤ approved) (hr : 0 ≤ req) :
    2 * advanceDeduction approved advance req ≤ req := by
  unfold advanceDeduction
  unfold Cents at *
  rw [if_neg (by omega)]
  have h1 : advance * req / approved * approved ≤ advance * req := Int.ediv_mul_le _ (by omega)
  have h3 : 2 * (advance * req) ≤ approved * req := by
    have := Int.mul_le_mul_of_nonneg_right h2 hr
    simpa [Int.mul_assoc] using this
  have h4 : 0 ≤ advance * req / approved := Int.ediv_nonneg (Int.mul_nonneg hadv hr) (by omega)
  have h5 : 2 * (advance * req / approved) * approved ≤ req * approved := by
    rw [Int.mul_assoc, Int.mul_comm req approved]
    have := Int.mul_le_mul_of_nonneg_left h1 (by decide : (0:Int) ≤ 2)
    exact Int.le_trans (by simpa [Int.mul_assoc] using this) h3
  exact Int.le_of_mul_le_mul_right h5 hA

/-- Note (not a finding): no exception for the last request, so a residual below 10 % cannot be
claimed in a request of its own. -/
theorem small_residual_unclaimable (approved r : Cents) (h : 100 * r < 10 * approved) :
    yearRequestsOk approved [r] = false := by
  unfold Cents at *
  simp [yearRequestsOk]; omega

/-! ## Art. 23 — analysis of payment requests -/

/-- Source: Portaria 27/2025 [decreto] art. 23 n.ºs 1–2 (vigor 1900-01-01). Opinion within 45 working days
of submission; failure to deliver requested elements is a ground for non-approval. -/
def paymentOpinionDeadline (C : Cal) (submission : Nat) : Nat := cpaEnd C false submission 45

/-- Source: Portaria 27/2025 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Ground for non-approval. -/
def art23MayRefuse (requested delivered : Bool) : Bool := requested && !delivered

/-! ## Art. 26 — reductions -/

/-- Source: Portaria 27/2025 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Reading V: the difference exceeds
10 % of the validated amount. -/
def exceedsV (declared validated : Cents) : Bool := decide (10 * validated < 100 * (declared - validated))

/-- Source: Portaria 27/2025 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Reading D: the difference exceeds
10 % of the declared amount. -/
def exceedsD (declared validated : Cents) : Bool := decide (10 * declared < 100 * (declared - validated))

/-- Source: Portaria 27/2025 [decreto] art. 26 n.ºs 3–4 (vigor 1900-01-01). Support payable (level 100 %):
the validated amount, minus the difference again if it exceeds 10 % (reading V), minus the annex IV
reduction (`annexRed`, n.º 2), the sum of reductions capped at the full support (n.º 4: never
negative). -/
def art26Payable (declared validated annexRed : Cents) : Cents :=
  let extra := if exceedsV declared validated then declared - validated else 0
  max 0 (validated - extra - annexRed)

theorem art26_payable_nonneg (d v a : Cents) : 0 ≤ art26Payable d v a := by
  exact Int.le_max_left _ _

/-- Declaring more never yields more. -/
theorem art26_antitone (d d' v a : Cents) (hv : 0 ≤ v) (h : d ≤ d') :
    art26Payable d' v a ≤ art26Payable d v a := by
  unfold art26Payable exceedsV
  unfold Cents at *
  by_cases h1 : 10 * v < 100 * (d - v) <;> by_cases h2 : 10 * v < 100 * (d' - v) <;>
    simp [h1, h2] <;> omega

/-- Cliff at 10 %: 1 100,00 € declared for 1 000,00 € validated pays 1 000,00 €; one cent more pays
898,99 €. -/
theorem art26_cliff : art26Payable 110_000 100_000 0 = 100_000 ∧
    art26Payable 110_001 100_000 0 = 89_999 := by decide

/-- Declaring at least twice the validated amount loses the whole support. -/
theorem art26_full_recovery (d v a : Cents) (hv : 0 < v) (h : 2 * v ≤ d) (ha : 0 ≤ a) :
    art26Payable d v a = 0 := by
  unfold art26Payable exceedsV
  unfold Cents at *
  have : 10 * v < 100 * (d - v) := by omega
  simp [this]; omega

/-- The two readings of the 10 % base differ: 1 105 € declared for 1 000 € validated. -/
theorem art26_readings_differ : exceedsV 110_500 100_000 = true ∧ exceedsD 110_500 100_000 = false := by
  decide

end Law.Acts.Portaria_27_2025.P007
