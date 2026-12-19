import Law.Common

/-!
# Lei 4/85 (pay of holders of political office), batch 007

## Articles formalized
art. 2 (monthly salary, two extraordinary salaries in June and November, split among successive holders),
7 (President of the Assembly), 9 (Prime Minister), 11 (Deputy Prime Ministers), 12 (ministers), 13 (secretaries of
State), 14 (under-secretaries of State), 16 (deputies and their representation allowances), 21 (Representatives of
the Republic in the autonomous regions), 29 (incapacity allowance).

## Modelling choices and readings
* The President of the Republic's salary (not in this batch) is the parameter `pr` (cents). Every salary is a
  percentage of it, and every representation allowance a percentage of the office's own salary ("do respectivo
  vencimento"). Rates are milli-percent (`Law.Rate`). To keep amounts exact, salaries and allowances are both
  expressed in units of 10⁻¹⁰ cent (`salaryE10`, `representationE10`); the statute says nothing about rounding.
* Art. 2 n.º 3: "repartido por eles, proporcionalmente ao tempo em que exerceram funções, não se considerando
  períodos inferiores a 15 dias" is read as: a holder whose period is under 15 days counts 0 days, and each holder
  gets `salary * counted_i / Σ counted`. The shares are kept as exact numerators over the common denominator
  `Σ counted` (`splitShareNumer`, `splitDenominator`). If every period is under 15 days the denominator is 0 and
  nobody is paid; the text does not address this.
* Art. 16: each deputy is given one role (the text does not say how roles combine). The n.º 6 condition
  ("desde que declarem no registo de interesses que não exercem regularmente qualquer actividade económica...") is
  the input `declaredNoRegularActivity`; it applies only to deputies with no role in n.os 2 to 5.
* Art. 16 n.º 4: "um mínimo de vinte deputados ... idêntico abono por cada vice-presidente correspondente a mais
  de vinte deputados ou fracção superior a dez" is read as: a group of `n ≥ 20` deputies has
  `1 + (n-20)/20 + [ (n-20) mod 20 > 10 ]` vice-presidents entitled to the 15 % allowance (see
  `groupVicePresidentAllowances`). Unlike the other numbers, n.º 4 does not say "mensal"; it is modelled with the
  same monthly amount.
* Art. 29: "desde que o incapacitado não aufira ... vencimento ou subsídio superiores àquela subvenção" is an
  all-or-nothing condition: other income equal to the subvention keeps the right, any amount above it removes it
  (`incapacity_cliff`). The "funções referidas no artigo 1.º" and the causal/temporal link are inputs. The text says
  "nos termos deste decreto" although the act is a Lei; a drafting slip with no effect.
* Art. 12 n.º 3 is revoked; nothing to encode.

## Theorems
`salary_ordering` (strict salary hierarchy, ministers equal to Representatives of the Republic),
`total_ordering` (salary plus representation keeps the same strict order), `par_total_exceeds_pr_salary`,
`extraordinary_two_months`, `split_short_period_gets_nothing`, `split_exhausts_salary`,
`gvp_below_twenty`, `gvp_thirty_one_equals_forty`, `gvp_monotone_step`, `ordinary_deputy_activity_bars_allowance`,
`incapacity_cliff`.

## Findings
None.

## Left out
The PR salary itself and art. 1 (scope) are outside the batch; art. 2 n.º 1 only lists the kinds of payment.
-/

namespace Law.Acts.Lei_4_1985.P007

open Law

/-! ## Offices and salary rates -/

/-- The political offices whose pay is set in this batch. -/
inductive Office
  | presidentAssembly
  | primeMinister
  | deputyPrimeMinister
  | minister
  | secretaryOfState
  | underSecretaryOfState
  | deputy
  | representativeRepublic
  deriving DecidableEq, Repr

/-- Source: Lei 4/1985 [corpo] art. 7 n.º 1 (vigor 1900-01-01). President of the Assembly: 80 % of the PR salary.
Source: Lei 4/1985 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Prime Minister: 75 % of the PR salary.
Source: Lei 4/1985 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Deputy Prime Ministers: 70 % of the PR salary.
Source: Lei 4/1985 [corpo] art. 12 n.º 1 (vigor 1988-10-18). Ministers: 65 % of the PR salary.
Source: Lei 4/1985 [corpo] art. 13 n.º 1 (vigor 1988-10-18). Secretaries of State: 60 % of the PR salary.
Source: Lei 4/1985 [corpo] art. 14 n.º 1 (vigor 1985-06-28). Under-secretaries of State: 55 % of the PR salary.
Source: Lei 4/1985 [corpo] art. 16 n.º 1 (vigor 2001-02-24). Deputies: 50 % of the PR salary.
Source: Lei 4/1985 [corpo] art. 21 n.º 1 (vigor 2005-10-15). Representatives of the Republic: 65 % of the PR salary. -/
def salaryRate : Office → Rate
  | .presidentAssembly => 80000
  | .primeMinister => 75000
  | .deputyPrimeMinister => 70000
  | .minister => 65000
  | .secretaryOfState => 60000
  | .underSecretaryOfState => 55000
  | .deputy => 50000
  | .representativeRepublic => 65000

/-- Monthly salary of an office, exact, in units of 10⁻¹⁰ cent, given the PR salary `pr` in cents. -/
def salaryE10 (o : Office) (pr : Cents) : Int := scaled pr (salaryRate o) * 100000

/-! ## Representation allowances -/

/-- Role of a deputy for art. 16 n.os 2 to 6. -/
inductive DeputyRole
  | vicePresidentAssemblyOrBoard      -- n.º 2: Vice-Presidents of the AR, members of the Conselho de Administração
  | groupPresidentOrMesaSecretary     -- n.º 3
  | groupVicePresidentEntitled        -- n.º 4 (within the number allowed by group size)
  | committeePresidentOrViceSecretary -- n.º 5
  | ordinary                          -- n.º 6
  deriving DecidableEq, Repr

/-- Source: Lei 4/1985 [corpo] art. 16 n.º 2 (vigor 2001-02-24). Vice-Presidents of the AR and board members: 25 %.
Source: Lei 4/1985 [corpo] art. 16 n.º 3 (vigor 2001-02-24). Group presidents and Mesa secretaries: 20 %.
Source: Lei 4/1985 [corpo] art. 16 n.º 4 (vigor 2001-02-24). Entitled vice-presidents of groups: 15 %.
Source: Lei 4/1985 [corpo] art. 16 n.º 5 (vigor 2001-02-24). Presidents of permanent committees, vice-secretaries: 15 %.
Source: Lei 4/1985 [corpo] art. 16 n.º 6 (vigor 2001-02-24). Other deputies: 10 %, only if they declared in the register of interests that they do not regularly exercise an economic, paid or liberal activity. -/
def deputyRepresentationRate (role : DeputyRole) (declaredNoRegularActivity : Bool) : Rate :=
  match role with
  | .vicePresidentAssemblyOrBoard => 25000
  | .groupPresidentOrMesaSecretary => 20000
  | .groupVicePresidentEntitled => 15000
  | .committeePresidentOrViceSecretary => 15000
  | .ordinary => if declaredNoRegularActivity then 10000 else 0

/-- Source: Lei 4/1985 [corpo] art. 7 n.º 2 (vigor 1900-01-01). President of the Assembly: 40 % of own salary.
Source: Lei 4/1985 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Prime Minister: 40 % of own salary.
Source: Lei 4/1985 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Deputy Prime Ministers: 40 % of own salary.
Source: Lei 4/1985 [corpo] art. 12 n.º 2 (vigor 1988-10-18). Ministers: 40 % of own salary.
Source: Lei 4/1985 [corpo] art. 13 n.º 2 (vigor 1988-10-18). Secretaries of State: 35 % of own salary.
Source: Lei 4/1985 [corpo] art. 14 n.º 2 (vigor 1985-06-28). Under-secretaries of State: 25 % of own salary.
Source: Lei 4/1985 [corpo] art. 21 n.º 2 (vigor 2005-10-15). Representatives of the Republic: 40 % of own salary.
Deputies: by role, art. 16 n.os 2 to 6. -/
def representationRate (o : Office) (role : DeputyRole) (declaredNoRegularActivity : Bool) : Rate :=
  match o with
  | .presidentAssembly => 40000
  | .primeMinister => 40000
  | .deputyPrimeMinister => 40000
  | .minister => 40000
  | .secretaryOfState => 35000
  | .underSecretaryOfState => 25000
  | .representativeRepublic => 40000
  | .deputy => deputyRepresentationRate role declaredNoRegularActivity

/-- Monthly representation allowance, exact, in units of 10⁻¹⁰ cent (rate applied to the office's own salary). -/
def representationE10 (o : Office) (role : DeputyRole) (decl : Bool) (pr : Cents) : Int :=
  scaled pr (salaryRate o) * representationRate o role decl

/-- Monthly salary plus representation allowance, in units of 10⁻¹⁰ cent. -/
def monthlyTotalE10 (o : Office) (role : DeputyRole) (decl : Bool) (pr : Cents) : Int :=
  salaryE10 o pr + representationE10 o role decl pr

/-- Source: Lei 4/1985 [corpo] art. 16 n.º 4 (vigor 2001-02-24). Number of vice-presidents of a parliamentary group of `n` deputies entitled to the 15 % allowance: none below 20; one at 20, plus one per further 20 deputies or fraction above 10. -/
def groupVicePresidentAllowances (n : Nat) : Nat :=
  if n < 20 then 0
  else 1 + (n - 20) / 20 + (if (n - 20) % 20 > 10 then 1 else 0)

/-! ## Art. 2: extraordinary salaries and their split -/

/-- Source: Lei 4/1985 [corpo] art. 2 n.º 2 (vigor 1900-01-01). An extraordinary salary equal to the monthly salary is due in June and in November. Returns the extraordinary amount due in month `m` (1..12). -/
def extraordinarySalary (monthly : Cents) (m : Nat) : Cents :=
  if m = 6 ∨ m = 11 then monthly else 0

/-- Source: Lei 4/1985 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Days of service counted for the split: periods under 15 days are not considered. -/
def countedDays (d : Nat) : Nat := if d < 15 then 0 else d

/-- Source: Lei 4/1985 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Common denominator of the split among the holders of the year (sum of counted days). -/
def splitDenominator (periods : List Nat) : Nat := (periods.map countedDays).sum

/-- Source: Lei 4/1985 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Numerator of a holder's share of the extraordinary salary `s`: the share is `s * countedDays d / splitDenominator`. -/
def splitShareNumer (s : Cents) (d : Nat) : Int := s * (countedDays d : Int)

/-! ## Art. 29: incapacity allowance -/

/-- Source: Lei 4/1985 [corpo] art. 29 (vigor 1987-07-01). Monthly incapacity allowance (exact, units of 10⁻⁵ cent): 50 % of the salary of the office, while the incapacity lasts, if the incapacity arose during or because of the functions and the person does not receive, as holder or former holder, a salary or subsidy higher than that allowance (`otherIncome` in the same units). -/
def incapacityAllowance (officeSalary : Cents) (incapacitated duringOrBecauseOfFunctions : Bool)
    (otherIncome : Int) : Int :=
  let a := scaled officeSalary 50000
  if incapacitated && duringOrBecauseOfFunctions && decide (otherIncome ≤ a) then a else 0

/-! ## Theorems -/

/-- Strict salary hierarchy (for a positive PR salary); ministers and Representatives of the Republic are paid the same. -/
theorem salary_ordering (pr : Int) (h : 0 < pr) :
    salaryE10 .presidentAssembly pr > salaryE10 .primeMinister pr ∧
    salaryE10 .primeMinister pr > salaryE10 .deputyPrimeMinister pr ∧
    salaryE10 .deputyPrimeMinister pr > salaryE10 .minister pr ∧
    salaryE10 .minister pr = salaryE10 .representativeRepublic pr ∧
    salaryE10 .minister pr > salaryE10 .secretaryOfState pr ∧
    salaryE10 .secretaryOfState pr > salaryE10 .underSecretaryOfState pr ∧
    salaryE10 .underSecretaryOfState pr > salaryE10 .deputy pr := by
  simp only [salaryE10, scaled, salaryRate]
  and_intros
  all_goals first | trivial | omega

/-- Salary plus representation keeps the strict order, even against the best-paid deputy role
(PAR 112 %, PM 105 %, VPM 98 %, minister 91 %, SE 81 %, SubSE 68,75 %, deputy at most 62,5 % of the PR salary). -/
theorem total_ordering (pr : Int) (h : 0 < pr) (r : DeputyRole) (b : Bool) :
    monthlyTotalE10 .presidentAssembly r b pr > monthlyTotalE10 .primeMinister r b pr ∧
    monthlyTotalE10 .primeMinister r b pr > monthlyTotalE10 .deputyPrimeMinister r b pr ∧
    monthlyTotalE10 .deputyPrimeMinister r b pr > monthlyTotalE10 .minister r b pr ∧
    monthlyTotalE10 .minister r b pr > monthlyTotalE10 .secretaryOfState r b pr ∧
    monthlyTotalE10 .secretaryOfState r b pr > monthlyTotalE10 .underSecretaryOfState r b pr ∧
    monthlyTotalE10 .underSecretaryOfState r b pr > monthlyTotalE10 .deputy r b pr := by
  cases r <;> cases b <;>
    simp only [monthlyTotalE10, salaryE10, representationE10, scaled, salaryRate, representationRate,
      deputyRepresentationRate, ↓reduceIte, Bool.false_eq_true] <;> omega

/-- The President of the Assembly's salary plus representation (112 %) exceeds the PR's salary. -/
theorem par_total_exceeds_pr_salary (pr : Int) (h : 0 < pr) (r : DeputyRole) (b : Bool) :
    monthlyTotalE10 .presidentAssembly r b pr > pr * 100000 * 100000 := by
  simp only [monthlyTotalE10, salaryE10, representationE10, scaled, salaryRate, representationRate]
  unfold Cents at *
  omega

/-- Over a year, the extraordinary salaries amount to exactly two monthly salaries. -/
theorem extraordinary_two_months (s : Int) :
    ((List.range 12).map (fun i => extraordinarySalary s (i + 1))).sum = 2 * s := by
  simp [extraordinarySalary, List.range_succ]
  exact (Int.two_mul s).symm

/-- A holder who served under 15 days gets no share. -/
theorem split_short_period_gets_nothing (s : Cents) (d : Nat) (h : d < 15) : splitShareNumer s d = 0 := by
  simp [splitShareNumer, countedDays, h]

/-- The shares add up exactly to the whole extraordinary salary (sum of numerators = salary × denominator). -/
theorem split_exhausts_salary (s : Cents) (periods : List Nat) :
    (periods.map (splitShareNumer s)).sum = s * (splitDenominator periods : Int) := by
  induction periods with
  | nil => simp [splitDenominator]
  | cons d ds ih =>
    simp only [List.map_cons, List.sum_cons, splitDenominator] at *
    rw [ih, splitShareNumer]
    push_cast
    rw [Int.mul_add]

/-- Groups below twenty deputies get no vice-president allowance. -/
theorem gvp_below_twenty (n : Nat) (h : n < 20) : groupVicePresidentAllowances n = 0 := by
  simp [groupVicePresidentAllowances, h]

/-- The "fracção superior a dez" rule: a group of 31 already has as many entitled vice-presidents as one of 40,
while a group of 30 has one fewer. -/
theorem gvp_thirty_one_equals_forty :
    groupVicePresidentAllowances 30 = 1 ∧ groupVicePresidentAllowances 31 = 2 ∧
    groupVicePresidentAllowances 40 = 2 ∧ groupVicePresidentAllowances 51 = 3 := by decide

/-- One more deputy never reduces the number of entitled vice-presidents. -/
theorem gvp_monotone_step (n : Nat) :
    groupVicePresidentAllowances n ≤ groupVicePresidentAllowances (n + 1) := by
  unfold groupVicePresidentAllowances
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- An ordinary deputy who regularly exercises an economic activity gets no representation allowance, while any
deputy with a role in n.os 2 to 5 gets one regardless. -/
theorem ordinary_deputy_activity_bars_allowance (pr : Cents) :
    representationE10 .deputy .ordinary false pr = 0 ∧
    ∀ r, r ≠ DeputyRole.ordinary → ∀ b, deputyRepresentationRate r b ≥ 15000 := by
  refine ⟨by simp [representationE10, representationRate, deputyRepresentationRate], ?_⟩
  intro r hr b
  cases r <;> simp_all [deputyRepresentationRate]

/-- All-or-nothing: other income equal to the allowance keeps it (total = 2 × allowance); one unit more loses it
entirely. -/
theorem incapacity_cliff (sal : Int) :
    incapacityAllowance sal true true (scaled sal 50000) = scaled sal 50000 ∧
    incapacityAllowance sal true true (scaled sal 50000 + 1) = 0 := by
  simp [incapacityAllowance, scaled]
  omega

end Law.Acts.Lei_4_1985.P007
