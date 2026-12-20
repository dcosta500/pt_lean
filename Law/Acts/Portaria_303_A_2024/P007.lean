import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 303-A/2024 (PEPAC: young farmers — C.2.2.1 «Prémio instalação» and C.2.2.2 «Investimento produtivo»), part 7

## Articles formalized
[decreto] 3 (definitions: young farmer age 18–40 inclusive at the application date, exclusivity, "not concluded"
= physical and financial execution ≤ 50 %), 4 (beneficiaries: natural persons; sociedades por quotas whose
sócios-gerentes are all young farmers, jointly hold the majority and each > 25 %), 5 (eligibility of beneficiaries
and the moment each condition is checked, n.ºs 1–9), 6 (adequate agricultural training; supplementary 50 h + 100 h
training started within 12 months of the termo de aceitação), 8 (business plan: 5 years, VPP ≥ 11 480 € per young
farmer and ≤ 1 500 000 € per beneficiary, investment ≥ 25 000 € per young farmer), 9 (prize 25 000 € + 25 000 €
exclusivity + 5 000 € vulnerable territory, per sócio-gerente; 120 % cap), 10 (two payment tranches), 12
(eligibility of operations: 25 000 € minimum, ≤ 50 % execution, VAL, irrigation savings 7,5 % / 5 %), 13 (temporal
eligibility not before 2023-01-01; pre-application expenses in the first payment request within 60 days), 16
(45 / 60 / 5 working-day deadlines), 17 (30 working days for the termo de aceitação), 18 (obligations and their
periods), 19 (6 / 24 months to start / conclude), 21 (payment requests: advance ≤ 50 % with 100 % guarantee, ≥ 10 %
each, 90-day chains, closure year), 22 (45 working-day opinion), 25 n.ºs 3–4 (reduction for over-declaration).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Working-day periods use `Law.Prazos.addC (C.biz)` for an
  arbitrary holiday calendar `C` (start day excluded); month periods use `Law.Prazos.addMonths`; "dias seguidos"
  are calendar days (day numbers of `Date.toDays`).
* Age (3 d)) is completed years, computed from the sortable date key; "40 anos, inclusive" = until the day before
  the 41st birthday.
* 4 b): «todos os sócios-gerentes sejam jovens agricultores, que detenham a maioria do capital social e uma
  participação individual superior a 25 %» is read as: the sócios-gerentes jointly hold > 50 % and each holds > 25 %.
  Consequence (`company_at_most_three_gerentes`): an eligible company has 1 to 3 sócios-gerentes, so the prize of a
  company is at most 3 × 55 000 € (`company_prize_le`).
* 5 n.º 2 e)/f): the exception «exceto nos dois anos anteriores ao ano de apresentação» is read as: aid received
  (registration started) only in years Y−1 or Y−2. A status reading of f) ("currently registered") would make the
  exception swallow the rule (whoever is registered now was registered in Y−1), so it is not used.
* 5 timing (n.ºs 4, 5, 6, 8) is a function `checkStage` from condition to the latest procedural stage; `none` where
  the article sets no moment. n.º 8 (no previous agricultural activity) moves 2 a) from decision to acceptance and
  gives 2 c) the acceptance moment; `noActivity_never_earlier` shows it only relaxes.
* 6 n.º 1 a): level 2, 4 or 5 in areas 621/622/623, or level 6–8 higher education in the agricultural, forest or
  animal areas.
* 10: «80 % do prémio base acrescido da majoração por localização» / «20 % do prémio base acrescido da majoração do
  regime de exclusividade» has two readings: A (percent of the base only, bonus added in full) and B (percent of base
  + bonus). Only A pays the art. 9 amount (`tranchesA_sum`, `tranchesB_short`); A is used.
* 12 n.º 1 c): the VAL threshold is not stated; viability is a `Bool` input. 12 n.º 5 «redução efetiva … de 5 %» is
  read as at least 5 %.
* 13 n.º 3 «60 dias» does not say "seguidos" (unlike 21 n.ºs 7–8); both continuous and working-day readings are given
  (`firstRequestDeadlineCont` ≤ `firstRequestDeadlineWork`, `deadline60_readings`).
* 25 n.º 3: the 10 % threshold is read against the validated amount (reading V); a reading against the declared
  amount (D) is also given and they differ (`threshold_readings_differ`). Amounts are support amounts; the additional
  reduction equals the difference; n.º 4 floors the result at 0.
* Judgement calls (licences, coherence, viability, "motivo justificado", "casos excecionais") are `Bool` inputs.

## Notes (not findings)
* 6 n.º 1 a) skips qualification level 3: a level-2 qualification in area 621 counts, a level-3 one does not
  (`training_level_gap`). Whether level-3 qualifications exist in those areas is outside the DB.
* 5 n.º 2 f) read literally excludes a candidate who registered agricultural activity with the AT in the application
  year itself (`registered_in_application_year_excluded`), while 5 n.º 7 a) lists the «Declaração de início de
  atividade» as proof of n.º 1 c). Whether this bites depends on the declaration being for agricultural activity and
  on "quando aplicável"; recorded as a note.
* 5 n.º 9 disapplies the whole of 2 g), including the bar on a previous installation prize; the art. 3 d)/f)
  "primeira instalação" requirement (art. 4 a)) still applies, so this is harmless.
* 9 n.º 3 repeats 8 n.º 2 d) (25 000 € per sócio-gerente).
* 21 n.º 6: every request ≥ 10 % of the approved public expenditure, so at most 10 requests
  (`at_most_ten_requests`); read literally a final residual < 10 % cannot be claimed (avoidable by planning).
* 25 n.º 3 has a cliff at the 10 % threshold (`reduction_cliff`); the payable support reaches 0 when the declared
  amount is twice the validated one (`reduction_zero_at_double`).

## Findings
* 9 n.ºs 2 and 5 (depends on the reading): the prize «assume a forma de montante fixo» (25 000 € +
  25 000 € + 5 000 €), and 9 n.º 5 caps «A soma do montante do prémio à instalação e do valor do
  apoio … C.2.2.2» at «120 % do montante de investimento elegível aprovado». If the plan's
  investment is the "investimento elegível aprovado", the minimum this chapter accepts (8 n.º 2 d),
  9 n.º 3: 25 000 €) gives a cap of 30 000 €, below the 55 000 € full prize even with no C.2.2.2
  support (`fixed_prize_exceeds_cap`); the full prize needs ≥ 45 833,34 € (`full_prize_needs`). If
  «montante fixo» is only the form of the support (not a percentage of the expense), n.º 5 is a
  limit that always applies and there is no conflict; what stays open is which of the two amounts
  gives way when there is also C.2.2.2 support. If the amount is guaranteed, it clashes with the
  limit.

## Left out
Annex i (eligible expenses) and annex iii (reductions and exclusions) are not in this batch; the documentary proofs
of 5 n.º 7 are folded into the 1 c) input; the content of the business plan items 8 n.º 2 a), c), e); the selection
criteria (16 n.º 4, 18 n.º 4); the EU rules on site visits (22 n.º 5).
-/

namespace Law.Acts.Portaria_303_A_2024.P007

open Law Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Completed years of age on date `on` for someone born on `birth` (0 if `on` precedes `birth`). -/
def ageAt (birth on : Date) : Nat := (on.key - birth.key) / 10000

/-- Source: Portaria 303-A/2024 [decreto] art. 3 d) (vigor 1900-01-01). Young farmer: aged 18 to 40 inclusive at
the application date and installing for the first time (3 f), an input). -/
def jovemAgricultor (birth application : Date) (firstInstallation : Bool) : Bool :=
  decide (18 ≤ ageAt birth application) && decide (ageAt birth application ≤ 40) && firstInstallation

/-- Source: Portaria 303-A/2024 [decreto] art. 3 c) (vigor 1900-01-01). Installation in exclusivity: no income from
another professional activity (public aid and non-professional income are allowed). -/
def exclusivity (otherProfessionalIncome : Cents) : Bool := decide (otherProfessionalIncome = 0)

/-- Source: Portaria 303-A/2024 [decreto] art. 3 e) (vigor 1900-01-01). Operation not materially concluded nor fully
executed: physical and financial execution both ≤ 50 % (milli-percent). -/
def notConcluded (physical financial : Rate) : Bool :=
  decide (physical ≤ 50000) && decide (financial ≤ 50000)

theorem young_until_day_before_41 :
    jovemAgricultor ⟨1985, 6, 10⟩ ⟨2026, 6, 9⟩ true = true ∧
    jovemAgricultor ⟨1985, 6, 10⟩ ⟨2026, 6, 10⟩ true = false := by decide

/-! ## Art. 4 — beneficiaries -/

/-- A sócio-gerente: young-farmer status (art. 3 d)) and share of the capital (milli-percent). -/
structure Gerente where
  young : Bool
  share : Int

def sumShares : List Gerente → Int
  | [] => 0
  | g :: gs => g.share + sumShares gs

def allYoungAbove25 : List Gerente → Bool
  | [] => true
  | g :: gs => g.young && decide (g.share > 25000) && allYoungAbove25 gs

/-- Source: Portaria 303-A/2024 [decreto] art. 4 a), b) (vigor 1900-01-01). Natural person who is a young farmer, or
sociedade por quotas with agricultural activity in its object whose sócios-gerentes are all young farmers, jointly
hold the majority of the capital and each more than 25 %. -/
inductive Applicant
  | person (young : Bool)
  | company (quotas agriObject : Bool) (gerentes : List Gerente)

def Applicant.eligible : Applicant → Bool
  | .person y => y
  | .company q a gs => q && a && allYoungAbove25 gs && decide (sumShares gs > 50000)

/-- Number of young farmers counted "por jovem agricultor, pessoa singular ou sócio-gerente". -/
def Applicant.farmers : Applicant → Nat
  | .person _ => 1
  | .company _ _ gs => gs.length

theorem sum_ge_of_all (gs : List Gerente) (h : allYoungAbove25 gs = true) :
    sumShares gs ≥ 25001 * gs.length := by
  induction gs with
  | nil => simp [sumShares]
  | cons g gs ih =>
    simp only [allYoungAbove25, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [sumShares, List.length_cons]
    omega

/-- An eligible company has between one and three sócios-gerentes (shares of the capital total ≤ 100 %). -/
theorem company_at_most_three_gerentes (q a : Bool) (gs : List Gerente)
    (h : (Applicant.company q a gs).eligible = true) (hcap : sumShares gs ≤ 100000) :
    1 ≤ gs.length ∧ gs.length ≤ 3 := by
  simp only [Applicant.eligible, Bool.and_eq_true, decide_eq_true_eq] at h
  have := sum_ge_of_all gs h.1.2
  cases gs with
  | nil => simp [sumShares] at h
  | cons g gs => simp only [List.length_cons] at *; omega

/-! ## Art. 5 — eligibility of beneficiaries -/

/-- Inputs for art. 5. Years are calendar years. -/
structure Candidate where
  isCompany : Bool
  legallyConstituted : Bool      -- 1 a)
  taxSSRegular : Bool            -- 1 b)
  activityConditions : Bool      -- 1 c) (proved by the documents of n.º 7)
  reposicoesRegular : Bool       -- 1 d) (or guarantee to IFAP)
  rcbeSubject : Bool             -- 2 a)
  rcbeUpToDate : Bool
  euFundsCrime : Bool            -- 2 b)
  holderAndSIP : Bool            -- 2 c)
  adequateTraining : Bool        -- 2 d) (art. 6)
  pedidoUnicoYears : List Nat    -- 2 e) years in which pedido único aid was received
  atRegistrationYear : Option Nat -- 2 f) year of AT registration with agricultural activity
  previousInvestmentAid : Bool   -- 2 g)
  previousInstallationPrize : Bool
  vitiApproval24m : Bool         -- n.º 9 (B.3 approval in the previous 24 months)
  planYears : Nat                -- 2 h)

/-- Source: Portaria 303-A/2024 [decreto] art. 5 n.º 2 e) (vigor 2026-09-09). Pedido único aid only in the two years
before the application year `Y`. -/
def pedidoUnicoOk (years : List Nat) (Y : Nat) : Bool := years.all (fun y => decide (y < Y ∧ Y ≤ y + 2))

/-- Source: Portaria 303-A/2024 [decreto] art. 5 n.º 2 f) (vigor 2026-09-09). Not registered with the AT with
agricultural activity, unless the registration happened in one of the two years before the application year. -/
def atRegistrationOk (r : Option Nat) (Y : Nat) : Bool :=
  match r with
  | none => true
  | some r => decide (r < Y ∧ Y ≤ r + 2)

/-- Source: Portaria 303-A/2024 [decreto] art. 5 n.ºs 1, 2, 9 (vigor 2026-09-09). All eligibility conditions of the
beneficiary (application year `Y`); for companies n.º 3 applies 2 b), d), e), f) to each sócio-gerente (pass the
conjunction over gerentes in those fields). -/
def candidateEligible (c : Candidate) (Y : Nat) : Bool :=
  (!c.isCompany || c.legallyConstituted) && c.taxSSRegular && c.activityConditions && c.reposicoesRegular &&
  (!c.rcbeSubject || c.rcbeUpToDate) && !c.euFundsCrime && c.holderAndSIP && c.adequateTraining &&
  pedidoUnicoOk c.pedidoUnicoYears Y && atRegistrationOk c.atRegistrationYear Y &&
  (c.vitiApproval24m || (!c.previousInvestmentAid && !c.previousInstallationPrize)) &&
  decide (c.planYears = 5)

theorem registered_in_application_year_excluded (Y : Nat) (hY : 3 ≤ Y) :
    atRegistrationOk (some Y) Y = false ∧ atRegistrationOk (some (Y - 1)) Y = true ∧
    atRegistrationOk (some (Y - 2)) Y = true ∧ atRegistrationOk (some (Y - 3)) Y = false := by
  simp only [atRegistrationOk]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp <;> omega

/-- Procedural stages, in order. -/
inductive Stage
  | submission | decision | acceptance | firstPayment | lastPayment
  deriving DecidableEq, Repr

def Stage.rank : Stage → Nat
  | .submission => 0 | .decision => 1 | .acceptance => 2 | .firstPayment => 3 | .lastPayment => 4

/-- The conditions of art. 5 n.ºs 1 and 2. -/
inductive Cond
  | n1a | n1b | n1c | n1d | n2a | n2b | n2c | n2d | n2e | n2f | n2g | n2h
  deriving DecidableEq, Repr

/-- Source: Portaria 303-A/2024 [decreto] art. 5 n.ºs 4, 5, 6, 8 (vigor 2026-09-09). Latest stage at which each
condition must be met; `noActivity` = the candidate has not carried out any agricultural activity (n.º 8). `none`:
no moment is set. -/
def checkStage (noActivity : Bool) : Cond → Option Stage
  | .n1a | .n1c | .n1d | .n2b | .n2e | .n2f | .n2g => some .submission
  | .n1b => some .firstPayment
  | .n2a => some (if noActivity then .acceptance else .decision)
  | .n2c => if noActivity then some .acceptance else none
  | .n2d => some .lastPayment
  | .n2h => none

/-- n.º 8 never brings a check forward. -/
theorem noActivity_never_earlier (k : Cond) (s t : Stage)
    (h1 : checkStage false k = some s) (h2 : checkStage true k = some t) : s.rank ≤ t.rank := by
  cases k <;> simp [checkStage] at h1 h2 <;> subst h1 <;> subst h2 <;> decide

/-! ## Art. 6 — adequate training -/

structure Qualification where
  level : Nat
  area621to623 : Bool  -- CNQ areas 621, 622, 623
  higherAgri : Bool    -- higher-education area agricultural, forest or animal

/-- Source: Portaria 303-A/2024 [decreto] art. 6 n.º 1 a)–d) (vigor 1900-01-01). Adequate training held. -/
def qualifies (q : Qualification) : Bool :=
  (decide (q.level = 2 ∨ q.level = 4 ∨ q.level = 5) && q.area621to623) ||
  (decide (q.level = 6 ∨ q.level = 7 ∨ q.level = 8) && q.higherAgri)

def adequateTraining (qs : List Qualification) (proder pdr2020 technicalCourse : Bool) : Bool :=
  qs.any qualifies || proder || pdr2020 || technicalCourse

/-- Source: Portaria 303-A/2024 [decreto] art. 6 n.ºs 2–3 (vigor 1900-01-01). Supplementary training: UFCD 11026
(50 h) and ≥ 100 h of formação-ação / modular / CTeSP units, started within 12 months of the termo de aceitação. -/
def supplementaryTraining (ufcd11026 : Bool) (otherHours : Nat) (termo start : Date) : Bool :=
  ufcd11026 && decide (100 ≤ otherHours) && decide (start ≤ addMonths termo 12)

theorem training_level_gap :
    qualifies ⟨2, true, false⟩ = true ∧ qualifies ⟨3, true, false⟩ = false := by decide

/-! ## Art. 8 — business plan -/

/-- Source: Portaria 303-A/2024 [decreto] art. 8 n.ºs 1, 2 b), d) (vigor 1900-01-01). Five-year plan; VPP ≥ 11 480 €
per young farmer and ≤ 1 500 000 € per beneficiary; investment ≥ 25 000 € per young farmer (`n` farmers). -/
def planOk (years n : Nat) (vpp investment : Cents) : Bool :=
  decide (years = 5) && decide (1148000 * (n : Int) ≤ vpp) && decide (vpp ≤ 150000000) &&
  decide (2500000 * (n : Int) ≤ investment)

/-- For every admissible number of farmers (≤ 3 by art. 4) the VPP window is non-empty. -/
theorem vpp_window_nonempty (n : Nat) (h : n ≤ 3) : planOk 5 n (1148000 * n) (2500000 * n) = true := by
  simp only [planOk, decide_true, Bool.true_and, Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨⟨Int.le_refl _, ?_⟩, Int.le_refl _⟩
  have : (n : Int) ≤ 3 := by omega
  show (1148000 : Int) * n ≤ 150000000
  omega

/-! ## Art. 9 — amount of the prize -/

/-- Source: Portaria 303-A/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Base 25 000 €. -/
def basePrize : Cents := 2500000
/-- Source: Portaria 303-A/2024 [decreto] art. 9 n.º 2 a) (vigor 1900-01-01). +25 000 € in exclusivity. -/
def exclBonus : Cents := 2500000
/-- Source: Portaria 303-A/2024 [decreto] art. 9 n.º 2 b) (vigor 1900-01-01). +5 000 € in vulnerable territories. -/
def locBonus : Cents := 500000

/-- Source: Portaria 303-A/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Prize of one young farmer. -/
def prizeOne (excl vuln : Bool) : Cents :=
  basePrize + (if excl then exclBonus else 0) + (if vuln then locBonus else 0)

/-- Source: Portaria 303-A/2024 [decreto] art. 9 n.º 4 (vigor 1900-01-01). For a company the prize is per
sócio-gerente (`excls`: exclusivity of each). -/
def prizeCompany (excls : List Bool) (vuln : Bool) : Cents :=
  (excls.map (fun e => prizeOne e vuln)).foldr (· + ·) 0

/-- Source: Portaria 303-A/2024 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Prize + C.2.2.2 support ≤ 120 % of the
approved eligible investment. -/
def capOk (prize support eligibleInv : Cents) : Bool := decide (100 * (prize + support) ≤ 120 * eligibleInv)

theorem prizeOne_le (e v : Bool) : prizeOne e v ≤ 5500000 := by
  cases e <;> cases v <;> decide

theorem prizeCompany_le (excls : List Bool) (v : Bool) :
    prizeCompany excls v ≤ 5500000 * excls.length := by
  induction excls with
  | nil => simp [prizeCompany]
  | cons e es ih =>
    have := prizeOne_le e v
    simp only [prizeCompany, List.map_cons, List.foldr_cons, List.length_cons] at *
    unfold Cents at *; push_cast; omega

/-- With art. 4 the prize of a company is at most 165 000 €. -/
theorem company_prize_le (q a : Bool) (gs : List Gerente) (excls : List Bool) (v : Bool)
    (h : (Applicant.company q a gs).eligible = true) (hcap : sumShares gs ≤ 100000)
    (hl : excls.length = gs.length) : prizeCompany excls v ≤ 16500000 := by
  have := company_at_most_three_gerentes q a gs h hcap
  have := prizeCompany_le excls v
  unfold Cents at *
  have h3 : (5500000 : Int) * (excls.length : Int) ≤ 5500000 * 3 := by
    apply Int.mul_le_mul_of_nonneg_left _ (by decide); omega
  omega

/-- FINDING (depends on the reading): the minimum investment accepted (25 000 €, art. 8 n.º 2 d), 9
n.º 3) caps prize + support at 30 000 €, below the "montante fixo" of 55 000 €, even with no C.2.2.2
support. It is a conflict only if that amount is guaranteed, and not just the form of the support.
-/
theorem fixed_prize_exceeds_cap :
    planOk 5 1 1148000 2500000 = true ∧ capOk (prizeOne true true) 0 2500000 = false ∧
    capOk (prizeOne false false) 0 2500000 = true := by decide

/-- The full prize alone fits the cap iff the approved eligible investment is ≥ 45 833,34 €. -/
theorem full_prize_needs (e : Int) : capOk (prizeOne true true) 0 e = true ↔ 4583334 ≤ e := by
  unfold Cents at *
  simp only [capOk, prizeOne, basePrize, exclBonus, locBonus, decide_eq_true_eq]
  simp only [if_true]
  show (100 : Int) * (2500000 + 2500000 + 500000 + 0) ≤ 120 * e ↔ 4583334 ≤ e
  omega

/-! ## Art. 10 — payment of the prize -/

/-- Source: Portaria 303-A/2024 [decreto] art. 10 a), b) (vigor 1900-01-01). Reading A: 80 % of the base + location
bonus after the termo de aceitação; 20 % of the base + exclusivity bonus after the plan is verified. -/
def tranchesA (excl vuln : Bool) : Cents × Cents :=
  (basePrize * 80 / 100 + (if vuln then locBonus else 0), basePrize * 20 / 100 + (if excl then exclBonus else 0))

/-- Reading B: the percentages apply to base + bonus. -/
def tranchesB (excl vuln : Bool) : Cents × Cents :=
  ((basePrize + (if vuln then locBonus else 0)) * 80 / 100,
   (basePrize + (if excl then exclBonus else 0)) * 20 / 100)

theorem tranchesA_sum (e v : Bool) : (tranchesA e v).1 + (tranchesA e v).2 = prizeOne e v := by
  cases e <;> cases v <;> decide

theorem tranchesB_short (e v : Bool) :
    ((tranchesB e v).1 + (tranchesB e v).2 = prizeOne e v) ↔ (e = false ∧ v = false) := by
  cases e <;> cases v <;> decide

/-! ## Art. 12 — eligibility of operations -/

structure Operation where
  totalInvestment : Cents
  physicalExec : Rate
  financialExec : Rate
  environmental : Bool
  valViable : Bool          -- 1 c)
  coherent : Bool           -- 1 d)
  legalCompliance : Bool    -- 1 e)
  doubleFunding : Bool      -- 1 f) (pending / approved elsewhere, no withdrawal)
  irrigation : Bool         -- n.º 3
  basinPlan : Bool
  meters : Bool
  irrigationImprovement : Bool  -- n.º 4
  potentialSaving : Rate
  badWaterBody : Bool       -- n.º 5
  effectiveReduction : Rate
  n6Exempt : Bool           -- n.º 6 (energy efficiency only / reservoir / reuse without incidence)

/-- Source: Portaria 303-A/2024 [decreto] art. 12 n.ºs 1–6 (vigor 2026-09-09). Eligibility of a C.2.2.2 operation. -/
def operationEligible (o : Operation) : Bool :=
  decide (2500000 ≤ o.totalInvestment) && notConcluded o.physicalExec o.financialExec &&
  (o.environmental || o.valViable) && o.coherent && o.legalCompliance && !o.doubleFunding &&
  (!o.irrigation || (o.basinPlan && o.meters)) &&
  (o.n6Exempt || !o.irrigationImprovement || decide (7500 ≤ o.potentialSaving)) &&
  (o.n6Exempt || !o.badWaterBody || decide (5000 ≤ o.effectiveReduction))

/-! ## Art. 13 — temporal eligibility -/

/-- Source: Portaria 303-A/2024 [decreto] art. 13 n.º 2 (vigor 2026-09-09). The aviso's start of temporal
eligibility may not precede 1 January 2023; an expense is eligible from then, while the operation is not concluded. -/
def temporallyEligible (avisoStart expense : Date) (physical financial : Rate) : Bool :=
  decide ((⟨2023, 1, 1⟩ : Date) ≤ avisoStart) && decide (avisoStart ≤ expense) && notConcluded physical financial

/-- Source: Portaria 303-A/2024 [decreto] art. 13 n.º 3 (vigor 2026-09-09). Pre-application expenses must be in the
first payment request, within 60 days of signing the termo (day numbers). Continuous reading. -/
def firstRequestDeadlineCont (termo : Nat) : Nat := termo + 60
/-- Working-day reading of the same 60 days. -/
def firstRequestDeadlineWork (C : Cal) (termo : Nat) : Nat := addC C.biz termo 60

theorem deadline60_readings (C : Cal) (t : Nat) : firstRequestDeadlineCont t ≤ firstRequestDeadlineWork C t :=
  addC_ge _ _ _

/-! ## Art. 16 — analysis and decision -/

/-- Source: Portaria 303-A/2024 [decreto] art. 16 n.ºs 3, 6 (vigor 1900-01-01). From the closing date of
applications: opinion within 45 working days, decision within 60, communication within 5 working days of the
decision. -/
def opinionDeadline (C : Cal) (close : Nat) : Nat := addC C.biz close 45
def decisionDeadline (C : Cal) (close : Nat) : Nat := addC C.biz close 60
def communicationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 5

/-- Source: Portaria 303-A/2024 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Missing documents or no reply is a
ground for non-approval. -/
def nonApprovalGround (requested answered : Bool) : Bool := requested && !answered

theorem opinion_before_decision (C : Cal) (c : Nat) : opinionDeadline C c < decisionDeadline C c :=
  addC_strict _ _ (by decide)

/-- A timely decision is communicated at the latest 65 working days after the closing date. -/
theorem communication_by_65 (C : Cal) (c d : Nat) (h : d ≤ decisionDeadline C c) :
    communicationDeadline C d ≤ addC C.biz c 65 := by
  unfold communicationDeadline decisionDeadline at *
  rw [show 65 = 60 + 5 from rfl, addC_add]
  exact addC_mono_s _ h 5

/-! ## Art. 17 — termo de aceitação -/

/-- Source: Portaria 303-A/2024 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The approval lapses if the termo is not
submitted within 30 working days of the notification, unless a justified reason not attributable to the
beneficiary is accepted by the managing authority. -/
def approvalLapses (C : Cal) (notification submitted : Nat) (justifiedAccepted : Bool) : Bool :=
  decide (addC C.biz notification 30 < submitted) && !justifiedAccepted

/-! ## Art. 18 — obligations -/

/-- Source: Portaria 303-A/2024 [decreto] art. 18 n.º 2 c), d), f) and n.º 3 d), f) (vigor 2026-09-09). End of the
five-year holding periods, counted from the liquidation of the last payment. -/
def fiveYearEnd (lastPayment : Date) : Date := addMonths lastPayment 60

/-- Source: Portaria 303-A/2024 [decreto] art. 18 n.º 2 e), n.º 5 (vigor 2026-09-09). Exclusivity, when chosen,
starts within 12 months of the termo de aceitação (checked at the last payment request). -/
def exclusivityStartOk (chosen : Bool) (termo start : Date) : Bool :=
  !chosen || decide (start ≤ addMonths termo 12)

/-- Source: Portaria 303-A/2024 [decreto] art. 18 n.º 3 e), n.ºs 6–8 (vigor 2026-09-09). No interruption longer than
90 consecutive days, shown by payment requests (advances excluded) — gaps between consecutive request days ≤ 90,
unless an extension was authorised. -/
def noLongInterruption : List Nat → Bool
  | a :: b :: rest => decide (b ≤ a + 90) && noLongInterruption (b :: rest)
  | _ => true

/-- Source: Portaria 303-A/2024 [decreto] art. 18 n.ºs 7, 9, 10 (vigor 2026-09-09). Grounds for revoking the
approval: breach of 3 a) or 3 e) without extension, late last payment request (art. 21 n.º 8) without extension,
breach of the art. 19 execution periods. -/
def revocationGround (startShown noInterruption extended lastRequestLate lastExtended execLate : Bool) : Bool :=
  (!extended && (!startShown || !noInterruption)) || (lastRequestLate && !lastExtended) || execLate

/-! ## Art. 19 — execution periods -/

/-- Source: Portaria 303-A/2024 [decreto] art. 19 n.ºs 1–2 (vigor 1900-01-01). Start within 6 months and conclude
within 24 months of the termo de aceitação, unless extended. -/
def executionOnTime (termo start finish : Date) (extended : Bool) : Bool :=
  extended || (decide (start ≤ addMonths termo 6) && decide (finish ≤ addMonths termo 24))

/-! ## Art. 21 — payment requests -/

/-- Source: Portaria 303-A/2024 [decreto] art. 21 n.º 4 (vigor 2026-09-09). Advance ≤ 50 % of the approved public
expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (approvedPublic advance guarantee : Cents) : Bool :=
  decide (2 * advance ≤ approvedPublic) && decide (advance ≤ guarantee)

/-- Source: Portaria 303-A/2024 [decreto] art. 21 n.ºs 6, 10 (vigor 2026-09-09). Each request ≥ 10 % of the approved
public expenditure, except for projects approved exclusively with unit costs. -/
def requestAmountOk (unitCostsOnly : Bool) (approvedPublic request : Cents) : Bool :=
  unitCostsOnly || decide (approvedPublic ≤ 10 * request)

/-- Source: Portaria 303-A/2024 [decreto] art. 21 n.ºs 7–9, 14 (vigor 2026-09-09). Intermediate request within 90
consecutive days of the previous liquidation (not for unit-cost projects); last request within 90 days of
conclusion (unless IFAP extends) and, in the closure year, at least six months before the closure date. -/
def intermediateOnTime (unitCostsOnly : Bool) (prevLiquidation request : Nat) : Bool :=
  unitCostsOnly || decide (request ≤ prevLiquidation + 90)

def lastRequestOnTime (conclusion request : Nat) (extended : Bool) (closure : Option Date) (requestDate : Date) :
    Bool :=
  (extended || decide (request ≤ conclusion + 90)) &&
  (match closure with
   | none => true
   | some c => decide (addMonths requestDate 6 ≤ c))

def sumC : List Cents → Cents
  | [] => 0
  | x :: xs => x + sumC xs

def allAmountsOk (P : Cents) : List Cents → Bool
  | [] => true
  | x :: xs => requestAmountOk false P x && allAmountsOk P xs

theorem sumC_ge (P : Cents) (xs : List Cents) (h : allAmountsOk P xs = true) : P * xs.length ≤ 10 * sumC xs := by
  induction xs with
  | nil => simp [sumC]
  | cons x xs ih =>
    simp only [allAmountsOk, requestAmountOk, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [sumC, List.length_cons]; unfold Cents at *; push_cast
    rw [Int.mul_add]; omega

/-- With each request ≥ 10 % and the total not above the approved amount, there are at most 10 requests. -/
theorem at_most_ten_requests (P : Cents) (hP : 0 < P) (xs : List Cents) (h : allAmountsOk P xs = true)
    (htot : sumC xs ≤ P) : xs.length ≤ 10 := by
  have h1 := sumC_ge P xs h
  unfold Cents at *
  have h2 : P * (xs.length : Int) ≤ P * 10 := by omega
  have := Int.le_of_mul_le_mul_left h2 hP
  omega

/-! ## Art. 22 — analysis of payment requests -/

/-- Source: Portaria 303-A/2024 [decreto] art. 22 n.ºs 1–2 (vigor 1900-01-01). Opinion within 45 working days of the
submission of the payment request; missing elements are a ground for non-approval of the request. -/
def paymentOpinionDeadline (C : Cal) (submission : Nat) : Nat := addC C.biz submission 45

/-! ## Art. 25 — reductions -/

/-- Source: Portaria 303-A/2024 [decreto] art. 25 n.ºs 3–4 (vigor 1900-01-01). Declared `d` vs validated `v` support:
if the difference exceeds 10 % (of the validated amount, reading V), the validated amount is paid less the
difference; the total reduction never exceeds the whole support (floor at 0). -/
def payableV (d v : Int) : Int :=
  if 10 * (d - v) > v then (if 2 * v < d then 0 else v - (d - v)) else v

/-- Reading D: threshold of 10 % of the declared amount. -/
def payableD (d v : Int) : Int :=
  if 10 * (d - v) > d then (if 2 * v < d then 0 else v - (d - v)) else v

theorem threshold_readings_differ : payableV 10500 10000 = 10000 ∧ payableV 11050 10000 = 8950 ∧
    payableD 11050 10000 = 10000 := by decide

/-- Cliff: one cent more declared above the threshold costs about 10 % of the support. -/
theorem reduction_cliff : payableV 110000 100000 = 100000 ∧ payableV 110001 100000 = 89999 := by decide

theorem reduction_zero_at_double (v d : Int) (hv : 0 < v) (h : 2 * v ≤ d) : payableV d v = 0 := by
  unfold payableV
  split <;> (try split) <;> omega

theorem payableV_bounds (d v : Int) (hv : 0 ≤ v) : 0 ≤ payableV d v ∧ payableV d v ≤ v := by
  unfold payableV; split <;> (try split) <;> omega

end Law.Acts.Portaria_303_A_2024.P007
