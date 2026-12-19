import Law.Common

/-!
# Portaria n.º 26/2022 (medida Empreende XXI) — batch 007

Articles formalized (context `corpo`): 5, 6, 7, 8, 9, 10, 13, 14, 15, 16, 17, 18, 21, 23. Nothing triaged
(`results/triage/Portaria_26_2022_007.jsonl` is empty).

## Modelling choices and readings
* Money: cents; the IAS is a parameter (cents). Rates in milli-percent (`Law.Rate`). To keep percentages of
  percentages exact, art. 8 amounts are in units of 10⁻¹⁰ cent (`inv * rate * (100000 + majoração)`).
* Periods in "dias consecutivos" are `Date.addDays`; in "dias úteis" `addBusinessDays holiday` (Monday–Friday and not
  a holiday; holiday calendar is a parameter); the trigger day is not counted. Months/years: `addMonths`/`addYears`.
* Art. 6 n.º 1 d) "despesas que ultrapassem no seu conjunto o valor de 200 000" is read as a cap: the eligible
  investment is the sum of the non-excluded expenses (net of deductible VAT, n.º 3), capped at 200 000 €.
* Art. 8 n.º 2: the majorações are read as percentages **of the subsidy** (40 % of the investment), as alíneas c)
  and e) say expressly ("até ao limite de 15 % / 30 % do valor do subsídio não reembolsável"). Total majoração
  ≤ 100 %, so the subsidy is at most 80 % of the eligible investment (`subsidy_cap_le_80pct`). The alternative
  reading (percentage points of the investment, `subsidyCapAbs`) is also encoded for comparison.
* Art. 8 n.º 2 c) and e): a job may count under both alíneas (the text does not exclude it).
* Art. 8 n.º 7: "reembolsável no prazo de cinco anos e o seu início pode ser diferido até dois anos" is ambiguous on
  whether the deferral is inside the five years. Reading A (inside): 60 − deferral monthly instalments; reading B
  (added): 60 instalments. `installments_readings_differ` shows they coincide only without deferral (or after the
  n.º 9 conversion).
* Art. 9 n.º 3: part-time support is `15 IAS × hours / 40`, kept exact in units of 1/40 cent.
* Art. 17 n.º 2/3 "restituição proporcional" is read as proportional to the part of the two-year obligation period
  (from the acceptance signature, art. 5 n.º 4) still to run on the date of the fact, in days (floor division);
  for n.º 2 also scaled by the lost hours over 40 (art. 9 n.º 3). This is a reading.
* Art. 18 n.º 1 c): the 12 IAS follow-up is reduced in proportion to the effective months out of the 36 months of
  art. 12 n.º 1 b) ("nos três primeiros anos de atividade"); amounts in hundredths of a cent.
* Judgements ("viabilidade económico-financeira", "relevância fundamentada", "impedimento devidamente justificado e
  aceite", "sempre que se justifique", sector lists) are `Bool` inputs. The entry-into-force date of the portaria
  (art. 23) is a parameter.

## Notes (not findings)
* Art. 7 n.º 1: a) covers starts in the 180 days "imediatamente anteriores" to the application, b) starts "após" it;
  a start on the application day itself falls under neither when read literally (`same_day_start_uncovered`).
  Most likely a drafting slip (proof can be shown on the day); noted.
* Art. 8 n.º 6: under the relative reading the subsidy is never above 80 % < 85 %, so reducing the loan always
  suffices and the second step ("em seguida, o valor do subsídio") is unreachable
  (`subsidy_untouched_by_reduction`); under the percentage-point reading it is reachable
  (`absolute_reading_reduces_subsidy`). Without any majoração, 40 % + 45 % = 85 % exactly, so the cap binds only
  when there is a majoração and the loan is near its maximum (`caps_sum_exact_without_majoracao`,
  `cap_exceeded_with_majoracao`).
* Art. 16 makes the "concessão" depend on a guarantee due 60 business days after the end of the execution period,
  while art. 10 n.º 1 a) pays the 65 % advance 10 business days after the acceptance; the guarantee therefore
  operates after payment. Design choice, noted. The guarantee covers only "apoios ao investimento" (art. 8), not
  the art. 9 subsidy.
* Art. 5 n.º 6 waives for cooperatives only the capital majority; the voting majority of n.º 5 still applies
  (`cooperative_still_needs_votes`).
* Art. 17 n.º 5 refers to DL 13/2015 art. 22 (not read; not encoded).

## Findings
None.

## Left out
Art. 13 n.º 1 and art. 14 n.º 1/2 (competence, publication), art. 21 a)–e), g) (competence list), art. 23 n.º 2
(homologation), art. 18 n.º 2 (refers to the regulation).
-/

namespace Law.Acts.Portaria_26_2022.P007

open Law

/-! ## Calendar helpers -/

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- First business day strictly after `t` (searching the next 31 days). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Date :=
  ((List.range 31).map (fun k => t.addDays (k + 1))).find? (isBusinessDay holiday) |>.getD (t.addDays 31)

/-- The `n`-th business day after `t` (the day `t` itself not counted). -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay holiday (addBusinessDays holiday t n)

/-- Same day `n` months later, clamped to the last day of a shorter month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.m - 1 + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `n` years later, clamped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- An act done on `act` is on time for `deadline` (the deadline day counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-! ## Art. 5 — Requisitos dos projetos -/

/-- Legal form of the project (art. 5 n.º 1). -/
inductive Form
  | company        -- a) entidade privada com fins lucrativos
  | cooperative    -- b)
  | selfEmployed   -- c) trabalhador independente
  deriving DecidableEq, Repr

structure Project where
  form : Form
  viable : Bool                    -- n.º 2 b) viabilidade económico-financeira (judgement)
  buysExistingShares : Bool        -- n.º 2 c)
  promoterCapital : Nat            -- capital held by the destinatários promotores
  totalCapital : Nat
  promoterVotes : Nat              -- voting rights held by the destinatários promotores
  totalVotes : Nat

/-- Source: Portaria 26/2022 [corpo] art. 5 n.º 5 (vigor 2023-02-11). Other promoters may hold capital only if the
destinatários promotores hold the majority of capital and votes; n.º 6 lifts the capital majority for
cooperatives. -/
def majorityOk (p : Project) : Bool :=
  (p.form == .cooperative || decide (2 * p.promoterCapital > p.totalCapital)) &&
  decide (2 * p.promoterVotes > p.totalVotes)

/-- Source: Portaria 26/2022 [corpo] art. 5 n.º 1 a)–c), n.º 2 b)–c), n.º 5–6 (vigor 2023-02-11). Eligibility of
the project (form, viability, no purchase of existing share capital, promoter majority). -/
def projectEligible (p : Project) : Bool :=
  p.viable && !p.buysExistingShares && majorityOk p

/-- Source: Portaria 26/2022 [corpo] art. 5 n.º 3 (vigor 2023-02-11). Deadline to complete investment and job
creation: 12 months from the first disbursement, unless an impediment justified and accepted by the IEFP sets a
later date. -/
def executionDeadline (firstDisbursement : Date) (acceptedExtension : Option Date) : Date :=
  match acceptedExtension with
  | some d => d
  | none => addMonths firstDisbursement 12

/-- Source: Portaria 26/2022 [corpo] art. 5 n.º 4 (vigor 2023-02-11). End of the minimum two-year period of
keeping the activity and the promoters' jobs, from the signature of the acceptance term. -/
def maintenanceEnd (acceptanceSignature : Date) : Date := addYears acceptanceSignature 2

theorem cooperative_still_needs_votes (p : Project) (hc : p.form = .cooperative)
    (hv : ¬ 2 * p.promoterVotes > p.totalVotes) : majorityOk p = false := by
  simp [majorityOk, hc, hv]

/-! ## Art. 6 — Elegibilidade das despesas -/

structure Expense where
  cost : Cents                -- price at current prices, VAT included
  vat : Cents
  vatDeductible : Bool        -- n.º 3: the company is a VAT taxable person and can deduct it
  realEstate : Bool           -- n.º 1 a)
  construction : Bool         -- n.º 1 b)
  relevanceJustified : Bool   -- n.º 1 c)

/-- Source: Portaria 26/2022 [corpo] art. 6 n.º 3 (vigor 2023-02-11). Cost at current prices, VAT deducted when
the company can deduct it. -/
def netCost (e : Expense) : Cents := if e.vatDeductible then e.cost - e.vat else e.cost

/-- Source: Portaria 26/2022 [corpo] art. 6 n.º 1 a)–c) (vigor 2023-02-11). Expenses excluded by nature. -/
def excluded (e : Expense) : Bool := e.realEstate || e.construction || !e.relevanceJustified

/-- Source: Portaria 26/2022 [corpo] art. 6 n.º 1 d) (vigor 2023-02-11). Ceiling of 200 000,00 € on expenses as a
whole. -/
def investmentCeiling : Cents := 20000000

/-- Source: Portaria 26/2022 [corpo] art. 6 n.º 1, n.º 3 (vigor 2023-02-11). Eligible investment: non-excluded
expenses, net of deductible VAT, capped at 200 000 €. -/
def eligibleInvestment (es : List Expense) : Cents :=
  min ((es.filter (fun e => !excluded e)).map netCost |>.foldr (· + ·) 0) investmentCeiling

/-- Source: Portaria 26/2022 [corpo] art. 6 n.º 2 (vigor 2023-02-11). Maximum working capital the investment
support may finance: 50 % of the eligible investment, at most 10 IAS (units of 10⁻⁵ cent). -/
def workingCapitalCap (inv ias : Cents) : Int := min (inv * 50000) (10 * ias * 100000)

/-! ## Art. 8 — Apoio financeiro ao investimento -/

structure Majoracoes where
  underrepresentedSex : Bool   -- a) (with majority of capital and votes; sectors per n.º 3 list)
  innovative : Bool            -- b)
  jobsQual5to7 : Nat           -- c) open-ended contracts, QNQ level 5–7
  jobsQual8 : Nat              -- c) level 8
  interior : Bool              -- d)
  jobsUnemployed : Nat         -- e) open-ended contracts filled by registered unemployed

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 2 a)–e) (vigor 2023-02-11). Total majoração of the subsidy, in
milli-percent of the subsidy: 15 % + 15 % + (2,5 % / 5 % per job, ≤ 15 %) + 25 % + (2,5 % per job, ≤ 30 %). -/
def majTotal (m : Majoracoes) : Nat :=
  (if m.underrepresentedSex then 15000 else 0) + (if m.innovative then 15000 else 0) +
  min (2500 * m.jobsQual5to7 + 5000 * m.jobsQual8) 15000 + (if m.interior then 25000 else 0) +
  min (2500 * m.jobsUnemployed) 30000

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 3 (vigor 2023-02-11). A sector is under-represented when one sex
has less than 33,3 % (counts are inputs; the official list is published yearly). -/
def underrepresented (women men : Nat) : Bool :=
  decide (1000 * women < 333 * (women + men)) || decide (1000 * men < 333 * (women + men))

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 2 (vigor 2023-02-11). Subsidy ceiling: 40 % of the eligible
investment, increased by the majorações (relative reading), in units of 10⁻¹⁰ cent. -/
def subsidyCap (inv : Cents) (m : Majoracoes) : Int := inv * 40000 * (100000 + (majTotal m : Int))

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 2 (vigor 2023-02-11). Alternative reading: majorações as
percentage points of the investment (units of 10⁻¹⁰ cent). -/
def subsidyCapAbs (inv : Cents) (m : Majoracoes) : Int := inv * (40000 + (majTotal m : Int)) * 100000

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 4 (vigor 2023-02-11). Interest-free loan ceiling: 45 % of the
eligible investment (10⁻¹⁰ cent). -/
def loanCap (inv : Cents) : Int := inv * 45000 * 100000

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 1 (vigor 2023-02-11). Overall ceiling: 85 % of the eligible
investment (10⁻¹⁰ cent). -/
def totalCap (inv : Cents) : Int := inv * 85000 * 100000

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 5 (vigor 2023-02-11). At least 15 % of the eligible investment in
own capital; by art. 9 n.º 4 the art. 9 subsidy is not counted (`ownCapital` must exclude it). -/
def ownCapitalOk (inv ownCapital : Cents) : Bool := decide (ownCapital * 100000 ≥ inv * 15000)

/-- Source: Portaria 26/2022 [corpo] art. 9 n.º 4 (vigor 2023-02-11). The art. 9 subsidy is removed from the funds
counted as own capital for art. 8 n.º 5. -/
def ownCapitalExclArt9 (fundsIncludingArt9 art9Subsidy : Cents) : Cents := fundsIncludingArt9 - art9Subsidy

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 6 (vigor 2023-02-11). Reduction to respect the overall ceiling:
first the loan, then the subsidy. Returns (subsidy, loan). -/
def reduce (cap s l : Int) : Int × Int :=
  let excess := max 0 (s + l - cap)
  let cutL := min l excess
  (s - (excess - cutL), l - cutL)

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 1, 2, 4, 6 (vigor 2023-02-11). Support granted for a request of
subsidy `s` and loan `l` (10⁻¹⁰ cent): each clipped at its own ceiling, then reduced per n.º 6. -/
def support (inv : Cents) (m : Majoracoes) (s l : Int) : Int × Int :=
  reduce (totalCap inv) (min s (subsidyCap inv m)) (min l (loanCap inv))

theorem majTotal_le (m : Majoracoes) : majTotal m ≤ 100000 := by
  unfold majTotal
  cases m.underrepresentedSex <;> cases m.innovative <;> cases m.interior <;> simp <;> omega

/-- The subsidy never exceeds 80 % of the eligible investment (relative reading). -/
theorem subsidy_cap_le_80pct (inv : Int) (hinv : 0 ≤ inv) (m : Majoracoes) :
    subsidyCap inv m ≤ inv * 80000 * 100000 := by
  unfold subsidyCap
  have h1 : (100000 + (majTotal m : Int)) ≤ 200000 := by have := majTotal_le m; omega
  have h2 : 0 ≤ inv * 40000 := by omega
  have := Int.mul_le_mul_of_nonneg_left h1 h2
  omega

/-- Without any majoração, 40 % + 45 % = 85 %: the overall ceiling is never binding. -/
theorem caps_sum_exact_without_majoracao (inv : Int) (m : Majoracoes) (h0 : majTotal m = 0) :
    subsidyCap inv m + loanCap inv = totalCap inv := by
  have h0' : (majTotal m : Int) = 0 := by exact_mod_cast h0
  unfold subsidyCap loanCap totalCap; rw [h0']; omega

/-- With any majoração and positive investment, the two ceilings together exceed 85 %, so n.º 6 can apply. -/
theorem cap_exceeded_with_majoracao (inv : Int) (hinv : 0 < inv) (m : Majoracoes) (h : 0 < majTotal m) :
    subsidyCap inv m + loanCap inv > totalCap inv := by
  unfold subsidyCap loanCap totalCap
  have : 0 < inv * 40000 * (majTotal m : Int) :=
    Int.mul_pos (by omega) (by exact_mod_cast h)
  have e : inv * 40000 * (100000 + (majTotal m : Int)) =
      inv * 40000 * 100000 + inv * 40000 * (majTotal m : Int) := by
    rw [Int.mul_add]
  omega

/-- Under the relative reading the second step of n.º 6 (reducing the subsidy) is never reached. -/
theorem subsidy_untouched_by_reduction (inv : Int) (hinv : 0 ≤ inv) (m : Majoracoes) (s l : Int)
    (hl : 0 ≤ l) :
    (support inv m s l).1 = min s (subsidyCap inv m) := by
  have h80 := subsidy_cap_le_80pct inv hinv m
  unfold support reduce totalCap loanCap
  simp only
  generalize subsidyCap inv m = c at *
  omega

/-- Under the percentage-point reading the subsidy itself can exceed 85 % and is cut (n.º 6 second step). -/
theorem absolute_reading_reduces_subsidy :
    let m : Majoracoes := ⟨true, true, 6, 0, true, 12⟩
    (reduce (totalCap 100) (subsidyCapAbs 100 m) 0).1 < subsidyCapAbs 100 m := by
  decide

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 1 (vigor 2023-02-11), with art. 6 n.º 1 d). Since the eligible
investment is at most 200 000 €, the art. 8 support is at most 170 000 € (10⁻¹⁰ cent). -/
def maxArt8Support : Int := totalCap investmentCeiling

theorem support_le_170k (es : List Expense) :
    totalCap (eligibleInvestment es) ≤ 17000000 * 10000000000 := by
  unfold totalCap eligibleInvestment investmentCeiling
  omega

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 7 (vigor 2023-02-11). Maximum deferral of the loan repayment: two
years (24 months) from the concession; n.º 9 lets the promoter convert it into repayment (deferral 0). -/
def deferralOk (deferralMonths : Nat) : Bool := deferralMonths ≤ 24

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 7–8 (vigor 2023-02-11). Number of constant monthly instalments,
reading A (deferral inside the five years). -/
def installmentsA (deferralMonths : Nat) : Nat := 60 - deferralMonths

/-- Source: Portaria 26/2022 [corpo] art. 8 n.º 7–8 (vigor 2023-02-11). Number of constant monthly instalments,
reading B (five years of repayment after the deferral). -/
def installmentsB (_deferralMonths : Nat) : Nat := 60

theorem installments_readings_differ (d : Nat) (hd : deferralOk d = true) :
    installmentsA d = installmentsB d ↔ d = 0 := by
  simp [deferralOk, installmentsA, installmentsB] at *; omega

/-! ## Art. 7 — Requisitos da nova empresa -/

/-- Source: Portaria 26/2022 [corpo] art. 7 n.º 1 a) (vigor 2023-02-11). Activity started in the 180 days
immediately before the application (proof due with the application). -/
def startBeforeOk (start application : Date) : Bool :=
  decide (start.toDays < application.toDays ∧ application.toDays ≤ start.toDays + 180)

/-- Source: Portaria 26/2022 [corpo] art. 7 n.º 1 b) (vigor 2023-02-11). Activity started after the application;
proof due within 30 consecutive days of the notice of approval. -/
def startAfterOk (start application approvalNotice proof : Date) : Bool :=
  decide (application.toDays < start.toDays) && onTime (approvalNotice.addDays 30) proof

theorem same_day_start_uncovered (d n p : Date) :
    startBeforeOk d d = false ∧ startAfterOk d d n p = false := by
  simp [startBeforeOk, startAfterOk]

structure CompanyStatus where
  constitutedRegistered : Bool    -- a)
  licensedOrStarted : Bool        -- b)
  taxSSRegular : Bool             -- c)
  noIEFPDefault : Bool            -- d)
  euFundsRegular : Bool           -- e)
  organisedAccounts : Bool        -- f)
  startupPortugalRegistered : Bool -- g)

/-- Source: Portaria 26/2022 [corpo] art. 7 n.º 2 (vigor 2023-02-11). Cumulative requirements of the new company,
from the acceptance signature until the obligations end. -/
def companyOk (c : CompanyStatus) : Bool :=
  c.constitutedRegistered && c.licensedOrStarted && c.taxSSRegular && c.noIEFPDefault && c.euFundsRegular &&
  c.organisedAccounts && c.startupPortugalRegistered

/-! ## Art. 9 — Criação do próprio emprego -/

/-- Source: Portaria 26/2022 [corpo] art. 9 n.º 1, n.º 3 (vigor 2023-02-11). Subsidy for one promoter working
`hours` per week (≤ 40): 15 IAS, reduced in proportion to a 40-hour week; units of 1/40 cent. -/
def ownJobSubsidy40 (ias : Cents) (hours : Nat) : Int := 15 * ias * (min hours 40 : Nat)

/-- Source: Portaria 26/2022 [corpo] art. 9 n.º 1, n.º 3 (vigor 2023-02-11). Total for the promoters' weekly
hours, at most five jobs supported (units of 1/40 cent). -/
def ownJobTotal40 (ias : Cents) (hours : List Nat) : Int :=
  ((hours.take 5).map (ownJobSubsidy40 ias)).foldr (· + ·) 0

theorem sum_le_len (ias : Int) (hias : 0 ≤ ias) (l : List Nat) :
    (l.map (ownJobSubsidy40 ias)).foldr (· + ·) 0 ≤ l.length * (600 * ias) := by
  induction l with
  | nil => simp
  | cons h t ih =>
    simp only [List.map_cons, List.foldr_cons, List.length_cons]
    have hm : ((min h 40 : Nat) : Int) ≤ 40 := by exact_mod_cast Nat.min_le_right h 40
    have := Int.mul_le_mul_of_nonneg_left hm (by omega : 0 ≤ 15 * ias)
    have hb : ownJobSubsidy40 ias h ≤ 600 * ias := by unfold ownJobSubsidy40; omega
    have e : ((t.length : Int) + 1) * (600 * ias) = t.length * (600 * ias) + 600 * ias := by
      rw [Int.add_mul, Int.one_mul]
    push_cast
    omega

/-- Art. 9 total never exceeds 75 IAS (5 × 15 IAS); in 1/40-cent units, 3000 × IAS. -/
theorem ownJobTotal_le_75_ias (ias : Int) (hias : 0 ≤ ias) (hours : List Nat) :
    ownJobTotal40 ias hours ≤ 40 * (75 * ias) := by
  unfold ownJobTotal40
  have h := sum_le_len ias hias (hours.take 5)
  have hl : (hours.take 5).length ≤ 5 := by simp; omega
  have : ((hours.take 5).length : Int) * (600 * ias) ≤ 5 * (600 * ias) :=
    Int.mul_le_mul_of_nonneg_right (by exact_mod_cast hl) (by omega)
  omega

/-! ## Art. 10 — Pagamento -/

/-- Source: Portaria 26/2022 [corpo] art. 10 n.º 1 a) (vigor 1900-01-01). Advance: 65 % of the approved investment
support (10⁻⁵ cent), within 10 business days after the return of the acceptance term. -/
def advanceAmount (approved : Cents) : Int := approved * 65000

/-- Source: Portaria 26/2022 [corpo] art. 10 n.º 1 a) (vigor 1900-01-01). Deadline of the advance. -/
def advanceDeadline (holiday : Date → Bool) (acceptanceReturned : Date) : Date :=
  addBusinessDays holiday acceptanceReturned 10

/-- Source: Portaria 26/2022 [corpo] art. 10 n.º 1 b) (vigor 1900-01-01). Balance: remaining 35 %, after
verification of all investment expenses, within 20 business days from the submission of the elements. -/
def balanceAmount (approved : Cents) : Int := approved * 35000

/-- Source: Portaria 26/2022 [corpo] art. 10 n.º 1 b) (vigor 1900-01-01). Deadline of the balance. -/
def balanceDeadline (holiday : Date → Bool) (elementsSubmitted : Date) : Date :=
  addBusinessDays holiday elementsSubmitted 20

/-- Source: Portaria 26/2022 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The art. 9 subsidy is paid in the same two
instalments, subject to proof of the start of activity. -/
def art9Payable (startProved : Bool) (approved : Cents) : Int × Int :=
  if startProved then (advanceAmount approved, balanceAmount approved) else (0, 0)

theorem tranches_sum (a : Int) : advanceAmount a + balanceAmount a = a * 100000 := by
  unfold advanceAmount balanceAmount; omega

/-! ## Art. 13 — Regime de candidatura -/

/-- Source: Portaria 26/2022 [corpo] art. 13 n.º 3 (vigor 2023-02-11). Applications are approved only up to the
budget of the call (regional budget when fixed): approving `amount` given `alreadyApproved`. -/
def withinBudget (budget alreadyApproved amount : Cents) : Bool := decide (alreadyApproved + amount ≤ budget)

/-- Source: Portaria 26/2022 [corpo] art. 13 n.º 2 (vigor 2023-02-11). In an exclusive call, only projects of the
sectors declared priority are admissible. -/
def admissibleInCall (exclusiveCall sectorPriority : Bool) : Bool := !exclusiveCall || sectorPriority

/-- Source: Portaria 26/2022 [corpo] art. 13 n.º 4 (vigor 2023-02-11). Access to the budget share reserved for
female entrepreneurship: female promoters hold the majority of capital and of voting rights. -/
def femaleQuotaEligible (femaleCapital totalCapital femaleVotes totalVotes : Nat) : Bool :=
  decide (2 * femaleCapital > totalCapital) && decide (2 * femaleVotes > totalVotes)

/-! ## Art. 14 — Procedimento de candidatura -/

/-- Source: Portaria 26/2022 [corpo] art. 14 n.º 3–4 (vigor 2023-02-11). Decision deadline: 45 consecutive days
after the application, suspended for requests for clarification and for the hearing of interested parties
(`suspendedDays` counts those days). -/
def decisionDeadline (application : Date) (suspendedDays : Nat) : Date :=
  application.addDays (45 + suspendedDays)

/-- Source: Portaria 26/2022 [corpo] art. 14 n.º 5–7 (vigor 2023-02-11). The accompanying entity analysing the
viability must be accredited, located in a district other than the promoters' residence and the project's, and
must not give the same project the art. 12 support. -/
def analysisEntityOk (accredited : Bool) (entityDistrict projectDistrict : Nat) (promoterDistricts : List Nat)
    (alsoMentors : Bool) : Bool :=
  accredited && entityDistrict != projectDistrict && !(promoterDistricts.contains entityDistrict) && !alsoMentors

/-! ## Art. 15 — Termo de aceitação -/

/-- Source: Portaria 26/2022 [corpo] art. 15 n.º 1 (vigor 1900-01-01). The acceptance term is valid if returned
within 30 consecutive days of the notice and signed by every promoter and, where created, by the legal person. -/
def acceptanceOk (notice returned : Date) (allPromotersSigned legalPersonCreated legalPersonSigned : Bool) :
    Bool :=
  onTime (notice.addDays 30) returned && allPromotersSigned && (!legalPersonCreated || legalPersonSigned)

/-- Source: Portaria 26/2022 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Joint and several liability: the IEFP may
claim the whole debt from any single promoter or from the legal person. -/
def claimableFrom (debt : Cents) (_debtor : Nat) : Cents := debt

/-! ## Art. 16 — Garantia -/

/-- Source: Portaria 26/2022 [corpo] art. 16 (vigor 1900-01-01). Guarantee of the value of the investment supports,
due within 60 business days from the end of the period for full execution of the project. -/
def guaranteeDeadline (holiday : Date → Bool) (executionEnd : Date) : Date :=
  addBusinessDays holiday executionEnd 60

/-- Source: Portaria 26/2022 [corpo] art. 16 (vigor 1900-01-01). The guarantee is sufficient when it covers the
investment supports granted (art. 8). -/
def guaranteeOk (guarantee investmentSupport : Cents) : Bool := decide (guarantee ≥ investmentSupport)

/-! ## Art. 17 — Incumprimento e restituição -/

/-- Days of the two-year obligation period (from `start`) still to run at `event` (0 if after the end). -/
def remainingDays (start event : Date) : Nat := (maintenanceEnd start).toDays - event.toDays

def totalDays (start : Date) : Nat := (maintenanceEnd start).toDays - start.toDays

/-- Source: Portaria 26/2022 [corpo] art. 17 n.º 3 (vigor 2023-02-11). Cessation of a job supported under art. 9
within the two years: proportional restitution of the art. 9 subsidy if the company's activity is kept for the
remaining period; otherwise the investment supports are also returned. Returns (art. 9 restitution,
investment-support restitution). -/
def cessationRestitution (art9Received investmentReceived : Cents) (start event : Date) (activityKept : Bool) :
    Int × Int :=
  let r := art9Received * (min (remainingDays start event) (totalDays start) : Nat) / (totalDays start : Int)
  (r, if activityKept then 0 else investmentReceived)

/-- Source: Portaria 26/2022 [corpo] art. 17 n.º 2 (vigor 2023-02-11), with art. 9 n.º 3. Switch of an art. 9 job
to part time (`hours` per week) within the two years: restitution of the lost-hours share for the remaining
period. -/
def partTimeRestitution (art9Received : Cents) (hours : Nat) (start event : Date) : Int :=
  art9Received * ((40 - hours : Nat) : Int) * (min (remainingDays start event) (totalDays start) : Nat) /
    (40 * (totalDays start : Int))

/-- Source: Portaria 26/2022 [corpo] art. 17 n.º 1 (vigor 2023-02-11). Partial execution: the promoter may ask for
partial restitution only if the unexecuted part does not compromise viability. -/
def partialRestitutionAllowed (requested stillViable : Bool) : Bool := requested && stillViable

/-- Source: Portaria 26/2022 [corpo] art. 17 n.º 6 (vigor 2023-02-11). Two-year ban on equivalent State support,
from the notice of non-compliance. -/
def banEnd (noncomplianceNotice : Date) : Date := addYears noncomplianceNotice 2

/-- Source: Portaria 26/2022 [corpo] art. 17 n.º 4, n.º 6 (vigor 2023-02-11). Non-compliance ends the support at
once; the promoter may receive equivalent State support only after the ban. -/
def mayReceiveSimilarSupport (noncomplianceNotice : Option Date) (today : Date) : Bool :=
  match noncomplianceNotice with
  | none => true
  | some n => decide (banEnd n < today)

/-! ## Art. 18 — Apoio às entidades de acompanhamento -/

/-- Source: Portaria 26/2022 [corpo] art. 12 n.º 1 b) (vigor 2023-02-11). Mentoring after approval covers the first
three years of activity (36 months). -/
def followUpMonths : Nat := 36

/-- Source: Portaria 26/2022 [corpo] art. 18 n.º 1 a)–c) (vigor 2023-02-11). Payment to an accompanying entity
for one project, in hundredths of a cent: 1 IAS for prior support of an approved project, 0,70 IAS for the
viability analysis, 12 IAS for follow-up reduced in proportion to the effective months (of 36). -/
def entityPayment100 (ias : Cents) (priorSupportApproved analysed : Bool) (followUpEffective : Nat) : Int :=
  (if priorSupportApproved then 100 * ias else 0) + (if analysed then 70 * ias else 0) +
  1200 * ias * (min followUpEffective followUpMonths : Nat) / followUpMonths

/-- Source: Portaria 26/2022 [corpo] art. 18 n.º 1 d) (vigor 2023-02-11). Complementary activities: up to 60 IAS
per year. -/
def complementaryOk (ias paidThisYear : Cents) : Bool := decide (paidThisYear ≤ 60 * ias)

/-! ## Art. 21 — Competências das entidades de acompanhamento -/

/-- Source: Portaria 26/2022 [corpo] art. 21 f) (vigor 1900-01-01). Hosting of a project in its initial phase:
only when justified and for at most three years. -/
def hostingOk (justified : Bool) (start finish : Date) : Bool := justified && decide (finish ≤ addYears start 3)

/-! ## Art. 23 — Regulamentação e avaliação -/

/-- Source: Portaria 26/2022 [corpo] art. 23 n.º 1 (vigor 2023-02-11). The IEFP regulation is due within 20
business days of the entry into force (a parameter). -/
def regulationDeadline (holiday : Date → Bool) (entryIntoForce : Date) : Date :=
  addBusinessDays holiday entryIntoForce 20

/-- Source: Portaria 26/2022 [corpo] art. 23 n.º 3 (vigor 2023-02-11). Evaluation in the Comissão Permanente de
Concertação Social within three years of the entry into force. -/
def evaluationDeadline (entryIntoForce : Date) : Date := addYears entryIntoForce 3

end Law.Acts.Portaria_26_2022.P007
