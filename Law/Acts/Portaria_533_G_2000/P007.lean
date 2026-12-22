import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 533-G/2000 — Regulamento da Acção n.º 3.4 (cork harvesting, processing and marketing), batch 007

## Articles formalized (all [decreto])
6 (project typology by eligible investment), 7 (beneficiary access: AF ≥ 0,2, CI ≥ 1 and the n.ºs 2–4 exceptions),
8 (project access: start after application, TIR ≥ REFI + 2 %), 10 (aid 30 % + up to 20 %, Type 2 split 80/20 with caps,
repayment ≤ 5 / 7 years, grace ≤ 2, interest-subsidy alternative ≤ 12 500 000 €), 16 (contract within 30 days, contracting
preconditions), 17 (report within 2 years, 30 June filing, 6 / 10-year disposal locks), 18 (start ≤ 6, finish ≤ 24 months,
extension ≤ 6), 19 (25 % before first payment, last instalment ≥ 20 %, pro-rata adjustment, 60-day payment, balance
request ≤ 27 months), 21 (transitional eligibility of 1999 projects).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); aid amounts are exact (`Law.scaled`, units of 10⁻⁵ cent).
* Art. 7 n.º 1 a): AF = equity / total assets, CI = permanent capital / fixed assets; ratios compared by
  cross-multiplication. Pre-project values are those of the year before the application (an input).
* Art. 7 n.ºs 2 and 3 overlap (e.g. a cork producer with no prior activity). Both disapply n.º 1 a) and each
  deems the applicant balanced on its own test; we read them as alternatives, so the lighter n.º 3 test (no CI)
  prevails for such an applicant (`n3_lighter_than_n2`). "maioritariamente" (n.º 3) is an input Bool.
* Art. 7 n.º 4 "nos 90 dias anteriores": days elapsed between constitution and application, read as ≤ 90.
* Art. 8 f) "acrescido de um spread de 2%": + 2 percentage points.
* Art. 10 n.º 1 "majorada em, no máximo, mais 20%": + up to 20 percentage points (maximum 50 %); the bonus
  itself (anexo II criteria, not in this batch) is an input clamped to [0, 20 %].
* Art. 10 n.º 2 b): the 80/20 split and the two caps (non-reimbursable ≤ 1 750 000 €, total ≤ 3 750 000 €) do
  not fit together. Reading A (strict proportion): the total is cut so that 80 % of it stays ≤ 1 750 000 €; then
  the total never exceeds 2 187 500 € and the 3 750 000 € cap is dead (`readingA_total_le`). Reading B (the cap
  only bounds the non-reimbursable part, the rest of the aid is reimbursable): the 3 750 000 € cap binds
  (`readingB_reaches_cap`). `readings_differ` gives a case. A dead cap is harmless, so this is a note.
* Art. 6 n.º 2 / art. 10 n.º 4: Type 2 is "inferior a 12500000 euros" while the interest-subsidy limit is
  "de 12500000 euros"; a project of exactly 12 500 000 € has no type (`exact_limit_untyped`). Note only.
* Art. 10 n.º 8 says "previsto nos números 3 e 5" but the seven-year term is in n.º 6 (n.º 5 is the credit line);
  the terms are named ("cinco e de sete anos"), so the reference is resolvable: note, not finding. We read the
  2-year grace limit of n.º 3 as also applying to the seven-year plan of n.º 6.
* Periods in days (art. 16 n.º 1, art. 19 n.º 7) are consecutive calendar days (`Date.addDays`); periods in months
  and years use `Law.Prazos.addMonths` (CC 279 c)). The regulation states no counting method.
* Art. 21 "corrente ano" = 2000 (the Portaria is of 2000-08-01, per the DB header).
* Judgment-based conditions (viability, capacity, "casos excepcionais e devidamente justificados", IFAP approval)
  are Bool inputs.

## Notes (not findings)
* Art. 21 n.ºs 1–3 (`art21_expense_dates_differ_by_application`): a project applied for between
  1999-11-20 and 1999-12-31 gets eligible expenses only after its application date (n.º 2: «são
  elegíveis as despesas efectuadas após a data de apresentação da candidatura»), while a project
  never applied for gets expenses after 1999-11-19 (n.º 3: «Quando se trate de projectos que não
  tenham sido objecto de candidatura, podem ser consideradas as despesas efectuadas após 19 de
  Novembro de 1999»). Not a defect: n.os 2 and 3 of art. 21 of the Portaria itself rule two
  different situations, each with its own express date. The rule is transitional: n.os 1 and 3 close
  the applications on 2000-10-31.

## Findings
None.

## Left out
Art. 6 n.º 1 (non-exhaustive list of supported aims, "designadamente"), art. 8 a)–d) and art. 17 n.º 1 a)–d), g),
i) and n.º 2 (qualitative obligations) are Bool inputs or omitted; art. 10 n.º 5 and 7 (credit line and IFAP
criteria left to other instruments); art. 16 n.º 3 (optional guarantees); art. 19 n.ºs 1, 4, 5 (procedure).
-/

namespace Law.Acts.Portaria_533_G_2000.P007

open Law

/-! ## Art. 6 — typology -/

inductive ProjType | t1 | t2
  deriving DecidableEq, Repr

/-- Source: Portaria 533-G/2000 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Type 1: eligible investment
≤ 250 000 €; Type 2: > 250 000 € and < 12 500 000 €; otherwise no type. -/
def projType (inv : Cents) : Option ProjType :=
  if inv ≤ 25000000 then some .t1
  else if inv < 1250000000 then some .t2
  else none

/-! ## Art. 7 — beneficiary access conditions -/

structure Financials where
  equity : Cents
  totalAssets : Cents
  permCapital : Cents
  fixedAssets : Cents

/-- AF ≥ 0,2 (equity / total assets). -/
def afOk (f : Financials) : Prop := f.totalAssets ≤ 5 * f.equity
/-- CI ≥ 1 (permanent capital / fixed assets). -/
def ciOk (f : Financials) : Prop := f.fixedAssets ≤ f.permCapital

structure Applicant where
  pre : Financials           -- year before the application
  post : Financials          -- post-project
  noPriorActivity : Bool     -- n.º 2: no activity until the application
  soleTraderNoAccounts : Bool -- n.º 2: empresário em nome individual sem contabilidade organizada
  corkProducer : Bool        -- n.º 3: produtor suberícola
  mainlyAnnexIac : Bool      -- n.º 3: project mainly anexo I n.º 1 a)–c) expenses
  ownFunds : Cents
  totalInvestment : Cents
  daysSinceConstitution : Nat
  shareholderLoansCapitalised : Bool -- b)
  technicalCapacity : Bool    -- c)
  humanResources : Bool       -- d)
  accounts : Bool             -- e)
  controlSystems : Bool       -- f)
  noDebtsStateSS : Bool       -- g)
  notExcluded : Bool          -- h)
  environmentRules : Bool     -- i)
  safetyRules : Bool          -- j)

/-- 20 % own-funds test used by n.ºs 2 and 3. -/
def ownFunds20 (a : Applicant) : Prop := 20 * a.totalInvestment ≤ 100 * a.ownFunds

def n2Applies (a : Applicant) : Bool := a.noPriorActivity || a.soleTraderNoAccounts
def n3Applies (a : Applicant) : Bool := a.corkProducer && a.mainlyAnnexIac

/-- Source: Portaria 533-G/2000 [decreto] art. 7 n.ºs 1 a), 2, 3 (vigor 2006-04-11). Balanced financial
situation: AF and CI pre and post (n.º 1 a)), displaced by the n.º 2 test (20 % own funds + CI post ≥ 1)
or the n.º 3 test (20 % own funds) when those apply. -/
def financialOk (a : Applicant) : Prop :=
  if n2Applies a || n3Applies a then
    (n2Applies a = true ∧ ownFunds20 a ∧ ciOk a.post) ∨ (n3Applies a = true ∧ ownFunds20 a)
  else afOk a.pre ∧ afOk a.post ∧ ciOk a.pre ∧ ciOk a.post

/-- Source: Portaria 533-G/2000 [decreto] art. 7 n.ºs 1 h), 4 (vigor 2006-04-11). Exclusion declaration not
required if constituted within the 90 days before the application. -/
def exclusionOk (a : Applicant) : Bool := a.daysSinceConstitution ≤ 90 || a.notExcluded

/-- Source: Portaria 533-G/2000 [decreto] art. 7 n.º 1 (vigor 2006-04-11). All access requirements a)–j). -/
def beneficiaryOk (a : Applicant) : Prop :=
  financialOk a ∧ exclusionOk a = true ∧ a.shareholderLoansCapitalised = true ∧ a.technicalCapacity = true ∧
  a.humanResources = true ∧ a.accounts = true ∧ a.controlSystems = true ∧ a.noDebtsStateSS = true ∧
  a.environmentRules = true ∧ a.safetyRules = true

/-- A cork producer with no prior activity, mainly annex I a)–c), with 20 % own funds is balanced even
without CI ≥ 1: the n.º 3 test is lighter than n.º 2. -/
theorem n3_lighter_than_n2 (a : Applicant) (h3 : n3Applies a = true) (hof : ownFunds20 a) :
    financialOk a := by
  unfold financialOk; simp [h3]; exact Or.inr hof

/-! ## Art. 8 — project access conditions -/

structure Project where
  viable : Bool               -- a)
  marketAssured : Bool        -- b)
  industrialLicensing : Bool  -- c), or d) i)–iii) where no industrial licensing
  application : Date
  firstInvoice : Date         -- e) start = oldest eligible invoice
  startNotified : Bool        -- e)
  tir : Rate
  refi : Rate                 -- ECB refinancing rate at application

/-- Source: Portaria 533-G/2000 [decreto] art. 8 a)–f) (vigor 1900-01-01). Start strictly after the
application date and TIR ≥ REFI + 2 percentage points. -/
def projectOk (p : Project) : Prop :=
  p.viable = true ∧ p.marketAssured = true ∧ p.industrialLicensing = true ∧
  p.application < p.firstInvoice ∧ p.startNotified = true ∧ p.refi + 2000 ≤ p.tir

/-! ## Art. 10 — form and amount of the aid -/

/-- Exact aid in units of 10⁻⁵ cent: 30 % + bonus clamped to [0, 20 %].
Source: Portaria 533-G/2000 [decreto] art. 10 n.º 1 (vigor 2013-03-20). -/
def aidRate (bonus : Rate) : Rate := 30000 + min (max bonus 0) 20000
def aidGross (elig : Cents) (bonus : Rate) : Int := scaled elig (aidRate bonus)

/-- Caps of n.º 2 b), in units of 10⁻⁵ cent.
Source: Portaria 533-G/2000 [decreto] art. 10 n.º 2 b) (vigor 2013-03-20). -/
def capNonReimb : Int := 175000000 * 100000
def capTotal : Int := 375000000 * 100000

/-- Reading A of art. 10 n.º 2 b): strict 80/20 proportion; total cut so that 80 % of it ≤ cap.
Source: Portaria 533-G/2000 [decreto] art. 10 n.º 2 b) (vigor 2013-03-20). -/
def totalA (elig : Cents) (bonus : Rate) : Int :=
  min (aidGross elig bonus) (min capTotal (capNonReimb * 5 / 4))
def nonReimbA (elig : Cents) (bonus : Rate) : Int := totalA elig bonus * 4 / 5

/-- Reading B of art. 10 n.º 2 b): total ≤ 3 750 000 €, non-reimbursable = min(80 %, 1 750 000 €), the rest
reimbursable at zero interest. Source: Portaria 533-G/2000 [decreto] art. 10 n.º 2 b) (vigor 2013-03-20). -/
def totalB (elig : Cents) (bonus : Rate) : Int := min (aidGross elig bonus) capTotal
def nonReimbB (elig : Cents) (bonus : Rate) : Int := min (totalB elig bonus * 4 / 5) capNonReimb
def reimbB (elig : Cents) (bonus : Rate) : Int := totalB elig bonus - nonReimbB elig bonus

/-- Source: Portaria 533-G/2000 [decreto] art. 10 n.º 2 a) (vigor 2013-03-20). Type 1: whole aid
non-reimbursable, no cap. Returns (non-reimbursable, reimbursable) under reading `B` or A. -/
def split (readingB : Bool) (inv elig : Cents) (bonus : Rate) : Option (Int × Int) :=
  match projType inv with
  | some .t1 => some (aidGross elig bonus, 0)
  | some .t2 =>
      if readingB then some (nonReimbB elig bonus, reimbB elig bonus)
      else some (nonReimbA elig bonus, totalA elig bonus - nonReimbA elig bonus)
  | none => none

theorem aidRate_bounds (b : Int) : 30000 ≤ aidRate b ∧ aidRate b ≤ 50000 := by
  have h1 := Int.min_le_right (max b 0) 20000
  have h2 := Int.le_max_right b 0
  have h3 := Int.le_min.mpr (And.intro h2 (show (0:Int) ≤ 20000 by decide))
  simp only [aidRate, Rate] at *
  omega

/-- Reading A: the total never exceeds 2 187 500 €, so the 3 750 000 € total cap never binds. -/
theorem readingA_total_le (elig : Cents) (b : Rate) :
    totalA elig b ≤ 218750000 * 100000 ∧ totalA elig b < capTotal := by
  have h1 := Int.min_le_right (aidGross elig b) (min capTotal (capNonReimb * 5 / 4))
  have h2 := Int.min_le_right capTotal (capNonReimb * 5 / 4)
  unfold totalA
  simp only [capTotal, capNonReimb] at *
  omega

theorem readingA_nonReimb_le (elig : Cents) (b : Rate) : nonReimbA elig b ≤ capNonReimb := by
  have := readingA_total_le elig b
  unfold nonReimbA capNonReimb; omega

/-- Reading B: eligible 7 500 000 € at 50 % reaches exactly the 3 750 000 € cap (Type 2 project). -/
theorem readingB_reaches_cap :
    projType 750000000 = some .t2 ∧ totalB 750000000 20000 = capTotal ∧
    nonReimbB 750000000 20000 = capNonReimb := by decide

theorem readings_differ : totalA 750000000 20000 ≠ totalB 750000000 20000 := by decide

/-- Art. 6 n.º 2 / art. 10 n.º 4: exactly 12 500 000 € is within the interest-subsidy limit but has no type. -/
def subsidyEligible (inv : Cents) : Prop := inv ≤ 1250000000
theorem exact_limit_untyped : projType 1250000000 = none ∧ subsidyEligible 1250000000 := by
  unfold subsidyEligible; decide

/-- Source: Portaria 533-G/2000 [decreto] art. 10 n.ºs 3, 6, 8 (vigor 2013-03-20). Reimbursable aid: repaid
within 5 years (7 if an exceptional reasoned request is accepted), grace ≤ 2 years, counted from payment. -/
def repaymentOk (years grace : Nat) (exceptionalApproved : Bool) : Prop :=
  grace ≤ 2 ∧ grace ≤ years ∧ years ≤ (if exceptionalApproved then 7 else 5)

def repaymentEnd (payment : Date) (years : Nat) : Date := Law.Prazos.addMonths payment (12 * years)

/-- Source: Portaria 533-G/2000 [decreto] art. 10 n.º 4 (vigor 2013-03-20). Interest-subsidy option only
up to 12 500 000 € eligible investment. -/
def interestSubsidyAllowed (elig : Cents) : Prop := subsidyEligible elig

/-! ## Art. 16 — contract -/

/-- Source: Portaria 533-G/2000 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Contract within 30 days of approval. -/
def contractDeadline (approval : Date) : Date := approval.addDays 30

/-- Source: Portaria 533-G/2000 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Industrial licensing approved
when required; patent registration concluded for new products. -/
def mayContract (licRequired licApproved newProduct patentDone : Bool) : Bool :=
  (!licRequired || licApproved) && (!newProduct || patentDone)

/-! ## Art. 17 — obligations with periods -/

/-- Source: Portaria 533-G/2000 [decreto] art. 17 n.º 1 e) (vigor 1900-01-01). Results report within
two years of full receipt of the non-reimbursable incentive. -/
def reportDeadline (fullReceipt : Date) : Date := Law.Prazos.addMonths fullReceipt 24

/-- Source: Portaria 533-G/2000 [decreto] art. 17 n.º 1 f) (vigor 1900-01-01). Type 2: tax return of year
Y−1 due by 30 June of Y while the reimbursable incentive is not fully repaid. -/
def taxFilingDue (t : ProjType) (outstanding : Cents) (y : Nat) : Option Date :=
  if t = .t2 ∧ 0 < outstanding then some ⟨y, 6, 30⟩ else none

inductive Asset | equipment | installation

/-- Source: Portaria 533-G/2000 [decreto] art. 17 n.º 1 h) (vigor 1900-01-01). No lease, sale or charge
without IFADAP authorisation for 6 years from acquisition (equipment) or 10 from end of works (installations). -/
def lockYears : Asset → Nat
  | .equipment => 6
  | .installation => 10

def mayDispose (k : Asset) (start today : Date) (authorised : Bool) : Prop :=
  authorised = true ∨ Law.Prazos.addMonths start (12 * lockYears k) ≤ today

/-! ## Art. 18 — execution periods (months from signature) -/

/-- Source: Portaria 533-G/2000 [decreto] art. 18 n.ºs 1–2 (vigor 1900-01-01). Start ≤ 6 months, finish ≤ 24
months after signature; exceptional extension of the finish by at most 6 months (clamped). -/
def startMonths : Nat := 6
def finishMonths (ext : Nat) : Nat := 24 + min ext 6
def finishDeadline (sign : Date) (ext : Nat) : Date := Law.Prazos.addMonths sign (finishMonths ext)

/-! ## Art. 19 — payments -/

/-- Source: Portaria 533-G/2000 [decreto] art. 19 n.º 2 (vigor 1900-01-01). First payment only after 25 %
of the eligible investment is carried out. -/
def firstPaymentAllowed (executed eligible : Cents) : Prop := eligible ≤ 4 * executed

/-- Source: Portaria 533-G/2000 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Last instalment ≥ 20 % of the aid. -/
def lastInstalmentOk (last aid : Int) : Prop := aid ≤ 5 * last

/-- With payments summing to the aid, n.º 3 holds back at least 20 %: before the last instalment at most 80 %
can have been paid, whatever the execution level. -/
theorem interim_le_80 (paid last aid : Int) (hsum : paid + last = aid) (h : lastInstalmentOk last aid) :
    5 * paid ≤ 4 * aid := by
  unfold lastInstalmentOk at h; omega

/-- Source: Portaria 533-G/2000 [decreto] art. 19 n.º 6 (vigor 1900-01-01). Final eligible below approved:
aid scaled to keep the approved global rate (exact, unrounded numerator over `approvedElig`). Returns the
adjusted aid times `approvedElig`. -/
def adjustedAidTimes (aid approvedElig finalElig : Int) : Int :=
  if finalElig < approvedElig then aid * finalElig else aid * approvedElig

theorem adjusted_le (aid ae fe : Int) (ha : 0 ≤ aid) :
    adjustedAidTimes aid ae fe ≤ aid * ae := by
  unfold adjustedAidTimes
  split
  · exact Int.mul_le_mul_of_nonneg_left (by omega) ha
  · exact Int.le_refl _

/-- Source: Portaria 533-G/2000 [decreto] art. 19 n.º 7 (vigor 1900-01-01). Payment within 60 days of
receipt, extended by the days the count is interrupted for information requests. -/
def paymentDeadline (receipt : Date) (interruptedDays : Nat) : Date := receipt.addDays (60 + interruptedDays)

/-- Source: Portaria 533-G/2000 [decreto] art. 19 n.º 8 (vigor 1900-01-01). Last payment needs the
definitive operating licence where applicable. -/
def lastPaymentAllowed (licenceRequired hasLicence : Bool) : Bool := !licenceRequired || hasLicence

/-- Source: Portaria 533-G/2000 [decreto] art. 19 n.º 9 (vigor 1900-01-01). Balance request ≤ 27 months after
signature; with an art. 18 n.º 2 extension, 3 months after its end. -/
def balanceMonths (ext : Nat) : Nat := if min ext 6 = 0 then 27 else 24 + min ext 6 + 3

/-- n.º 9 is consistent with art. 18: the balance request is always due 3 months after the finish deadline. -/
theorem balance_after_finish (ext : Nat) : balanceMonths ext = finishMonths ext + 3 := by
  unfold balanceMonths finishMonths; split <;> omega

/-! ## Art. 21 — transitional rules -/

def d1999_11_19 : Date := ⟨1999, 11, 19⟩
def d1999_12_31 : Date := ⟨1999, 12, 31⟩
def d2000_10_31 : Date := ⟨2000, 10, 31⟩

/-- Source: Portaria 533-G/2000 [decreto] art. 21 n.ºs 1–3 (vigor 1900-01-01). Whether an expense dated
`exp` is eligible: projects applied for by 1999-12-31 (any regime) and reformulated by 2000-10-31 — expenses
after the application date; projects never applied for, applying by 2000-10-31 — expenses after 1999-11-19. -/
def transitionalExpenseOk (priorApplication : Option Date) (newApplication exp : Date) : Prop :=
  newApplication ≤ d2000_10_31 ∧
  match priorApplication with
  | some app => app ≤ d1999_12_31 ∧ app < exp
  | none => d1999_11_19 < exp

/-- Art. 21 n.os 2 and 3 set different dates: an applicant of 1999-12-15 cannot claim an expense of
1999-12-01 that a never-applicant can. -/
theorem art21_expense_dates_differ_by_application :
    ¬ transitionalExpenseOk (some ⟨1999, 12, 15⟩) ⟨2000, 9, 1⟩ ⟨1999, 12, 1⟩ ∧
    transitionalExpenseOk none ⟨2000, 9, 1⟩ ⟨1999, 12, 1⟩ := by
  unfold transitionalExpenseOk d1999_11_19 d1999_12_31 d2000_10_31; decide

end Law.Acts.Portaria_533_G_2000.P007
