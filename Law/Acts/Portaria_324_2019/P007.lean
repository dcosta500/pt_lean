import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 324/2019 — Regulamento do Fundo Especial de Segurança Social dos Profissionais de Banca dos
# Casinos (annex), batch 007

## Articles formalized (all in the annex)
* art. 2  — personal scope: the ten professions; closed fund (beneficiary by 31 May 2019); n.º 2 keeps
  former beneficiaries covered after an interruption/suspension.
* art. 4  — optional continuation: beneficiary for more than 36 months, request before 12 months have run
  since cessation, payment of contributions.
* art. 13 — group II → group I transition: one third of group II time counts.
* art. 15 — base amount: group I 269,08 €; group II one third of the group I value.
* art. 17 — calculation: base amount up to 120 months of quotizações; above, +2,3 % per full 12 months
  beyond 120.
* art. 20 — invalidity complement = 80 % of the art. 17 amount.
* art. 22 — old-age complement: 180 months; general-regime old-age pension (or conversion of a relative
  invalidity pension); start date (6-month rule).
* art. 25 — survivors' complement: at least 36 months at death.
* art. 29 — survivors' complement start date (6-month rule) and unborn child (from month after birth).
* art. 30 — n.º 2: relative-invalidity pensioners may apply up to three months before conversion
  (n.º 1, where to file, is procedural).
* art. 33 — revenues; mandatory quotizações = 15 % of the gratuities.
* art. 34 — optional quotizações: 15 % of the monthly average gratuities of the top casino of the
  previous year, valid April–March; due from the month after the request.
* art. 35 — non-payment = cessation (art. 7 applies); resumption within two years of the last payment
  with arrears plus late interest.
* art. 36 — expenses; administration = 5 % of the contributions collected in the year.
* art. 38 — management report: due by 31 March of the following year; recipients.
* art. 41 — advisory council composition; representative union = at least 10 % of active beneficiaries.
* art. 43 — council work counts as professional time; preparation capped at 32 h/month or 48 days/year.
* art. 44 — n.º 2: deadline for the opinion never below 15 days; silence = agreement.
* art. 45 — meetings (extraordinary on request of at least half the beneficiaries' representatives),
  quorum (majority of members), simple majority of those present with president's casting vote.
* art. 49 — conversion into a mutual association: simple majority of beneficiaries, consent of the mutual
  (integration only), ministerial approval.

## Modelling choices and readings
* Art. 4: "há mais de 36 meses" is counted from the day the person became a beneficiary to the day
  the exercise ceased, from date to date (DL 47344/1966 [anexo] art. 279 c)): from the day after the
  one on which the 36 months end. In the other reading it is measured on the day of the request.
* Money in cents. Art. 15 n.º 2 makes the group II base 26 908 / 3 = 8 969,33… cents, which is not a
  whole cent; the text does not say how to round, so amounts are kept exact in thirds of a cent
  (`base3`) and the art. 17 multiplier in milli-percent: `prestacao17` is in units of 1/(3·10⁵) cent.
* Art. 17 b): the 2,3 % accrues per *complete* 12-month period above 120 months and is simple
  (additive on the base amount), not compound: "acrescido de 2,3 % por cada período de 12 meses".
* Art. 13: counted time is kept exact in thirds of a month (`countedThirds`).
* Months are added on calendar dates (`addMonths`, day clamped to month end). "Nos seis meses imediatos"
  / "até seis meses" read inclusively (request on or before event + 6 months); a request made *before*
  the event (art. 30 n.º 2) counts as timely.
* Art. 29 n.º 2: for an unborn child the start is the later of the general start and the month after
  birth.
* Art. 41: union memberships taken as disjoint for the bound `councilSize_le_15` (a worker in two unions
  would break it); "maioria simples dos beneficiários" in art. 49 read as more than half of the
  beneficiaries in the enjoyment of their rights (not of those voting).
* Art. 43 n.º 3: both caps apply. With an 8-hour working day (an assumption, not in the text), the yearly
  cap of 48 days (= 384 h) is never binding once the monthly cap of 32 h is applied
  (`art43_year_cap_redundant_8h`). Note only.
* Art. 2 n.º 2 adds nothing to n.º 1 under a literal reading (being a beneficiary by 31 May 2019 already
  suffices; `art2_resumption_irrelevant`). Note only, it is a clarification.
* Values outside the text (the updated base amount under art. 16, the late-payment interest of the
  general regime, the gratuity averages) are parameters.
* Arts. 3 and 7 (outside the batch) are used through local definitions with their own Source line.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Left out
Art. 30 n.º 1 (place of filing), art. 41 n.º 3 (choice of vice-president, a council act),
art. 44 n.º 1 (list of competences), the list of report recipients is only enumerated.
-/

namespace Law.Acts.Portaria_324_2019.P007
open Law
open Law.Prazos (addMonths mesesAntes)

/-! ## Calendar helpers -/

/-- First day of the month following the month of `t`. -/
def nextMonthStart (t : Date) : Date :=
  let n := t.y * 12 + (t.m - 1) + 1
  ⟨n / 12, n % 12 + 1, 1⟩

def laterOf (a b : Date) : Date := if a ≤ b then b else a

/-! ## Art. 2 / art. 3 — personal scope and groups -/

inductive Profession
  | chefeSala | adjuntoChefeSala | chefeBanca | fiscalBanca | pagador
  | ficheiroFixo | ficheiroVolante | continuo | porteiro | controladorIdentificacao
  deriving DecidableEq, Repr

inductive Group | I | II
  deriving DecidableEq, Repr

/-- Source: Portaria 324/2019 [anexo] art. 3 (vigor 1900-01-01). Group I = alíneas a)–e) of art. 2,
group II = alíneas f)–j). -/
def groupOf : Profession → Group
  | .chefeSala | .adjuntoChefeSala | .chefeBanca | .fiscalBanca | .pagador => .I
  | _ => .II

/-- Source: Portaria 324/2019 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Cut-off date: 31 May 2019. -/
def cutoff : Date := ⟨2019, 5, 31⟩

structure Worker where
  /-- Profession exercised in the traditional gaming rooms (one of art. 2 a)–j)). -/
  profession : Profession
  /-- Date on which the worker first was a beneficiary of the Fund, if ever. -/
  firstBeneficiary : Option Date
  /-- Resumed work (new contract / end of suspension) after the cut-off. -/
  resumedAfterCutoff : Bool

/-- Source: Portaria 324/2019 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Covered iff the worker is or was a
beneficiary by 31 May 2019; n.º 2 keeps such a worker covered after a later resumption. -/
def covered (w : Worker) : Bool :=
  match w.firstBeneficiary with
  | some d => decide (d ≤ cutoff)
  | none => false

/-- Closed fund: nobody first becoming a beneficiary after 31 May 2019 is covered. -/
theorem art2_closed_fund (w : Worker) (d : Date) (h : w.firstBeneficiary = some d)
    (hd : cutoff < d) : covered w = false := by
  unfold covered; rw [h]
  simp only [decide_eq_false_iff_not]
  intro h'
  exact absurd (Nat.lt_of_lt_of_le hd h') (Nat.lt_irrefl _)

/-- Art. 2 n.º 2 does not change coverage: resumption after the cut-off is irrelevant. -/
theorem art2_resumption_irrelevant (w : Worker) (b : Bool) :
    covered { w with resumedAfterCutoff := b } = covered w := rfl

/-! ## Art. 4 — optional continuation -/

/-- Source: Portaria 324/2019 [anexo] art. 4 (vigor 1900-01-01). A beneficiary for more than 36 months who
stops exercising may keep the status if the request comes before 12 months have run since cessation and
contributions are paid. -/
def mayContinue (beneficiarySince cessation request : Date) (paysContributions : Bool) : Bool :=
  decide (addMonths beneficiarySince 36 < cessation) && decide (cessation ≤ request)
    && decide (request < addMonths cessation 12) && paysContributions

/-- A cessation no later than the last day of the 36 months is not enough ("há mais de 36
meses"). -/
theorem art4_36_not_enough (s c r : Date) (p : Bool) (h : ¬ addMonths s 36 < c) :
    mayContinue s c r p = false := by
  simp [mayContinue, h]

/-- Beneficiary since 15 March 2021: more than 36 months on a cessation of 16 March 2024. -/
example : [15, 16].map (fun d =>
    mayContinue ⟨2021, 3, 15⟩ ⟨2024, 3, d⟩ ⟨2024, 4, 1⟩ true) = [false, true] := by decide

example : mayContinue ⟨2020, 1, 1⟩ ⟨2024, 3, 15⟩ ⟨2025, 3, 14⟩ true = true := by decide
example : mayContinue ⟨2020, 1, 1⟩ ⟨2024, 3, 15⟩ ⟨2025, 3, 15⟩ true = false := by decide

/-! ## Art. 13 — transition from group II to group I -/

/-- Source: Portaria 324/2019 [anexo] art. 13 (vigor 1900-01-01). Time counted for a beneficiary who moved
from group II to group I, in thirds of a month: full group I time plus one third of group II time. -/
def countedThirds (monthsGroupI monthsGroupII : Nat) : Nat := 3 * monthsGroupI + monthsGroupII

theorem art13_counted_le_actual (a b : Nat) : countedThirds a b ≤ 3 * (a + b) := by
  unfold countedThirds; omega

/-! ## Art. 15 / 17 / 20 — amounts -/

/-- Source: Portaria 324/2019 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Base amount for group I:
269,08 € (cents); may be updated under art. 16, hence used as a parameter below. -/
def baseGroupI : Cents := 26908

/-- Source: Portaria 324/2019 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Base amount in thirds of a cent:
group I = the fixed group I value, group II = one third of it. -/
def base3 (baseI : Cents) : Group → Int
  | .I => 3 * baseI
  | .II => baseI

/-- The group II base of 269,08 € is not a whole number of cents. -/
theorem art15_groupII_not_whole_cents : baseGroupI % 3 ≠ 0 := by decide

/-- Source: Portaria 324/2019 [anexo] art. 17 (vigor 1900-01-01). Multiplier in milli-percent of the base:
100 % up to 120 months of quotizações; above, +2,3 % per complete 12 months beyond 120. -/
def multiplier (months : Nat) : Int :=
  if months ≤ 120 then 100000 else 100000 + 2300 * (((months - 120) / 12 : Nat) : Int)

/-- Source: Portaria 324/2019 [anexo] art. 17 (vigor 1900-01-01). Guaranteed amount in units of
1/(3·10⁵) cent. -/
def prestacao17 (baseI : Cents) (g : Group) (months : Nat) : Int := base3 baseI g * multiplier months

/-- Source: Portaria 324/2019 [anexo] art. 20 (vigor 1900-01-01). Monthly invalidity complement = 80 % of
the art. 17 amount; units of 1/(3·10⁷) cent. -/
def invalidez (baseI : Cents) (g : Group) (months : Nat) : Int := 80 * prestacao17 baseI g months

/-- No increase until 132 months: the first 2,3 % step needs a full 12 months beyond 120. -/
theorem art17_flat_until_131 (n : Nat) (h : n ≤ 131) : multiplier n = 100000 := by
  unfold multiplier; split <;> omega

theorem art17_monotone (n m : Nat) (h : n ≤ m) : multiplier n ≤ multiplier m := by
  unfold multiplier; split <;> split <;> omega

/-- Interaction with art. 22: an old-age complement (≥ 180 months) is always at least 111,5 % of base. -/
theorem art17_oldage_floor (n : Nat) (h : 180 ≤ n) : 111500 ≤ multiplier n := by
  unfold multiplier; split <;> omega

/-- Group II gets exactly one third of group I at equal months. -/
theorem art15_17_groupII_third (b : Cents) (n : Nat) :
    3 * prestacao17 b .II n = prestacao17 b .I n := by
  simp only [prestacao17, base3]; rw [← Int.mul_assoc]

/-! ## Art. 22 / 30 — old-age complement -/

/-- Source: Portaria 324/2019 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Entitlement: 180 months of
effective exercise with quotizações, and (n.º 2) old-age pensioner of the general regime or conversion
of a relative invalidity pension into an old-age pension. -/
def velhiceEligible (months : Nat) (oldAgePensioner relInvalidityConverted : Bool) : Bool :=
  decide (180 ≤ months) && (oldAgePensioner || relInvalidityConverted)

/-- Source: Portaria 324/2019 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Due from the month after the event
if requested within the six months after it (an earlier request counts as timely), else from the month
after the request. -/
def dueFrom (event request : Date) : Date :=
  if request ≤ addMonths event 6 then nextMonthStart event else nextMonthStart request

/-- Source: Portaria 324/2019 [anexo] art. 30 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. A relative-invalidity pensioner may apply for the old-age
complement up to three months before the conversion. -/
def earlyRequestAllowed (conversion request : Date) : Bool :=
  decide (mesesAntes conversion 3 ≤ request)

/-- Conversion on 31 May: the request may be made from 28 February on. -/
example :
    earlyRequestAllowed ⟨2026, 5, 31⟩ ⟨2026, 2, 28⟩ = true ∧
    earlyRequestAllowed ⟨2026, 5, 31⟩ ⟨2026, 2, 27⟩ = false := by decide

/-- Cliff of the 6-month rule: one day late loses six months of complement. -/
theorem art22_cliff :
    dueFrom ⟨2025, 1, 15⟩ ⟨2025, 7, 15⟩ = ⟨2025, 2, 1⟩ ∧
    dueFrom ⟨2025, 1, 15⟩ ⟨2025, 7, 16⟩ = ⟨2025, 8, 1⟩ := by decide

/-- An early request under art. 30 n.º 2 is timely: the complement runs from the month after conversion. -/
example : earlyRequestAllowed ⟨2025, 6, 10⟩ ⟨2025, 3, 10⟩ = true ∧
    dueFrom ⟨2025, 6, 10⟩ ⟨2025, 3, 10⟩ = ⟨2025, 7, 1⟩ := by decide

/-- A worker with 150 months in group I and 60 in group II (210 actual) counts only 170 under art. 13 and
does not reach the 180 months of art. 22. -/
example : countedThirds 150 60 < 3 * 180 ∧ 180 ≤ 150 + 60 := by decide

/-! ## Art. 25 / 29 — survivors' complement -/

/-- Source: Portaria 324/2019 [anexo] art. 25 (vigor 1900-01-01). At least 36 months of effective exercise
with quotizações at the date of death. -/
def sobrevivenciaEligible (monthsAtDeath : Nat) : Bool := decide (36 ≤ monthsAtDeath)

/-- Source: Portaria 324/2019 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Request at any time; due from the
month after death if requested within six months, else from the month after the request; n.º 2: for an
unborn child, not before the month after birth. -/
def sobrevivenciaDueFrom (death request : Date) (birthOfUnborn : Option Date) : Date :=
  let base := dueFrom death request
  match birthOfUnborn with
  | some b => laterOf base (nextMonthStart b)
  | none => base

example : sobrevivenciaDueFrom ⟨2025, 1, 15⟩ ⟨2025, 2, 1⟩ (some ⟨2025, 5, 3⟩) = ⟨2025, 6, 1⟩ := by decide

/-! ## Art. 33 / 34 / 35 / 36 — financing -/

inductive Revenue
  | quotizacoesObrigatorias | contribuicoesFacultativas | rendimentosImoveis | receitasFinanceiras
  | aplicacoesFinanceiras | doacoesLegadosHerancas | outrasLegais
  deriving DecidableEq, Repr

/-- Source: Portaria 324/2019 [anexo] art. 33 (vigor 1900-01-01). Mandatory quotização = 15 % of the
gratuities received by the staff of the traditional gaming rooms (units of 10⁻⁵ cent). -/
def quotizacaoObrigatoria (gratificacoes : Cents) : Int := scaled gratificacoes 15000

/-- Highest value in a list (0 for the empty list). -/
def maxList : List Cents → Cents
  | [] => 0
  | x :: xs => max x (maxList xs)

/-- Source: Portaria 324/2019 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Monthly optional quotização: 15 %
of the monthly average gratuities of the casino with the highest amounts distributed in the previous year
(units of 10⁻⁵ cent). Only art. 4 beneficiaries owe it (n.º 1). -/
def quotizacaoFacultativa (casinoMonthlyAverages : List Cents) : Int :=
  scaled (maxList casinoMonthlyAverages) 15000

/-- Source: Portaria 324/2019 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Calculation year in force on a
date (April to March); its reference gratuities are those of the year before. -/
def calcYear (t : Date) : Nat := if 4 ≤ t.m then t.y else t.y - 1

/-- Source: Portaria 324/2019 [anexo] art. 34 n.º 3 (vigor 1900-01-01). Optional quotizações are due from
the first day of the month after the continuation request; n.º 4: such periods count as effective
exercise. -/
def facultativaDueFrom (request : Date) : Date := nextMonthStart request

/-- Source: Portaria 324/2019 [anexo] art. 7 (vigor 1900-01-01). After cessation without continuation, the
benefits are computed on the base amount in force at cessation, without later updates. -/
def frozenBase (baseAtCessation _baseNow : Cents) : Cents := baseAtCessation

/-- Source: Portaria 324/2019 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Non-payment of optional
quotizações is treated as cessation (art. 7 applies: base amount frozen at that date). -/
def baseAfterNonPayment (baseAtLastPayment baseNow : Cents) : Cents :=
  frozenBase baseAtLastPayment baseNow

/-- Source: Portaria 324/2019 [anexo] art. 35 n.º 2 (vigor 1900-01-01). Resumption of optional quotizações:
request within two years of the last payment, paying the missing quotizações plus late-payment interest
of the general regime (parameter). Returns the amount to pay, or `none` if out of time. -/
def resumptionCost (lastPayment request : Date) (arrears interest : Cents) : Option Cents :=
  if lastPayment ≤ request ∧ request ≤ addMonths lastPayment 24 then some (arrears + interest) else none

example : resumptionCost ⟨2023, 5, 1⟩ ⟨2025, 5, 2⟩ 100 5 = none := by decide

inductive Expense | prestacoes | administracao
  deriving DecidableEq, Repr

/-- Source: Portaria 324/2019 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Administration expenses = 5 % of the
total contributions collected in the same year (units of 10⁻⁵ cent). -/
def adminExpenses (contribuicoesAno : Cents) : Int := scaled contribuicoesAno 5000

/-! ## Art. 38 — management report -/

inductive Recipient | conselhoConsultivo | financas | segurancaSocial | turismo | dgss
  deriving DecidableEq, Repr

/-- Source: Portaria 324/2019 [anexo] art. 38 n.º 2 (vigor 1900-01-01). The IGFSS report on year `y` must be
sent by 31 March of year `y + 1` to the council, the three ministers and the DGSS. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: Portaria 324/2019 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Report sent on time to every
recipient. -/
def reportCompliant (y : Nat) (sent : Recipient → Option Date) : Bool :=
  [Recipient.conselhoConsultivo, .financas, .segurancaSocial, .turismo, .dgss].all fun r =>
    match sent r with
    | some d => decide (d ≤ reportDeadline y)
    | none => false

/-! ## Art. 41 / 43 / 44 / 45 — advisory council -/

/-- Source: Portaria 324/2019 [anexo] art. 41 n.º 2 (vigor 2026-10-03). A union is representative if at
least 10 % of the active beneficiaries are among its members. -/
def representative (activeBeneficiaries members : Nat) : Bool :=
  decide (activeBeneficiaries ≤ 10 * members)

/-- Source: Portaria 324/2019 [anexo] art. 41 n.º 1 (vigor 2026-10-03). Effective members: one IGFSS
board member (president), one per representative union, one from the ANPBC, three from the ANRPBC. -/
def councilSize (activeBeneficiaries : Nat) (unionMembers : List Nat) : Nat :=
  1 + (unionMembers.filter (representative activeBeneficiaries)).length + 1 + 3

theorem filter_sum_le (p : Nat → Bool) (l : List Nat) : (l.filter p).sum ≤ l.sum := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.filter_cons, List.sum_cons]
    split <;> simp only [List.sum_cons] at * <;> omega

theorem reps_mul_le (A : Nat) (l : List Nat) :
    (l.filter (representative A)).length * A ≤ 10 * (l.filter (representative A)).sum := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.filter_cons]
    split
    · rename_i h
      simp only [representative, decide_eq_true_eq] at h
      simp only [List.length_cons, List.sum_cons, Nat.succ_mul]
      omega
    · exact ih

/-- With disjoint union memberships, at most 10 unions are representative, so the council has at most
15 effective members. -/
theorem councilSize_le_15 (A : Nat) (l : List Nat) (hA : 0 < A) (hdisj : l.sum ≤ A) :
    councilSize A l ≤ 15 := by
  have h1 := reps_mul_le A l
  have h2 := filter_sum_le (representative A) l
  have h3 : (l.filter (representative A)).length * A ≤ 10 * A := by omega
  have h4 := Nat.le_of_mul_le_mul_right h3 hA
  unfold councilSize; omega

/-- Source: Portaria 324/2019 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Preparation time counted per
month, capped at 32 hours. -/
def prepCountedMonth (hours : Nat) : Nat := min hours 32

/-- Source: Portaria 324/2019 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Preparation time counted per year
(hours): monthly caps, then the 48-day yearly cap with `dayHours` hours per day (parameter). -/
def prepCountedYear (dayHours : Nat) (monthlyHours : List Nat) : Nat :=
  min (monthlyHours.map prepCountedMonth).sum (48 * dayHours)

theorem sum_capped (l : List Nat) : (l.map prepCountedMonth).sum ≤ 32 * l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons, List.length_cons, prepCountedMonth] at *
    omega

/-- With an 8-hour day the 48-day yearly cap never binds after the 32 h monthly cap. -/
theorem art43_year_cap_redundant_8h (l : List Nat) (h : l.length = 12) :
    prepCountedYear 8 l = (l.map prepCountedMonth).sum := by
  have := sum_capped l
  unfold prepCountedYear; omega

/-- Source: Portaria 324/2019 [anexo] art. 44 n.º 2 (vigor 1900-01-01). The deadline set for the opinion
on the report must be at least 15 days. -/
def opinionDeadlineValid (days : Nat) : Bool := decide (15 ≤ days)

/-- Source: Portaria 324/2019 [anexo] art. 44 n.º 2 (vigor 1900-01-01). Missing opinion within the deadline
counts as agreement. -/
def opinionAgrees (opinion : Option Bool) : Bool := opinion.getD true

/-- Source: Portaria 324/2019 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Extraordinary meeting: convened by
the president on own initiative or on request of at least half of the beneficiaries' representatives. -/
def extraordinaryMeeting (presidentInitiative : Bool) (requesters beneficiaryReps : Nat) : Bool :=
  presidentInitiative || decide (beneficiaryReps ≤ 2 * requesters)

/-- Source: Portaria 324/2019 [anexo] art. 45 n.º 2 (vigor 1900-01-01). Quorum: majority of members. -/
def quorum (members present : Nat) : Bool := decide (members < 2 * present)

/-- Source: Portaria 324/2019 [anexo] art. 45 n.º 3 (vigor 1900-01-01). Simple majority of votes of those
present; the president has a casting vote on a tie. -/
def passes (members present votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  quorum members present &&
    (decide (votesAgainst < votesFor) || (decide (votesFor = votesAgainst) && presidentFor))

/-- With a quorum, no vote is left undecided: exactly one of the motion or its negation passes. -/
theorem art45_no_deadlock (m p f a : Nat) (pres : Bool) (hq : quorum m p = true) :
    passes m p f a pres = !(passes m p a f !pres) := by
  unfold passes; rw [hq]
  cases pres <;> by_cases h1 : a < f <;> by_cases h2 : f = a <;> by_cases h3 : f < a <;> simp_all <;> omega

/-! ## Art. 49 — conversion into a mutual association -/

inductive Reform | integration | transformation
  deriving DecidableEq, Repr

/-- Source: Portaria 324/2019 [anexo] art. 49 n.º 2 (vigor 1900-01-01). Integration or transformation into
a mutual association: requested by more than half the beneficiaries in the enjoyment of their rights;
integration also needs the mutual's consent; n.º 3: ministerial approval. -/
def reformAllowed (r : Reform) (beneficiaries requesters : Nat) (mutualConsents ministerApproves : Bool) :
    Bool :=
  decide (beneficiaries < 2 * requesters) && (r == .transformation || mutualConsents) && ministerApproves

end Law.Acts.Portaria_324_2019.P007
