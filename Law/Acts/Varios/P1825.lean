import Law.Common

/-!
# Miscellaneous acts, batch Varios_1825

Articles from seven acts: DL 127/2010 (specialised staff of the external diplomatic services), DL 8/2012
(public managers, amendments to DL 71/2007), DL 124/2019 (REN delimitation), DL 33/2022 (Iberian electricity
market adjustment mechanism), DL 110-A/1981 (1981 public-sector pay and pensions), DL 41/2001 (craft
recognition) and DL 152/2005 (technicians handling ozone-depleting substances).

## Articles formalized
* DL 127/2010 [decreto] art. 9 (term ≤ 3 years, one renewal ≤ 3 years, translator / ecclesiastical exception),
  art. 11 (cessation grounds, 90-day notice, six-month cap on staying on), art. 14-B (housing allowance
  exclusions, installation allowance = 3 × representation, −25 %, one per couple, period of entitlement).
* DL 8/2012 [decreto] art. 3 (60-day deadline to end incompatibilities), art. 7 (deferred effect of the excepted
  provisions; no pay increase for sitting managers until the end of their mandate).
* DL 124/2019 [decreto] art. 4 (exception to conformity with the strategic guidelines: first meeting by
  2024-12-31, final favourable meeting by 2025-12-31), art. 5 (reuse of favourable proposals; 90-day deadline).
* DL 33/2022 [decreto] art. 7 (exempt consumptions, fixed-price contracts and hedges, loss of exemption on
  renewal or repricing, reporting deadlines in working days), art. 15 (in force 2022-05-15 to 2023-12-31).
* DL 110-A/1981 [corpo] art. 6 (update of gratuities: one-year gap, cap by average pay rise), art. 7 (+15 %
  pensions, cap by the pay tables), art. 7-A (76,5 % base, survivors ≥ 60 %, no reduction), art. 22
  (accumulation of public posts, 54-hour cap), art. 30 (regularisation by 1981-07-31, freeze on new
  authorisations).
* DL 41/2001 [corpo] art. 15-B (use of craft marks until 2004-12-31 with a disclaimer), art. 20-A (30-day
  duty to report changes), art. 20-C (suspension: grounds, ≤ 45 days, ≥ 15 days hearing), art. 20-D
  (revocation grounds incl. failure to remedy within the suspension period), art. 22 (entry into force).
* DL 152/2005 [decreto] art. 5 (qualification groups A–E and F-A/F-B/F-C, transitional exam route for three
  years), art. 7 (three-year validity, renewal request three months before expiry, F-group cap), art. 7-A
  (fees 100 / 50 / 80 €, CPI update, revenue split), art. 11 (classification grave / leve, attempt and
  negligence punishable, publicity when the coima exceeds half the maximum).

## Modelling choices and readings
* Money in cents, rates in milli-percent; percentages kept exact with `Law.scaled` (units of 10⁻⁵ cent).
* "Anos" / "meses" counted on the calendar (`addYears`, `addMonths`, `subMonths`, no normalisation of day 31
  or 29 February).
* Working days (DL 33/2022 art. 7) = Monday–Friday minus a holiday predicate given as input. The
  minimum notice of n.º 13 is counted back: at least five from the day of the report, which counts,
  to the eve of the delivery.
* DL 127/2010 art. 11 n.º 3: a stay justified by the school year has no stated cap; only "outras razões" are
  capped at six months from the end of the commission. Encoded as such (`stay_school_reason_uncapped`).
* DL 127/2010 art. 14-B n.º 2: allowances are due from the effective start of functions and "cessam na data
  em que terminam as funções" — read as not due on that end day.
* DL 8/2012 art. 3: the entry-into-force date of the decree is a parameter (not read here); both ways out
  (ending the situation or ending the mandate) must happen within the 60 days.
* DL 8/2012 art. 7 n.º 2: the cap applies to the remuneration resulting from the new regime as a whole.
* DL 110-A/1981 art. 6 n.º 3: "não poderá exceder a média ponderada do aumento anual de vencimentos" read as a
  cap on the percentage increase; the average is an input.
* DL 41/2001 art. 20-D n.º 1 b): "no prazo previsto no artigo anterior" read as the suspension period actually
  applied (at most 45 days).
* DL 152/2005 art. 7 n.º 2 "três meses antes da data do termo" read as "at least three months before".
  Art. 7-A n.º 2 "arredondando-se o resultado para a casa decimal superior" read as rounding up to the next
  0,10 €; the CPI rate is an input.
* DL 152/2005 art. 11: the coima amounts come from Lei 50/2006 (not read here); the maximum is a parameter.

## Notes (not findings)
* DL 110-A/1981 art. 7-A n.º 1 lists a), b), e) — the third item is lettered "e)" (drafting or DB slip).
* DL 152/2005 art. 7-A n.º 3: a) gives 100 % to APA for renewals "do n.º 2 do artigo 7.º" (the request
  provision, which governs every renewal), while b) gives 55/45 for renewals of exam-route certificates
  "nos termos do n.º 3 do artigo 7.º" (appraisal by CRAC/CEI, also every renewal). Read literally both alíneas
  catch a renewal of an exam-route certificate; the natural reading allocates by the certificate's origin
  (`renewal_readings_differ` shows the gap). Left as a note: the "respectivamente" pairing settles it.
* DL 33/2022 art. 7 n.º 2: a) covers fixed-price contracts made strictly before 2022-04-26 and b) hedges made
  strictly after; a hedge made on 2022-04-26 itself, or before, is not covered by b) (`hedge_on_cutoff_not_exempt`).
  They are different instruments, so this is not a gap between two rules for the same thing.
* DL 33/2022 art. 7 n.º 2 b) covers May–December 2023, exactly up to the end of the decree's validity
  (art. 15) (`hedge_months_within_vigencia`).
* DL 124/2019 art. 4 n.º 5 sets a deadline (2024-12-31) that had passed when this wording took effect
  (2025-01-01); it still sorts the procedures that met it.

## Findings
None.

## Triaged
DL 110-A/1981 art. 31 (budget execution "no corrente ano", 1981 only).

## Left out
The amounts of the allowances (fixed by despacho), the Portarias referred to, DL 71/2007 articles themselves,
the coima amounts of Lei 50/2006, the sanctions "nos termos da lei geral" (DL 41/2001 art. 15-B n.º 1).
-/

namespace Law.Acts.Varios.P1825

open Law

/-! ### Shared helpers -/

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day, `k` months later (day not normalised). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) + k
  ⟨i / 12, i % 12 + 1, t.d⟩

/-- Same day, `k` months earlier (day not normalised). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let i := t.y * 12 + (t.m - 1) - k
  ⟨i / 12, i % 12 + 1, t.d⟩

/-- Monday–Friday and not a holiday (`weekday` 0 = Monday). -/
def isBusinessDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- The `n`-th working day after `t` (searching at most `fuel` calendar days). -/
def addBusinessDays (hol : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | fuel + 1, t, n =>
    if n = 0 then t else
    let u := t.addDays 1
    if isBusinessDay hol u then addBusinessDays hol fuel u (n - 1) else addBusinessDays hol fuel u n

/-- Working-day deadline with a generous search bound. -/
def wd (hol : Date → Bool) (t : Date) (n : Nat) : Date := addBusinessDays hol (7 * n + 60) t n

/-! ## DL 127/2010 — specialised staff in the external services -/

inductive Post | ordinary | translator | ecclesiastical
  deriving DecidableEq, Repr

/-- Translator/interpreter and ecclesiastical posts are the excepted commissions. -/
def Post.excepted : Post → Bool
  | .ordinary => false
  | _ => true

/-- A commission as designed in the designation order: initial term and renewals, in months. -/
structure Commission where
  post : Post
  initialMonths : Nat
  renewals : List Nat
  deriving Repr

/-- Source: DL 127/2010 [decreto] art. 9 n.º 1 e n.º 2 (vigor 2015-06-24). Term up to three years, renewable once
for at most three years; the excepted posts are not bound by n.º 1. -/
def art9Lawful (c : Commission) : Bool :=
  c.post.excepted ||
  (c.initialMonths ≤ 36 && c.renewals.length ≤ 1 && c.renewals.all (· ≤ 36))

def Commission.totalMonths (c : Commission) : Nat := c.initialMonths + c.renewals.sum

/-- An ordinary commission lasts at most six years. -/
theorem art9_max_six_years (c : Commission) (h : art9Lawful c = true) (ho : c.post = .ordinary) :
    c.totalMonths ≤ 72 := by
  obtain ⟨p, i, rs⟩ := c
  subst ho
  simp only [art9Lawful, Post.excepted, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq,
    List.all_eq_true] at h
  obtain ⟨⟨hi, hl⟩, ha⟩ := h
  match rs, hl, ha with
  | [], _, _ => simp [Commission.totalMonths]; omega
  | [a], _, ha => simp at ha; simp [Commission.totalMonths]; omega
  | _ :: _ :: _, hl, _ => simp at hl

/-- An excepted post may be designed with any term (the cap of n.º 1 does not reach it). -/
theorem art9_excepted_unbounded (n : Nat) :
    art9Lawful ⟨.translator, n, [n, n]⟩ = true := by simp [art9Lawful, Post.excepted]

inductive Ground | nonRenewal | maxDuration | serviceConvenience | ownRequest
  deriving DecidableEq, Repr

structure CessationFacts where
  ground : Ground
  /-- days between the notification / request and the effective cessation -/
  noticeDays : Nat
  /-- c): reasoned order of the Minister of Foreign Affairs -/
  ministerOrder : Bool
  /-- d): information that there is no inconvenience or harm to the post -/
  noInconvenienceInfo : Bool

/-- Source: DL 127/2010 [decreto] art. 11 n.º 1 e n.º 2 (vigor 2015-06-24). Whether the commission ceases on the
given ground; excepted posts cease only under c) and d). -/
def art11Ceases (p : Post) (f : CessationFacts) : Bool :=
  match f.ground with
  | .nonRenewal | .maxDuration => !p.excepted
  | .serviceConvenience => f.ministerOrder && 90 ≤ f.noticeDays
  | .ownRequest => f.noInconvenienceInfo && 90 ≤ f.noticeDays

/-- Source: DL 127/2010 [decreto] art. 11 n.º 3 (vigor 2015-06-24). Agreed exit date: a stay founded on reasons
other than the school year of dependants may not exceed six months after the end of the commission. -/
def art11StayAllowed (commissionEnd exitDate : Date) (schoolYearReason : Bool) : Bool :=
  schoolYearReason || exitDate ≤ addMonths commissionEnd 6

theorem excepted_never_cease_by_term (p : Post) (hp : p.excepted = true) (f : CessationFacts)
    (hg : f.ground = .nonRenewal ∨ f.ground = .maxDuration) : art11Ceases p f = false := by
  rcases hg with h | h <;> simp [art11Ceases, h, hp]

/-- With a school-year reason the stay has no stated upper bound. -/
theorem stay_school_reason_uncapped (e x : Date) : art11StayAllowed e x true = true := by
  simp [art11StayAllowed]

/-- Facts relevant to the allowances of a specialised staff member. -/
structure Placement where
  representation : Cents
  housing : Cents
  stateResidenceFree : Bool
  domiciledInCountry : Bool
  partnerReceivesHousing : Bool
  orderExcludesHousing : Bool

/-- Source: DL 127/2010 [decreto] art. 14-B n.º 1 e n.º 4 (vigor 2012-07-01). Monthly housing allowance, nil in
the four excluded cases. -/
def housingAllowance (p : Placement) : Cents :=
  if p.stateResidenceFree || p.domiciledInCountry || p.partnerReceivesHousing || p.orderExcludesHousing
  then 0 else p.housing

/-- Source: DL 127/2010 [decreto] art. 14-B n.º 2 (vigor 2012-07-01). The allowances are due from the effective
start of functions abroad until (not including) the day functions end. -/
def allowanceDueOn (start finish d : Date) : Bool := start ≤ d && d < finish

/-- Source: DL 127/2010 [decreto] art. 14-B n.º 5, n.º 6 e n.º 7 (vigor 2012-07-01). Installation allowance in
units of 10⁻⁵ cent: 3 × monthly representation, −25 % if moving into equipped State housing; only one spouse
posted to the same post or locality receives it. -/
def installationAllowance (representation : Cents) (equippedStateHousing spouseAlreadyPaid : Bool) : Int :=
  if spouseAlreadyPaid then 0
  else scaled (3 * representation) (if equippedStateHousing then 75000 else 100000)

theorem installation_le_three_months (r : Cents) (hr : 0 ≤ r) (e s : Bool) :
    installationAllowance r e s ≤ scaled (3 * r) 100000 := by
  unfold installationAllowance scaled
  simp only [Cents] at *
  cases s <;> cases e <;> simp <;> omega

/-! ## DL 8/2012 — public managers -/

inductive Exit | endSituation | endMandate
  deriving DecidableEq, Repr

/-- Source: DL 8/2012 [decreto] art. 3 (vigor 1900-01-01). A manager in an incompatible situation complies if,
within 60 days of the decree's entry into force, either the situation or the mandate is ended. -/
def art3Compliant (entry : Date) (exit : Option (Exit × Date)) : Bool :=
  match exit with
  | some (_, d) => d ≤ entry.addDays 60
  | none => false

/-- Provisions of DL 71/2007 whose effect waits for the CReSAP members to take office (art. 7 n.º 1):
art. 12 n.º 2-3, art. 13 n.º 3-4, art. 28 n.º 5, as (article, paragraph). -/
def deferredProvisions : List (Nat × Nat) := [(12, 2), (12, 3), (13, 3), (13, 4), (28, 5)]

/-- Source: DL 8/2012 [decreto] art. 7 n.º 1 (vigor 1900-01-01). An amended provision (article, paragraph) of
DL 71/2007 takes effect when the 2012 State Budget is in force and, for the listed exceptions, once the
CReSAP members have taken office. -/
def art7InEffect (prov : Nat × Nat) (budget2012InForce cresapSworn : Bool) : Bool :=
  budget2012InForce && (!(deferredProvisions.contains prov) || cresapSworn)

/-- Source: DL 8/2012 [decreto] art. 7 n.º 2 (vigor 1900-01-01). For managers in office, until the end of their
mandate the new regime cannot raise the remuneration actually paid at the decree's entry into force. -/
def art7Remuneration (sitting inMandate : Bool) (newRegime paidAtEntry : Cents) : Cents :=
  if sitting && inMandate then min newRegime paidAtEntry else newRegime

theorem art7_no_increase (n p : Cents) : art7Remuneration true true n p ≤ p := by
  simp [art7Remuneration, Int.min_le_right]

/-! ## DL 124/2019 — REN delimitation -/

/-- Source: DL 124/2019 [decreto] art. 4 n.º 4, n.º 5 e n.º 6 (vigor 2025-01-01). The REN in force may be reused in
a PDM revision/amendment under art. 199 of DL 80/2015 (instead of conforming to the strategic guidelines) if the
first consultative meeting or procedural conference took place by 2024-12-31 and the final meeting with a
favourable opinion takes place by 2025-12-31. -/
def art4ReuseAllowed (pdmProcedure : Bool) (firstMeeting : Date) (finalFavourable : Option Date) : Bool :=
  pdmProcedure && firstMeeting ≤ ⟨2024, 12, 31⟩ &&
  match finalFavourable with
  | some d => d ≤ ⟨2025, 12, 31⟩
  | none => false

/-- Source: DL 124/2019 [decreto] art. 4 n.º 4 (vigor 2025-01-01). Every other delimitation must conform. -/
def art4MustConform (pdmProcedure : Bool) (firstMeeting : Date) (finalFavourable : Option Date) : Bool :=
  !art4ReuseAllowed pdmProcedure firstMeeting finalFavourable

/-- The two cut-offs are exactly one year apart. -/
theorem art4_window_one_year :
    Date.toDays ⟨2025, 12, 31⟩ - Date.toDays ⟨2024, 12, 31⟩ = 365 := by decide

/-- Source: DL 124/2019 [decreto] art. 5 n.º 2 (vigor 1900-01-01). A proposal with favourable opinions before the
decree's entry into force is reused for the REN typologies not altered by the new guidelines. -/
def art5Reused (favourableBeforeEntry typologyAltered : Bool) : Bool :=
  favourableBeforeEntry && !typologyAltered

/-- Source: DL 124/2019 [decreto] art. 5 n.º 3 (vigor 1900-01-01). CCDR deadline: 90 days from the entry into force
of the Portaria approving the guidelines. -/
def art5CcdrDeadline (portariaEntry : Date) : Date := portariaEntry.addDays 90

/-! ## DL 33/2022 — Iberian market adjustment mechanism -/

inductive Consumption | hydroPumping | auxiliaryServices | storage | other
  deriving DecidableEq, Repr

structure Supply where
  kind : Consumption
  /-- date of a fixed-price supply contract (incl. regulated instruments, n.º 3) -/
  fixedPriceDate : Option Date
  /-- date of a hedging instrument -/
  hedgeDate : Option Date
  /-- renewal or change of price conditions (n.º 5) -/
  repriced : Bool

/-- Source: DL 33/2022 [decreto] art. 7 n.º 1 (vigor 2023-03-31). Consumptions never charged the adjustment cost. -/
def exemptByKind : Consumption → Bool
  | .other => false
  | _ => true

/-- Source: DL 33/2022 [decreto] art. 7 n.º 2, n.º 3 e n.º 5 (vigor 2023-03-31). Exemption of a consumption in
month `m` of 2023: fixed-price contracts made before 2022-04-26, or hedges made after 2022-04-26 and before
2023-03-07 for May–December 2023; lost on renewal or repricing. -/
def exemptByContract (s : Supply) (m : Nat) : Bool :=
  !s.repriced &&
  ((match s.fixedPriceDate with
    | some d => d < ⟨2022, 4, 26⟩
    | none => false) ||
   (match s.hedgeDate with
    | some d => decide (⟨2022, 4, 26⟩ < d) && decide (d < ⟨2023, 3, 7⟩) && 5 ≤ m && m ≤ 12
    | none => false))

def exempt (s : Supply) (m : Nat) : Bool := exemptByKind s.kind || exemptByContract s m

theorem hedge_on_cutoff_not_exempt (m : Nat) :
    exempt ⟨.other, none, some ⟨2022, 4, 26⟩, false⟩ m = false := by
  have h : ¬ ((⟨2022, 4, 26⟩ : Date) < ⟨2022, 4, 26⟩) := by decide
  simp [exempt, exemptByKind, exemptByContract, h]

theorem repricing_ends_contract_exemption (s : Supply) (m : Nat) (h : s.repriced = true) :
    exemptByContract s m = false := by simp [exemptByContract, h]

inductive ReportCase | fixedPrice | hedgeMay | hedgeJunDec
  deriving DecidableEq, Repr

/-- Base date of the reporting deadlines (n.º 8). -/
def reportBase : Date := ⟨2023, 3, 31⟩

/-- Source: DL 33/2022 [decreto] art. 7 n.º 8 (vigor 2023-03-31). Reporting deadline, counted in working days
from 2023-03-31: 5 for a) of n.º 2 and n.º 3, 5 for hedges for May 2023, 15 for June–December 2023. -/
def reportDeadline (hol : Date → Bool) : ReportCase → Date
  | .fixedPrice => wd hol reportBase 5
  | .hedgeMay => wd hol reportBase 5
  | .hedgeJunDec => wd hol reportBase 15

/-- Source: DL 33/2022 [decreto] art. 7 n.º 9 (vigor 2023-03-31). Market operator: 7 working days after the end of the
reporting deadline; global system manager: 5 working days to propose the MPGGS changes. -/
def operatorDeadline (hol : Date → Bool) (c : ReportCase) : Date := wd hol (reportDeadline hol c) 7
def systemManagerDeadline (hol : Date → Bool) (c : ReportCase) : Date := wd hol (reportDeadline hol c) 5

/-- Source: DL 33/2022 [decreto] art. 7 n.º 11 (vigor 2023-03-31). Two working days to correct flagged
information. -/
def correctionDeadline (hol : Date → Bool) (flagged : Date) : Date := wd hol flagged 2

/-- Weekly reporting in the first two months is valid if made at least five working days before the
first delivery day of the contract, counted back from it.

Source: DL 33/2022 [decreto] art. 7 n.º 13 (vigor 2023-03-31); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def weeklyReportTimely (hol : Date → Bool) (report firstDelivery : Date) : Bool :=
  wd hol (Date.ofDays (report.toDays - 1)) 5 < firstDelivery

/-- For a first delivery on Friday 19 May 2023 (no holidays), Sunday the 14th is too late and
Friday the 12th is in time. -/
example :
    let reported := fun report : Date => weeklyReportTimely (fun _ => false) report ⟨2023, 5, 19⟩
    reported ⟨2023, 5, 14⟩ = false ∧ reported ⟨2023, 5, 12⟩ = true := by decide +kernel

/-- Ignoring holidays, the 5-working-day deadline from Friday 2023-03-31 is 2023-04-07. -/
example : reportDeadline (fun _ => false) .fixedPrice = ⟨2023, 4, 7⟩ := by decide +kernel

/-- Source: DL 33/2022 [decreto] art. 15 (vigor 2023-03-31). In force from the day after publication (2022-05-14)
until 2023-12-31. -/
def dl33InForce (d : Date) : Bool := decide ((⟨2022, 5, 15⟩ : Date) ≤ d) && decide (d ≤ ⟨2023, 12, 31⟩)

theorem hedge_months_within_vigencia (m : Nat) (h1 : 5 ≤ m) (h2 : m ≤ 12) :
    dl33InForce ⟨2023, m, 1⟩ = true := by
  unfold dl33InForce
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨?_, ?_⟩ <;> show Date.key _ ≤ Date.key _ <;> simp only [Date.key] <;> omega

/-! ## DL 110-A/1981 — 1981 pay and pensions -/

/-- Source: DL 110-A/1981 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Gratuities of alíneas b) and c) need an order to
be updated only when not originally fixed by reference to salary letters. -/
def art6NeedsOrder (fixedByLetter : Bool) : Bool := !fixedByLetter

/-- Source: DL 110-A/1981 [corpo] art. 6 n.º 3 (vigor 1900-01-01). An update by order needs a full year since the
last fixing and an increase not above the weighted average annual pay rise (`avgRise` in milli-percent). -/
def art6UpdateLawful (lastFixed update : Date) (old new : Cents) (avgRise : Rate) : Bool :=
  decide (addYears lastFixed 1 ≤ update) && decide ((new - old) * 100000 ≤ old * avgRise)

/-- Source: DL 110-A/1981 [corpo] art. 7 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Pension from 1981-05-01, in units
of 10⁻⁵ cent: +15 %, capped by the pension computed on the pay tables; pensions paid by bodies without State
contribution are increased only by decision of those bodies; excluded categories keep their amount. -/
def art7Pension (p cap : Cents) (covered stateFunded bodyDecided : Bool) : Int :=
  if covered && (stateFunded || bodyDecided) then min (scaled p 115000) (scaled cap 100000)
  else scaled p 100000

theorem art7_increase_at_most_15 (p cap : Cents) (hp : 0 ≤ p) (c s b : Bool) :
    art7Pension p cap c s b ≤ scaled p 115000 := by
  unfold art7Pension scaled
  simp only [Cents] at *
  split <;> omega

/-- Source: DL 110-A/1981 [corpo] art. 7-A n.º 1 a) (vigor 1981-08-29). Pensionable salary from 1981-09-01:
76,5 % of the active salary of the corresponding category (10⁻⁵ cent). -/
def art7APensionableSalary (active : Cents) : Int := scaled active 76500

/-- Source: DL 110-A/1981 [corpo] art. 7-A n.º 1 b) e n.º 2 (vigor 1981-08-29). Survivor pension: at least 60 % of
the corresponding retirement pension, and never below the amount already received (10⁻⁵ cent). -/
def art7ASurvivor (computed retirement current : Cents) : Int :=
  max (max (scaled computed 100000) (scaled retirement 60000)) (scaled current 100000)

/-- Source: DL 110-A/1981 [corpo] art. 7-A n.º 2 (vigor 1981-08-29). Any recomputed pension cannot fall below the
amount received. -/
def art7ANoReduction (recomputed current : Cents) : Cents := max recomputed current

theorem art7A_survivor_floor (c r cur : Cents) :
    scaled r 60000 ≤ art7ASurvivor c r cur ∧ scaled cur 100000 ≤ art7ASurvivor c r cur := by
  unfold art7ASurvivor; omega

/-- Source: DL 110-A/1981 [corpo] art. 22 n.º 1, n.º 2 e n.º 4 (vigor 1900-01-01). Accumulation of public posts:
schedules compatible, one of inherence / shortage of qualified staff / complementarity, and at most 54 hours a
week in total; undifferentiated functions are not an accumulation. -/
def art22Allowed (undifferentiated canMeetSchedules inherent shortage complementary : Bool)
    (weeklyHours : Nat) : Bool :=
  undifferentiated ||
  (canMeetSchedules && (inherent || shortage || complementary) && weeklyHours ≤ 54)

theorem art22_cap (u s i sh c : Bool) (h : Nat) (hu : u = false) (ha : art22Allowed u s i sh c h = true) :
    h ≤ 54 := by
  subst hu; simp [art22Allowed] at ha; omega

/-- Source: DL 110-A/1981 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Existing accumulations must be confirmed,
extinguished or altered by 1981-07-31, except those granted under art. 9 of DL 191-F/79. -/
def art30RegularisedInTime (grantedUnder191F : Bool) (decision : Option Date) : Bool :=
  grantedUnder191F ||
  match decision with
  | some d => d ≤ ⟨1981, 7, 31⟩
  | none => false

/-- Source: DL 110-A/1981 [corpo] art. 30 n.º 2 (vigor 1900-01-01). No new accumulation authorisations until the
end of that period. -/
def art30NewAuthorisationPermitted (d : Date) : Bool := decide ((⟨1981, 7, 31⟩ : Date) < d)

/-! ## DL 41/2001 — crafts -/

/-- Source: DL 41/2001 [corpo] art. 15-B n.º 2 (vigor 2002-04-17). Marks and company names bearing the craft
indications may be used until 2004-12-31, always with the disclaimer in the same visual field and same size. -/
def art15BMarkUseLawful (d : Date) (disclaimer sameFieldSameSize : Bool) : Bool :=
  decide (d ≤ ⟨2004, 12, 31⟩) && disclaimer && sameFieldSameSize

/-- Source: DL 41/2001 [corpo] art. 20-A n.º 1 e n.º 2 (vigor 1900-01-01). Changes must be communicated within 30
days of occurring; reassessment follows when they concern the recognition requirements. -/
def art20ATimely (occurred communicated : Date) : Bool := communicated ≤ occurred.addDays 30
def art20AReassess (concernsRequirements : Bool) : Bool := concernsRequirements

/-- Source: DL 41/2001 [corpo] art. 20-C n.º 1, n.º 2 e n.º 3 (vigor 2002-04-17). Suspension of the craft cards:
a ground (requirements of arts. 11/14 not met, or no communication under art. 20-A), period ≤ 45 days, prior
inquiry and hearing with at least 15 days, registered-letter notification. -/
def art20CSuspensionLawful (requirementsUnmet failedToCommunicate : Bool) (periodDays hearingDays : Nat)
    (inquiry registeredLetter : Bool) : Bool :=
  (requirementsUnmet || failedToCommunicate) && periodDays ≤ 45 && 15 ≤ hearingDays && inquiry &&
  registeredLetter

/-- Source: DL 41/2001 [corpo] art. 20-D n.º 1 e n.º 2 (vigor 2002-04-17). Revocation ground: abusive or fraudulent
use, or the irregularity not remedied within the suspension period (`periodDays`, from `suspStart`). -/
def art20DRevocationGround (abusive : Bool) (suspStart : Option Date) (periodDays : Nat) (remedied : Bool)
    (today : Date) : Bool :=
  abusive ||
  match suspStart with
  | some s => !remedied && decide (s.addDays periodDays < today)
  | none => false

/-- Failing to report a change opens the whole chain: suspension, then revocation if not remedied. -/
theorem failure_to_report_leads_to_revocation (s today : Date) (p : Nat) (hp : p ≤ 45)
    (ht : s.addDays p < today) :
    art20CSuspensionLawful false true p 15 true true = true ∧
    art20DRevocationGround false (some s) p false today = true := by
  simp [art20CSuspensionLawful, art20DRevocationGround, ht, hp]

/-- Source: DL 41/2001 [corpo] art. 22 (vigor 1900-01-01). Entry into force 30 days after publication
(2001-02-09); art. 15 only with its regulations. -/
def dl41EntryIntoForce : Date := Date.addDays ⟨2001, 2, 9⟩ 30

def dl41ArticleInForce (isArt15 : Bool) (regulationsInForce : Option Date) (d : Date) : Bool :=
  if isArt15 then
    match regulationsInForce with
    | some r => decide (r ≤ d)
    | none => false
  else decide (dl41EntryIntoForce ≤ d)

example : dl41EntryIntoForce = ⟨2001, 3, 11⟩ := by decide +kernel

/-! ## DL 152/2005 — technicians for ozone-depleting substances and fluorinated gases -/

inductive Group | A | B | C | D | E | FA | FB | FC
  deriving DecidableEq, Repr

structure Tech where
  engineerOE5y : Bool          -- engineer, 5-year activity recognised by the Ordem dos Engenheiros
  engTechANET5y : Bool         -- engineer-technician, recognised by ANET
  hvacYearsLast5 : Nat         -- relevant continued HVAC/refrigeration experience within the last 5 years
  level3Listed : Bool          -- level-3 qualification in one of the listed exits (B)
  level2Listed : Bool          -- level-2 qualification in one of the listed exits (C)
  compulsorySchooling : Bool
  fireSystemsCourse : Bool
  fireSystemsYearsLast5 : Nat
  extinguisherCourse : Bool
  extinguisherYearsLast5 : Nat
  euCatI : Bool                -- category I under Reg. (UE) 2015/2067 art. 3 n.º 2 a)
  engDegree : Bool             -- licenciatura em engenharia ou engenharia técnica
  year12 : Bool
  otherDegree : Bool           -- n.º 3: other licenciados (group A)
  technician : Bool            -- n.º 3/4: technicians
  examCRAC : Bool              -- exam and CV approved by the CRAC
  examCEI : Bool               -- exam and CV approved by the CEI

/-- Source: DL 152/2005 [decreto] art. 5 n.º 5 (vigor 2018-01-01). The exam routes of n.º 3 and n.º 4 are open for
three years after the decree's entry into force (given as a parameter). -/
def examRouteOpen (entry d : Date) : Bool := decide (d < addYears entry 3)

/-- Source: DL 152/2005 [decreto] art. 5 n.º 1, n.º 2, n.º 3, n.º 4, n.º 6 e n.º 7 (vigor 2018-01-01). Qualification
in each group (ordinary route, transitional exam route, F groups for category-I holders). -/
def qualified (g : Group) (t : Tech) (examOpen : Bool) : Bool :=
  let exp := 0 < t.hvacYearsLast5
  match g with
  | .A => t.engineerOE5y || t.engTechANET5y || (examOpen && t.otherDegree && exp && t.examCRAC)
  | .B => (2 ≤ t.hvacYearsLast5 && t.level3Listed) || (examOpen && t.technician && exp && t.examCRAC)
  | .C => (2 ≤ t.hvacYearsLast5 && t.level2Listed) || (examOpen && t.technician && exp && t.examCRAC)
  | .D => t.compulsorySchooling && 3 ≤ t.fireSystemsYearsLast5 &&
          (t.fireSystemsCourse || (examOpen && t.technician && t.examCEI))
  | .E => t.compulsorySchooling && 3 ≤ t.extinguisherYearsLast5 &&
          (t.extinguisherCourse || (examOpen && t.technician && t.examCEI))
  | .FA => t.euCatI && t.engDegree
  | .FB => t.euCatI && t.year12
  | .FC => t.euCatI

/-- Once the transitional period is over, the exam route alone no longer qualifies for group A. -/
theorem exam_route_closed (t : Tech) (h1 : t.engineerOE5y = false) (h2 : t.engTechANET5y = false) :
    qualified .A t false = false := by simp [qualified, h1, h2]

theorem fa_implies_fc (t : Tech) (o : Bool) (h : qualified .FA t o = true) : qualified .FC t o = true := by
  simp [qualified] at *; exact h.1

/-- Source: DL 152/2005 [decreto] art. 7 n.º 1 e n.º 5 (vigor 2018-01-01). Expiry of a certificate: three years;
for the F groups, the EU certificate's expiry if it falls less than three years after the request. -/
def certExpiry (issue : Date) (fGroup : Bool) (request : Date) (euExpiry : Date) : Date :=
  if fGroup && decide (euExpiry < addYears request 3) then euExpiry else addYears issue 3

/-- Source: DL 152/2005 [decreto] art. 7 n.º 2 e n.º 4 (vigor 2018-01-01). A renewal request is timely if lodged at
least three months before expiry; without renewal the certificate lapses at expiry. -/
def renewalTimely (expiry request : Date) : Bool := request ≤ subMonths expiry 3
def certValidOn (expiry : Date) (renewed : Bool) (d : Date) : Bool := renewed || decide (d < expiry)

/-- Kinds of fee charged by APA. -/
inductive FeeKind | issue | exam | renewal
  deriving DecidableEq, Repr

/-- Source: DL 152/2005 [decreto] art. 7-A n.º 1 (vigor 2008-02-28). Base fee amounts in cents. -/
def baseFee : FeeKind → Cents
  | .issue => 10000
  | .exam => 5000
  | .renewal => 8000

/-- Source: DL 152/2005 [decreto] art. 7-A n.º 2 (vigor 2008-02-28). Annual CPI update (milli-percent), rounded
up to the next 0,10 €. -/
def updatedFee (fee : Cents) (cpi : Rate) : Cents :=
  let exact := fee * (100000 + cpi)        -- 10⁻⁵ cent
  let unit : Int := 10 * 100000            -- 0,10 € in 10⁻⁵ cent
  ((exact + unit - 1) / unit) * 10

theorem updatedFee_not_below (fee cpi : Int) (hf : 0 ≤ fee) (hc : 0 ≤ cpi) :
    fee ≤ updatedFee fee cpi := by
  unfold updatedFee
  show fee ≤ ((fee * (100000 + cpi) + 10 * 100000 - 1) / (10 * 100000)) * 10
  have h : fee * 100000 ≤ fee * (100000 + cpi) := Int.mul_le_mul_of_nonneg_left (by omega) hf
  generalize (fee * (100000 + cpi) : Int) = E at h ⊢
  omega

inductive Origin | ordinary | examRoute   -- art. 5 n.º 1-2 vs n.º 3-4
  deriving DecidableEq, Repr

/-- Source: DL 152/2005 [decreto] art. 7-A n.º 3 (vigor 2008-02-28). APA's share of a fee (10⁻⁵ cent): 100 % for
ordinary-route certificates, 55 % for exam-route ones (the other 45 % split equally among the other CRAC/CEI
entities); exam fees go wholly to the examining entities. -/
def apaShare (k : FeeKind) (o : Origin) (fee : Cents) : Int :=
  match k, o with
  | .exam, _ => 0
  | _, .ordinary => scaled fee 100000
  | _, .examRoute => scaled fee 55000

def othersShare (k : FeeKind) (o : Origin) (fee : Cents) : Int :=
  match k, o with
  | .exam, _ => scaled fee 100000
  | _, .ordinary => 0
  | _, .examRoute => scaled fee 45000

theorem shares_sum (k : FeeKind) (o : Origin) (fee : Cents) :
    apaShare k o fee + othersShare k o fee = scaled fee 100000 := by
  cases k <;> cases o <;> simp [apaShare, othersShare, scaled] <;> omega

/-- Alternative literal reading of n.º 3 a): every renewal is made under art. 7 n.º 2, so APA takes 100 %. -/
def apaShareProcedural (k : FeeKind) (o : Origin) (fee : Cents) : Int :=
  if k = .renewal then scaled fee 100000 else apaShare k o fee

theorem renewal_readings_differ :
    apaShare .renewal .examRoute 8000 ≠ apaShareProcedural .renewal .examRoute 8000 := by decide

inductive Infraction
  | unqualifiedRecovery | hvacUnqualified | hvacNoEN378 | fireUnqualified | fireNoStandards | annexIV
  | noInterventionSheet | sheetNotDelivered
  deriving DecidableEq, Repr

inductive Severity | grave | leve
  deriving DecidableEq, Repr

/-- Source: DL 152/2005 [decreto] art. 11 n.º 1 e n.º 2 (vigor 2014-06-01). Classification of the
contra-ordenações. -/
def severity : Infraction → Severity
  | .noInterventionSheet | .sheetNotDelivered => .leve
  | _ => .grave

inductive Conduct | completed | attempt | negligent
  deriving DecidableEq, Repr

/-- Source: DL 152/2005 [decreto] art. 11 n.º 3 (vigor 2014-06-01). Attempt and negligence are punishable. -/
def punishable : Conduct → Bool := fun _ => true

/-- Source: DL 152/2005 [decreto] art. 11 n.º 6 (vigor 2014-06-01). The conviction may be published for a grave
infraction when the coima exceeds half the abstract maximum. -/
def publicityAllowed (i : Infraction) (coima maxCoima : Cents) : Bool :=
  severity i == .grave && decide (maxCoima < 2 * coima)

theorem no_publicity_for_leve (c m : Cents) : publicityAllowed .noInterventionSheet c m = false := by
  simp [publicityAllowed, severity]

end Law.Acts.Varios.P1825
