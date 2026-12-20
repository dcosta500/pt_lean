import Law.Common

/-!
# DL 308/2007 (programa Porta 65): articles 1, 4, 5, 7, 11, 12, 13, 16-A, 16-E, 19, 24, 25, 26 (batch 007)

## Articles formalized
* 1, 16-A: the Porta 65 + target group (income drop above 20 % against either comparison base, or single-parent
  household); `dropAbove20_iff` makes the strict threshold explicit.
* 4: age eligibility of the three kinds of Porta 65 Jovem applicants (single, couple, cohabitation) and the
  one-application extension of n.ºs 3–4 for those who age out during the support.
* 5: monthly gross income RM (1/12 of the previous year, the division by months of activity for starts in the first
  semester, the 0,2 / 0,70 coefficients of the simplified regime, net result under organised accounting, the
  three-month option of n.º 10) and the adult-equivalent scale of n.º 3.
* 7: access requirements (a)–(f) of n.º 1, the typology rule of n.ºs 2 c), 4 and 5, complete file (n.º 3), the
  two-month registration deadline of n.º 7 and the permanence requirements of n.º 8.
* 11: joint application of cohabiting young people, continuation for those who stay, 15-day communication.
* 12: 12-month periods, the 60-month ceiling, the decreasing schedule, and n.º 6 (ceiling measured on the member
  who received most monthly subsidies).
* 13: additional percentages (location 20 / 10, household 15 / 20 plus 10 / 5 for single parents) and the
  cumulation rule of n.º 3.
* 16-E: Porta 65 + monthly support = rent − effort share (35 / 40 / 45 % by cumulative month), within 50–200 €.
* 19: NIF collected except for minors under 16; missing authorisation → liminary rejection.
* 24: suspension, 20 working-day proof period, repayment + 50 %, cessation grounds, 2 / 5-year ban.
* 25: evaluation at month 18 and every three years after it.
* 26: management commission ≤ 4 % of the allocation; subsidies paid by day 8; commission transferred by 31 January.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Products with a rate are kept exact, in units of 10⁻⁵ cent
  (`scaled`), wherever the statute does not round. Art. 5 divides annual amounts by 12 (or by months of activity,
  or by 3): there we use integer (floor) division, as the act gives no rounding rule.
* Facts left to judgment or to other acts (permanent residence, kinship with the landlord, adequate typology from
  the portaria, RMR / RMA from DL 68/2019 or Portaria 277-A/2010, RMMG, the subsidy percentage of the portaria,
  the sixth CIRS bracket) are inputs / parameters.
* 4 n.º 1 b): "podendo um dos elementos do casal ter idade até 37 anos" is read as age ≤ 37 (parameter
  `coupleOlderMax`). Under this reading n.º 4 ("complete 37 anos durante o prazo") grants nothing, as a member aged
  37 is already eligible under n.º 1 b); under the reading "until turning 37" (≤ 36) it is the exact analogue of
  n.º 3 (`art4_n4_readings`). The text leaves the bound open; recorded as a note, not a finding.
* 5 n.º 3: the scale uses hundredths (1 → 100, 0,7 → 70, 0,25 → 25). The adult siblings of art. 4 n.º 2 are
  "dependentes" in that definition and are weighted 0,25. At least one adult (the young applicant) is assumed.
* 5 n.º 5: applies only to starts "no decurso do 1.º semestre"; a start in the second semester falls under n.º 4
  (division by 12). This makes RM drop sharply for a start in July (`art5_semester_cliff`); n.º 9's "necessárias
  adaptações" is read as applying the same divisor to benefits. A design consequence, recorded as a note.
* 7 n.º 1 d) speaks of "O RM" and f) of "o RM ... corrigido nos termos do n.º 3 do artigo 5.º": d) is read on the
  uncorrected RM. e) uses the effort rate of art. 3 c) (rent / sum of gross incomes, not weighted), i.e. the
  uncorrected RM.
* 7 n.º 7: "no prazo de dois meses após a data da publicação" is counted as the same day two months later,
  clamped to the last day of a shorter month (`addMonths`).
* 11 n.º 4: "15 dias" with no qualifier (art. 24 says "dias úteis" expressly); the caller counts the days.
* 12 n.º 4 "de forma decrescente" is read as strictly decreasing from one 12-month period to the next.
* 13: the increases are read as percentage points added to the portaria percentage, and the "majoração adicional"
  of n.º 2 c) as part of the a) / b) increase it attaches to (not a separate "acréscimo" for n.º 3). When more than
  one increase of the same number applies, the higher is taken (n.º 3 does not say which). With these readings a
  single-parent household gets 25 points whether it has one dependent or more (`art13_monoparental_flat`).
* 16-E n.º 3: the month index is the cumulative month of support (n.º 2 "seguidos ou interpolados"); "primeiros
  12 meses", "entre os 13 ... e os 36", "entre os 37 ... e os 60" leave no gap on whole months.
* 24 n.º 3: repayment of the amounts received since the act or omission, plus 50 %, exact. The ban of n.º 5
  follows only a cessation under n.º 4; the repayment of n.º 3 is stated only for the failure to prove under n.º 3
  (other sanctions are reserved by "sem prejuízo"). Both kept as written.
* 25: months counted from the start of execution of the programme (an input).

## Findings
* `art16E_floor_without_gap`: depends on the reading. Art. 16-E n.º 3 says that the monthly support
  «suporta a diferença» between the rent and the effort share of the income (35 / 40 / 45 %); n.º 4
  says that, «Sem prejuízo do previsto nos números anteriores, o montante do apoio mensal não pode
  ser inferior a (euro) 50,00 nem superior a (euro) 200,00» (same text in the republication in DL
  38/2023).
  - the minimum has no condition: a household whose rent does not exceed its effort share still
    receives 50 € a month, although there is no difference to support; art. 16-D does not require
    that the rent exceed that share;
  - the proviso subjects n.º 4 to n.º 3, and the minimum holds only where there is a difference:
    without one there is no support. No defect.

## Left out
Articles 1 a) (description of the Jovem modality, encoded through art. 4) and the purely descriptive parts:
5 n.ºs 1–2 and 11 (what counts as income, responsibility for the information), 7 n.º 6 (area criterion delegated
to a portaria), 11 n.º 2 (content of the contract), 16-A n.ºs 2–3 (how the drop is proved), 19 n.º 1 list and
n.º 2 (form of collection), 26 n.ºs 1 and 3 (budget chapter, who transfers).
-/

namespace Law.Acts.DL_308_2007.P007

open Law

/-! ## Articles 1 and 16-A — Porta 65 + -/

/-- Income drop strictly above 20 % of the reference: `(ref − cur) > 20 % · ref`. -/
def dropAbove20 (reference current : Cents) : Bool :=
  decide (scaled (reference - current) 100000 > scaled reference 20000)

theorem dropAbove20_iff (r c : Int) : dropAbove20 r c = true ↔ 5 * c < 4 * r := by
  unfold dropAbove20 scaled
  simp only [decide_eq_true_eq]
  constructor <;> intro h <;> omega

/-- Source: DL 308/2007 [corpo] art. 1 b) (vigor 1900-01-01). Porta 65 + target: income drop above 20 % against the three preceding months or the same period of the previous year, or a single-parent household. -/
def art1_plusTarget (prev3 sameLastYear current : Cents) (monoparental : Bool) : Bool :=
  dropAbove20 prev3 current || dropAbove20 sameLastYear current || monoparental

/-- Household data for Porta 65 + (art. 16-A); incomes as supplied by AT / segurança social (n.º 3). The current
income already reflects any change in household composition (n.º 1 a)). -/
structure PlusApplicant where
  incomePrev3 : Cents
  incomeSamePeriodLastYear : Cents
  incomeCurrent : Cents
  monoparental : Bool

/-- Source: DL 308/2007 [corpo] art. 16-A n.º 1 (vigor 1900-01-01). Porta 65 + beneficiaries regardless of age: drop above 20 % (incl. by change of composition) or single-parent household. -/
def art16A_eligible (a : PlusApplicant) : Bool :=
  dropAbove20 a.incomePrev3 a.incomeCurrent || dropAbove20 a.incomeSamePeriodLastYear a.incomeCurrent
    || a.monoparental

/-- Art. 1 b) and art. 16-A n.º 1 describe the same group. -/
theorem art1_agrees_art16A (a : PlusApplicant) :
    art16A_eligible a = art1_plusTarget a.incomePrev3 a.incomeSamePeriodLastYear a.incomeCurrent a.monoparental :=
  rfl

/-- A drop of exactly 20 % does not qualify; just over 20 % does. -/
theorem drop_exactly_20 : dropAbove20 100000 80000 = false ∧ dropAbove20 100000 79999 = true := by decide

/-! ## Article 4 — Porta 65 Jovem beneficiaries -/

inductive Kind
  | single
  | couple (notSeparated residesInDwelling : Bool)
  | cohabitation

/-- `18 ≤ a ≤ 35`. -/
def youngAge (a : Nat) : Bool := 18 ≤ a && a ≤ 35

/-- Source: DL 308/2007 [corpo] art. 4 n.º 1 (vigor 2024-09-01). Age eligibility: single 18–35; couple (not judicially separated or in união de facto, residing in the dwelling) 18–35, one member up to `coupleOlderMax` (37); cohabiting young people 18–35. -/
def art4_eligible (coupleOlderMax : Nat) : Kind → List Nat → Bool
  | .single, [a] => youngAge a
  | .couple ns res, [a, b] =>
      ns && res && 18 ≤ a && 18 ≤ b && ((a ≤ 35 && b ≤ coupleOlderMax) || (b ≤ 35 && a ≤ coupleOlderMax))
  | .cohabitation, as => decide (2 ≤ as.length) && as.all youngAge
  | _, _ => false

/-- Source: DL 308/2007 [corpo] art. 4 n.º 3 (vigor 2024-09-01). A young person who turned 36 during the support may still apply to one subsequent, consecutive application. -/
def art4_singleRenewalAge (age : Nat) (turned36DuringSupport consecutive : Bool) (extensionsUsed : Nat) : Bool :=
  youngAge age || (turned36DuringSupport && consecutive && extensionsUsed == 0)

/-- Source: DL 308/2007 [corpo] art. 4 n.º 4 (vigor 2024-09-01). Same extension when a couple member turns 37 during the support (age test of the older member, bound `coupleOlderMax`). -/
def art4_coupleOlderRenewalAge (coupleOlderMax age : Nat) (turned37DuringSupport consecutive : Bool)
    (extensionsUsed : Nat) : Bool :=
  (18 ≤ age && age ≤ coupleOlderMax) || (turned37DuringSupport && consecutive && extensionsUsed == 0)

/-- Inclusive reading (`≤ 37`): a member who has just turned 37 is eligible without n.º 4. Exclusive reading
(`≤ 36`): n.º 4 is what makes the renewal possible. -/
theorem art4_n4_readings :
    (∀ t c u, art4_coupleOlderRenewalAge 37 37 t c u = true) ∧
    (art4_coupleOlderRenewalAge 36 37 false true 0 = false ∧ art4_coupleOlderRenewalAge 36 37 true true 0 = true) := by
  refine ⟨?_, by decide⟩
  intro t c u; simp [art4_coupleOlderRenewalAge]

/-- The extension can be used only once. -/
theorem art4_single_one_extension (t c : Bool) : art4_singleRenewalAge 36 t c 1 = false := by
  simp [art4_singleRenewalAge, youngAge]

/-! ## Article 5 — monthly gross income (RM) -/

/-- Category B income regime. -/
inductive CatB
  | none
  /-- simplified regime: `salesEtc` = sales of goods/products, hotel/restaurant services and price subsidies;
  `others` = remaining category B income (production variation excluded). -/
  | simplified (salesEtc others : Cents)
  | organised (netResult : Cents)

/-- Source: DL 308/2007 [corpo] art. 5 n.º 6 (vigor 2024-09-01). Simplified regime: 0,2 × sales etc. + 0,70 × other category B income (in 10⁻⁵ cent). -/
def art5_simplifiedScaled (salesEtc others : Cents) : Int :=
  scaled salesEtc 20000 + scaled others 70000

/-- Source: DL 308/2007 [corpo] art. 5 n.º 7 (vigor 2024-09-01). Annual gross category B income (cents): simplified regime coefficients (n.º 6), net result under organised accounting (n.º 7). -/
def art5_catBGross : CatB → Cents
  | .none => 0
  | .simplified s o => art5_simplifiedScaled s o / 100000
  | .organised r => r

/-- Income of one member in the year before the application. -/
structure MemberIncome where
  /-- category A, annual gross, incl. holiday and Christmas subsidies received -/
  catAAnnual : Cents
  catB : CatB
  /-- grants, prizes and income-replacement benefits of the year (n.º 2, n.º 9) -/
  benefitsAnnual : Cents
  /-- started professional activity in the first semester of the previous year (n.º 5) -/
  startedFirstSemester : Bool
  monthsActive : Nat

/-- Divisor of the annual amounts: months of activity for a first-semester start (n.º 5), otherwise 12 (n.º 4). -/
def art5_divisor (m : MemberIncome) : Nat :=
  if m.startedFirstSemester && 1 ≤ m.monthsActive && m.monthsActive ≤ 12 then m.monthsActive else 12

/-- Source: DL 308/2007 [corpo] art. 5 n.º 4 (vigor 2024-09-01). Monthly gross income of a member: annual A + B (+ benefits, n.º 9) divided by 12, or by the months of activity (n.º 5); A and B cumulated (n.º 8). -/
def art5_memberRM (m : MemberIncome) : Cents :=
  (m.catAAnnual + art5_catBGross m.catB + m.benefitsAnnual) / (art5_divisor m : Int)

/-- Source: DL 308/2007 [corpo] art. 5 n.º 10 (vigor 2024-09-01). Alternative: the incomes of the three months before the application (incl. subsidy twelfths), averaged. -/
def art5_threeMonthRM (m1 m2 m3 : Cents) : Cents := (m1 + m2 + m3) / 3

/-- Source: DL 308/2007 [corpo] art. 5 n.º 13 (vigor 2024-09-01). Household RM: sum over the young person(s) and all members (cohabitants included). -/
def art5_householdRM (ms : List MemberIncome) : Cents := (ms.map art5_memberRM).foldl (· + ·) 0

/-- Source: DL 308/2007 [corpo] art. 5 n.º 3 (vigor 2024-09-01). Adult-equivalent scale in hundredths: 1 for the first adult, 0,7 for each other adult, 0,25 per dependent, +0,25 per person with permanent disability ≥ 60 %. -/
def art5_scale (adults dependents disabled60 : Nat) : Nat :=
  100 + 70 * (adults - 1) + 25 * dependents + 25 * disabled60

/-- Corrected RM ≤ x ⇔ `RM · 100 ≤ x · scale` (exact comparison, no division). -/
def correctedAtMost (rm : Cents) (scale : Nat) (x : Cents) : Bool := decide (rm * 100 ≤ x * (scale : Int))

/-- Two people starting with the same annual income of 12 000 €: started in June (7 months, n.º 5) vs. in July
(second semester, n.º 4, divided by 12). -/
theorem art5_semester_cliff :
    art5_memberRM ⟨1200000, .none, 0, true, 7⟩ = 171428 ∧
    art5_memberRM ⟨1200000, .none, 0, false, 6⟩ = 100000 := by decide

/-- The scale grows with every member. -/
theorem art5_scale_mono (a d x : Nat) (h : 1 ≤ a) :
    art5_scale a d x < art5_scale (a + 1) d x ∧ art5_scale a d x < art5_scale a (d + 1) x := by
  unfold art5_scale; omega

/-! ## Article 7 — access requirements -/

structure JovemApplication where
  allResidePermanent : Bool        -- n.º 1 a)
  anyOwnsOrRentsOther : Bool       -- n.º 1 b)
  anyRelatedToLandlord : Bool      -- n.º 1 c)
  /-- uncorrected household RM (art. 5), also the income of the effort rate (art. 3 c)) -/
  rm : Cents
  /-- art. 5 n.º 3 scale, in hundredths -/
  scale : Nat
  rent : Cents
  /-- renda máxima de referência (art. 3 d)), parameter -/
  rmr : Cents
  rmmg : Cents
  typologyOk : Bool                -- n.º 2 c), via `art7_typologyAllowed`
  fileComplete : Bool              -- n.º 3

/-- Source: DL 308/2007 [corpo] art. 7 n.º 1 d) (vigor 2024-09-01). RM not above four times the reference rent. -/
def art7_d (rm rmr : Cents) : Bool := decide (rm ≤ 4 * rmr)

/-- Source: DL 308/2007 [corpo] art. 7 n.º 1 e) (vigor 2024-09-01). Effort rate (rent / gross income) at most 60 %. -/
def art7_e (rent income : Cents) : Bool := decide (scaled rent 100000 ≤ scaled income 60000)

/-- Source: DL 308/2007 [corpo] art. 7 n.º 1 f) (vigor 2024-09-01). RM corrected by the adult-equivalent scale not above four times the RMMG. -/
def art7_f (rm : Cents) (scale : Nat) (rmmg : Cents) : Bool := correctedAtMost rm scale (4 * rmmg)

/-- Source: DL 308/2007 [corpo] art. 7 n.º 1 (vigor 2024-09-01). Access to Porta 65 Jovem: requirements a)–f) of n.º 1, adequate typology (n.º 2 c)) and complete file (n.º 3); age by art. 4. -/
def art7_access (a : JovemApplication) : Bool :=
  a.allResidePermanent && !a.anyOwnsOrRentsOther && !a.anyRelatedToLandlord &&
  art7_d a.rm a.rmr && art7_e a.rent a.rm && art7_f a.rm a.scale a.rmmg && a.typologyOk && a.fileComplete

/-- Source: DL 308/2007 [corpo] art. 7 n.º 4 (vigor 2024-09-01). Typology: the adequate one (n.º 2 c), portaria), one above it for disability ≥ 60 % or rooms without exterior windows (n.º 4), or any if the rent is within the limit of the adequate typology (n.º 5). -/
def art7_typologyAllowed (adequate actual : Nat) (disabled60 windowlessRoom : Bool)
    (rent limitAdequate : Cents) : Bool :=
  actual ≤ adequate || (actual == adequate + 1 && (disabled60 || windowlessRoom)) || decide (rent ≤ limitAdequate)

/-- Same day `k` months later, clamped to the end of a shorter month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 308/2007 [corpo] art. 7 n.º 7 (vigor 2024-09-01). Payment requires registering the lease on the portal das finanças within two months of the publication of the results, on pain of exclusion. -/
def art7_registeredInTime (published registered : Date) : Bool := decide (registered ≤ addMonths published 2)

/-- Source: DL 308/2007 [corpo] art. 7 n.º 8 (vigor 2024-09-01). During the support the beneficiary must keep requirements a) and b) of n.º 1. -/
def art7_keepsSupport (allResidePermanent anyOwnsOrRentsOther : Bool) : Bool :=
  allResidePermanent && !anyOwnsOrRentsOther

/-- d) and e) together cap the rent at 2,4 times the reference rent. -/
theorem art7_rent_cap (rent rm rmr : Int) (hd : art7_d rm rmr = true) (he : art7_e rent rm = true) :
    10 * rent ≤ 24 * rmr := by
  unfold art7_d art7_e scaled at *
  unfold Cents at *
  simp only [decide_eq_true_eq] at *
  omega

example : addMonths ⟨2024, 12, 31⟩ 2 = ⟨2025, 2, 28⟩ := by decide
example : art7_registeredInTime ⟨2024, 12, 31⟩ ⟨2025, 3, 1⟩ = false := by decide

/-! ## Article 11 — several applicants -/

/-- Source: DL 308/2007 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Cohabiting young people apply jointly and all sign the lease. -/
def art11_applicationValid (cohabiting allApplyJointly allOnLease : Bool) : Bool :=
  !cohabiting || (allApplyJointly && allOnLease)

/-- Source: DL 308/2007 [corpo] art. 11 n.º 3 (vigor 1900-01-01). If one young person leaves, the support continues for those who remain (recomputed on the new RM). -/
def art11_supportContinues (remaining : Nat) : Bool := decide (0 < remaining)

/-- Source: DL 308/2007 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The departure is communicated to the IHRU within 15 days of leaving. -/
def art11_exitCommunicatedInTime (daysAfterExit : Nat) : Bool := decide (daysAfterExit ≤ 15)

/-! ## Article 12 — model of the Porta 65 Jovem support -/

/-- Source: DL 308/2007 [corpo] art. 12 n.º 6 (vigor 2017-11-27). Months of support still available (ceiling 60, n.º 1), measured on the young person who received most monthly subsidies (couples and cohabitants). -/
def art12_remaining (received : List Nat) : Nat := 60 - received.foldl max 0

/-- Source: DL 308/2007 [corpo] art. 12 n.º 1 (vigor 2017-11-27). A subsequent application is possible while the 60-month ceiling is not reached; each grant runs for 12 months. -/
def art12_canRenew (received : List Nat) : Bool := decide (0 < art12_remaining received)

/-- Source: DL 308/2007 [corpo] art. 12 n.º 4 (vigor 2017-11-27). Subsidy percentages by 12-month period (portaria, n.º 5) must decrease: at most five periods (60 months), each lower than the previous. -/
def art12_scheduleValid : List Rate → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => decide (b < a) && art12_scheduleValid (b :: rest)

def art12_scheduleOk (s : List Rate) : Bool := decide (s.length ≤ 5) && art12_scheduleValid s

theorem foldl_max_ge (l : List Nat) (a : Nat) : a ≤ l.foldl max a := by
  induction l generalizing a with
  | nil => simp
  | cons x xs ih => exact Nat.le_trans (Nat.le_max_left a x) (ih (max a x))

theorem foldl_max_mono (l : List Nat) (a b : Nat) (h : a ≤ b) : l.foldl max a ≤ l.foldl max b := by
  induction l generalizing a b with
  | nil => simpa using h
  | cons x xs ih => exact ih _ _ (by simp only [Nat.max_def]; split <;> split <;> omega)

/-- Adding a member never extends the support (n.º 6). -/
theorem art12_member_shortens (x : Nat) (l : List Nat) : art12_remaining (x :: l) ≤ art12_remaining l := by
  unfold art12_remaining
  have : l.foldl max 0 ≤ l.foldl max (max 0 x) := foldl_max_mono l 0 _ (Nat.zero_le _)
  simp only [List.foldl_cons]
  omega

/-! ## Article 13 — additional support -/

structure AddOnFacts where
  historicOrRehabArea : Bool   -- n.º 1 a)
  interiorArea : Bool          -- n.º 1 b) (Portaria 1467-A/2001)
  dependents : Nat
  disabled60 : Bool
  monoparental : Bool

/-- Source: DL 308/2007 [corpo] art. 13 n.º 1 (vigor 2017-11-27). Location increase: 20 points in historic / rehabilitation / critical areas, 10 in interior areas; only one counts (n.º 3), the higher taken. -/
def art13_location (f : AddOnFacts) : Rate :=
  if f.historicOrRehabArea then 20000 else if f.interiorArea then 10000 else 0

/-- Source: DL 308/2007 [corpo] art. 13 n.º 2 (vigor 2017-11-27). Household increase: 15 points for one dependent or disability ≥ 60 % (+10 single parent), 20 for two or more dependents (+5 single parent); only one counts (n.º 3), the higher taken. -/
def art13_household (f : AddOnFacts) : Rate :=
  let b : Rate := if 2 ≤ f.dependents then 20000 + (if f.monoparental then 5000 else 0) else 0
  let a : Rate := if f.dependents = 1 || f.disabled60 then 15000 + (if f.monoparental then 10000 else 0) else 0
  max a b

/-- Source: DL 308/2007 [corpo] art. 13 n.º 3 (vigor 2017-11-27). Subsidy percentage: the portaria percentage plus one location increase and one household increase. -/
def art13_percentage (base : Rate) (f : AddOnFacts) : Rate := base + art13_location f + art13_household f

theorem art13_location_le (f : AddOnFacts) : art13_location f ≤ 20000 := by
  unfold art13_location; repeat' split
  all_goals (unfold Rate; omega)

theorem art13_household_le (f : AddOnFacts) : art13_household f ≤ 25000 := by
  dsimp only [art13_household]; rw [Int.max_def]; repeat' split
  all_goals (unfold Rate at *; omega)

/-- The total increase never exceeds 45 points. -/
theorem art13_max (f : AddOnFacts) : art13_location f + art13_household f ≤ 45000 := by
  have := art13_location_le f; have := art13_household_le f; unfold Rate at *; omega

/-- A single-parent household gets the same 25 points with one dependent or with several. -/
theorem art13_monoparental_flat (h l : Bool) (d : Nat) (x : Bool) (hd : 1 ≤ d) :
    art13_household ⟨h, l, d, x, true⟩ = 25000 := by
  unfold art13_household
  by_cases h2 : 2 ≤ d
  · have : ¬ d = 1 := by omega
    simp [h2, this, Int.max_def]
    split <;> simp
  · have : d = 1 := by omega
    subst this; simp [Int.max_def]

/-! ## Article 16-E — model of the Porta 65 + support -/

/-- Source: DL 308/2007 [corpo] art. 16-E n.º 3 (vigor 1900-01-01). Maximum effort rate by cumulative month of support: 35 % (1–12), 40 % (13–36), 45 % (37–60). -/
def art16E_effortRate (month : Nat) : Rate :=
  if month ≤ 12 then 35000 else if month ≤ 36 then 40000 else 45000

/-- Rent minus the effort share of the household income, in 10⁻⁵ cent. -/
def art16E_gap (rent income : Cents) (month : Nat) : Int :=
  scaled rent 100000 - scaled income (art16E_effortRate month)

/-- Source: DL 308/2007 [corpo] art. 16-E n.º 4 (vigor 1900-01-01). Monthly support (10⁻⁵ cent), floor reading: the gap of n.º 3 bounded by 50 € and 200 €. -/
def art16E_support (rent income : Cents) (month : Nat) : Int :=
  max (5000 * 100000) (min (20000 * 100000) (art16E_gap rent income month))

/-- Source: DL 308/2007 [corpo] art. 16-E n.º 3 (vigor 1900-01-01). Monthly support (10⁻⁵ cent), gap reading: nothing when rent does not exceed the effort share, otherwise the bounded gap. -/
def art16E_supportGapReading (rent income : Cents) (month : Nat) : Int :=
  if art16E_gap rent income month ≤ 0 then 0 else art16E_support rent income month

/-- Source: DL 308/2007 [corpo] art. 16-E n.º 1 (vigor 1900-01-01). Support runs in 12-month grants up to 60 months; renewals require the access requirements (n.º 5). -/
def art16E_canRenew (monthsReceived : Nat) (requirementsMet : Bool) : Bool :=
  decide (monthsReceived < 60) && requirementsMet

theorem art16E_bounds (r i : Int) (m : Nat) :
    5000 * 100000 ≤ art16E_support r i m ∧ art16E_support r i m ≤ 20000 * 100000 := by
  unfold art16E_support; constructor <;> omega

/-- Decreasing support (n.º 2): with the same rent and income the support never grows with the month. -/
theorem art16E_nonincreasing (r i : Int) (hi : 0 ≤ i) (m₁ m₂ : Nat) (h : m₁ ≤ m₂) :
    art16E_support r i m₂ ≤ art16E_support r i m₁ := by
  have hg : art16E_gap r i m₂ ≤ art16E_gap r i m₁ := by
    unfold art16E_gap art16E_effortRate scaled
    split <;> split <;> (try split) <;> (try split) <;> omega
  unfold art16E_support; omega

/-- Finding that depends on the reading: if the minimum of 16-E n.º 4 has no condition, for every
income and every rent at or below 35 % of it the support is 50 €. No defect on the other reading, in
which the minimum presupposes the difference of n.º 3 and the support is zero. -/
theorem art16E_floor_without_gap (r i : Int) (hr : 100 * r ≤ 35 * i) :
    art16E_support r i 1 = 5000 * 100000 ∧ art16E_supportGapReading r i 1 = 0 := by
  have hg : art16E_gap r i 1 ≤ 0 := by
    unfold art16E_gap art16E_effortRate scaled; simp; omega
  refine ⟨?_, by simp [art16E_supportGapReading, hg]⟩
  unfold art16E_support; omega

/-- Concrete case: rent 500 €, income 2 000 € (25 % effort), single-parent household (eligible by 16-A n.º 1 b)). -/
example : art16A_eligible ⟨200000, 200000, 200000, true⟩ = true ∧ art16E_support 50000 200000 1 = 5000 * 100000 := by
  decide

/-! ## Article 19 — personal data -/

/-- Source: DL 308/2007 [corpo] art. 19 n.º 1 f) (vigor 2023-05-30). The tax number is collected for every person except minors under 16. -/
def art19_nifCollected (age : Nat) : Bool := decide (16 ≤ age)

/-- Source: DL 308/2007 [corpo] art. 19 n.º 3 (vigor 2023-05-30). Missing authorisation (of the applicants and members) to confirm the data → liminary rejection. -/
def art19_liminaryRejection (authorisations : List Bool) : Bool := !authorisations.all id

/-! ## Article 24 — suspension and cessation -/

inductive SuspensionOutcome
  /-- restart and payment of the suspended period (n.º 2) -/
  | resumed
  /-- immediate cessation and repayment + 50 % (n.º 3) -/
  | ceasedWithRepayment
  | pending
  deriving DecidableEq, Repr

/-- Source: DL 308/2007 [corpo] art. 24 n.º 3 (vigor 2023-05-30). After suspension (n.º 1): proof of regularity resumes the support with back pay (n.º 2); no proof within 20 working days of receiving the notice ends it with repayment. -/
def art24_afterSuspension (proved : Bool) (workingDaysSinceReceipt : Nat) : SuspensionOutcome :=
  if proved && workingDaysSinceReceipt ≤ 20 then .resumed
  else if workingDaysSinceReceipt > 20 then .ceasedWithRepayment
  else .pending

/-- Source: DL 308/2007 [corpo] art. 24 n.º 3 (vigor 2023-05-30). Repayment: the amounts received since the act or omission plus 50 % (10⁻⁵ cent). -/
def art24_repayment (receivedSinceAct : Cents) : Int := scaled receivedSinceAct 150000

/-- Source: DL 308/2007 [corpo] art. 24 n.º 4 (vigor 2023-05-30). Grounds on which the IHRU may end the support: false declarations, omission of relevant facts, or a ground for the landlord to terminate the lease (e.g. rent arrears for more than three months). -/
def art24_cessationGround (falseDeclaration omission otherNRAUGround : Bool) (arrearsMonths : Nat) : Bool :=
  falseDeclaration || omission || otherNRAUGround || decide (3 < arrearsMonths)

/-- Source: DL 308/2007 [corpo] art. 24 n.º 5 (vigor 2023-05-30). After a cessation under n.º 4, no public housing support for 2 years, 5 with dolo. -/
def art24_banYears (ceasedUnderN4 dolo : Bool) : Nat :=
  if ceasedUnderN4 then (if dolo then 5 else 2) else 0

/-- Exactly three months of arrears is not, by itself, the example ground of n.º 4 c). -/
theorem art24_arrears_boundary : art24_cessationGround false false false 3 = false ∧
    art24_cessationGround false false false 4 = true := by decide

/-! ## Article 25 — evaluation -/

/-- Source: DL 308/2007 [corpo] art. 25 (vigor 2023-05-30). External evaluation after 18 months of execution, then every three years. -/
def art25_evaluationDue (monthOfExecution : Nat) : Bool :=
  monthOfExecution == 18 || (18 < monthOfExecution && (monthOfExecution - 18) % 36 == 0)

/-! ## Article 26 — budget -/

/-- Source: DL 308/2007 [corpo] art. 26 n.º 2 (vigor 2023-05-30). The IHRU management commission may not exceed 4 % of the total allocation. -/
def art26_commissionOk (commission allocation : Cents) : Bool :=
  decide (0 ≤ commission ∧ scaled commission 100000 ≤ scaled allocation 4000)

/-- Source: DL 308/2007 [corpo] art. 26 n.º 3 (vigor 2023-05-30). The subsidy is transferred to the beneficiaries by day 8 of the month it concerns. -/
def art26_subsidyInTime (year month : Nat) (paid : Date) : Bool :=
  decide (paid ≤ ⟨year, month, 8⟩)

/-- Source: DL 308/2007 [corpo] art. 26 n.º 4 (vigor 2023-05-30). The DGTF transfers the commission to the IHRU by 31 January of each year. -/
def art26_commissionInTime (year : Nat) (paid : Date) : Bool :=
  decide (paid ≤ ⟨year, 1, 31⟩)

end Law.Acts.DL_308_2007.P007
