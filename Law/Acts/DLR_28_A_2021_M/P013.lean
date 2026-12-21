import Law.Common

/-!
# Madeira Regional Budget 2022 (DLR 28-A/2021/M), batch 013: debt, freezes, spending powers, staff, insularity

## Articles formalized
DLR 28-A/2021/M arts. 3 (OPRAM contract extension), 7 (net-debt ceiling), 8 (loan ceiling), 10 (debt of public
entities), 11 (active treasury operations), 19-A (8,75 % IRC rate on the first € 50 000), 23 (cativações),
24 (saldos de gerência), 27, 28, 29, 32 (spending powers), 43 (health contratos-programa), 49 (holidays),
50 (extension of mobility), 52 (prior opinion / communication of staff acts), 54 (teachers' caducity compensation),
55 (incentive for doctors in shortage specialties), 59 (QUAR objectives), 62 (service contracts), 67 (SITEPR
information and sanction), 69 (insularity subsidy 2022), 87 (rent arrears), 90 (use of treasury balances).
Nothing triaged.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Judgment calls ("casos excecionais e devidamente
  fundamentados", "situações devidamente justificadas", "interesse público") are named `Bool` inputs. Amounts fixed by
  other acts (the State-Budget net-debt amount in art. 7 n.º 1, the general IRC rate above € 50 000 in art. 19-A) are
  parameters.
* Entry into force: art. 101 (read from the DB) says the day after publication, with effects from 1 January 2022;
  publication 30 December 2021 per the DB header, so 31 December 2021 (`entryIntoForce`).
* Art. 3 n.º 2: "prorrogados até 31 de dezembro de 2022" — a contract already ending later is not shortened; only
  contracts not fully executed because of COVID-19 are extended.
* Art. 7: n.º 4 adds the unused 2021 balances to "o valor previsto nos números anteriores"; read as one ceiling
  = State-Budget amount (n.º 1) + hospital loans up to € 158 700 000 (n.º 3, "sem prejuízo do n.º 1") + unused 2021
  balances. N.º 2 ("deverão ter em conta" the unspent 2020 COVID loan) is read as netting the unspent proceeds off the
  new COVID borrowing need.
* Art. 19-A: the 8,75 % applies to the first € 50 000 of taxable profit; the excess is taxed at the rate otherwise
  applicable (a parameter). Qualification (SME / small mid cap, beneficiary area under EBF art. 41.º-B n.º 10) is a
  `Bool`.
* Art. 23 n.º 7: substitution freezes must have an identical global amount (`=`).
* Art. 24: the dates (10 April 2023, 28 February 2023) are in the text; 10 April 2023 is a Monday.
* Art. 28 n.º 2: the 10 % is of the initial competence limit, so a body can authorise up to 110 % of its limit
  (`art28_total_over_limit`). N.º 3 sends larger extras to the body competent "nos termos do n.º 1" for the total; n.º 1
  names nobody above € 300 000 (`art28_noBodyAbove`) — note only, n.º 3 then gives `none` here.
* Art. 50: n.º 1 says "podem ser ... prorrogadas" but n.º 3 makes the extension automatic unless expressly opposed;
  read as automatic. The worker's opposition counts only where his agreement was needed for the constitution.
* Art. 52 n.º 2 b) excludes mobilities "já abrangida pela autorização prévia prevista na alínea g) do número anterior";
  n.º 1 imposes a "parecer prévio", not an authorisation, and g) is inter-career mobility. Read as: no communication
  when the act already needed the n.º 1 g) opinion. Drafting slip, note only.
* Art. 54: "31 de dezembro do ano letivo seguinte" read as the 31 December falling in the next school year, i.e. of the
  calendar year in which that school year starts; payment from the next 1 January (n.º 2).
* Art. 55 n.º 3: the despacho is due within 30 days of publication (30 December 2021), i.e. 29 January 2022.
* Art. 62: n.º 8 exclusions lift n.os 1 to 6; n.º 9 exclusions lift only n.os 2, 4 and 5. N.º 6 "nos primeiros 10 dias
  úteis" is modelled by the working-day index of the communication in the following month.
* Art. 69: the bracket is read on the monthly remuneration and the rate applied to the annual base of the previous
  year including holiday and Christmas subsidies (DLR 42-A/2016/M art. 59 n.º 7, read from the DB), i.e. 14 monthly
  payments for a full year. The € 140 floor of n.º 2 applies to brackets a) to c) only. The 2022 table is identical to
  the 2017 table of art. 59 n.º 9-10 of that act.

## Findings
None.

## Notes (not findings)
* `insularity_raise_lowers_total_pay`, `insularity_subsidy_drops`, `insularity_e_below_floor` (art.
  69): at each of the five bracket limits a 1-cent monthly raise lowers the subsidy by € 49 to € 98,
  and so the total annual pay; a worker just above € 1 900 gets € 133. This is not a finding: the
  drops are the arithmetic of the rates that n.º 1 fixes by bracket, and n.º 2 expressly gives the
  minimum of € 140 only to «as situações referidas nas alíneas a) a c)». The figures take the
  bracket remuneration and the base as the same pay (base = 14 × monthly, DLR 42-A/2016/M art. 59
  n.º 7).

## Left out
Purely organisational parts: art. 3 n.os 1 and 3, art. 11 n.º 2, art. 23 n.os 5, 6, 8 (discretionary freezes /
unfreezes), art. 24 n.º 3, art. 29 n.º 3 (who gives the ISSM authorisation), art. 52 n.os 4, 5 (amounts fixed by
other acts), art. 55 n.os 2, 3, 5, 7, 8 (amount left to a despacho), art. 59 n.º 3, art. 62 n.os 10 to 12,
art. 67 n.os 1, 2, 5 to 7, art. 87 n.º 1.
-/

namespace Law.Acts.DLR_28_A_2021_M.P013

open Law

/-- Euros to cents. -/
def euro (e : Int) : Cents := e * 100

/-- Source: DLR 28-A/2021/M [decreto] art. 101 (vigor 1900-01-01). Entry into force: day after publication
(30 December 2021, DB header); effects from 1 January 2022. -/
def entryIntoForce : Date := ⟨2021, 12, 31⟩

/-! ## Art. 3 — OPRAM -/

/-- Source: DLR 28-A/2021/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Extension date of OPRAM contratos-programa. -/
def opramExtension : Date := ⟨2022, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). End date of an OPRAM contrato-programa: if not
fully executed because of COVID-19 it is automatically extended to 31 December 2022 (never shortened). -/
def opramContractEnd (originalEnd : Date) (fullyExecuted dueToCovid : Bool) : Date :=
  if fullyExecuted || !dueToCovid then originalEnd
  else if originalEnd < opramExtension then opramExtension else originalEnd

theorem opramContractEnd_ge (e : Date) (f c : Bool) : e ≤ opramContractEnd e f c := by
  unfold opramContractEnd
  show e.key ≤ _
  split
  · exact Nat.le_refl _
  · split
    · rename_i _ h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-! ## Arts. 7 and 8 — debt -/

/-- Source: DLR 28-A/2021/M [decreto] art. 7 n.º 3 (vigor 1900-01-01). Maximum net-debt increase from new loans for
the new Hospital Central da Madeira: € 158 700 000. -/
def art7_hospitalLimit : Cents := euro 158700000

/-- Source: DLR 28-A/2021/M [decreto] art. 7 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). Ceiling on the increase of
regional net debt: State-Budget amount, plus hospital loans up to their limit, plus balances foreseen and unused up to
the end of 2021. -/
def art7_ceiling (stateBudgetAmount hospitalNetIncrease unusedBalances2021 : Cents) : Cents :=
  stateBudgetAmount + min hospitalNetIncrease art7_hospitalLimit + unusedBalances2021

/-- Source: DLR 28-A/2021/M [decreto] art. 7 n.º 3 (vigor 1900-01-01). Hospital loans are admissible only if they do
not raise net debt by more than € 158 700 000. -/
def art7_hospitalOk (hospitalNetIncrease : Cents) : Bool := decide (hospitalNetIncrease ≤ art7_hospitalLimit)

/-- Source: DLR 28-A/2021/M [decreto] art. 7 n.º 2 (vigor 1900-01-01). New borrowing for exceptional COVID-19 needs,
net of the unspent proceeds of the 2020 loan for the same purpose. -/
def art7_covidBorrowing (covidNeed unspent2020 : Cents) : Cents := max 0 (covidNeed - unspent2020)

/-- Source: DLR 28-A/2021/M [decreto] art. 8 (vigor 1900-01-01). Inputs a) to d). -/
structure Art8Inputs where
  netDebtIncrease : Int   -- a) resulting from art. 7
  regularisation : Int    -- b) overdue debts and liabilities, incl. debt substitution
  amortisations : Int     -- c) amortisations made during the year
  otherReductions : Int   -- d) other debt-reducing operations, at market acquisition cost

/-- Source: DLR 28-A/2021/M [decreto] art. 8 (vigor 1900-01-01). Loan ceiling: sum of a) to d). -/
def art8_ceiling (i : Art8Inputs) : Int :=
  i.netDebtIncrease + i.regularisation + i.amortisations + i.otherReductions

/-- Source: DLR 28-A/2021/M [decreto] art. 8 (vigor 1900-01-01). A loan is authorised if within the ceiling and with a
term of at most 50 years. -/
def art8_loanAuthorised (i : Art8Inputs) (amount termYears : Int) : Bool :=
  decide (amount ≤ art8_ceiling i) && decide (termYears ≤ 50)

/-- With a) at the art. 7 ceiling and b)–d) nonnegative, gross borrowing may exceed the net-debt increase. -/
theorem art8_ge_art7 (sb h ub b c d : Int) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    art7_ceiling sb h ub ≤ art8_ceiling ⟨art7_ceiling sb h ub, b, c, d⟩ := by
  show art7_ceiling sb h ub ≤ art7_ceiling sb h ub + b + c + d
  generalize art7_ceiling sb h ub = k at *
  unfold Cents at *
  omega

/-! ## Art. 10 — debt of public entities -/

/-- Source: DLR 28-A/2021/M [decreto] art. 10 (vigor 1900-01-01). The entity. -/
structure Art10Entity where
  inGeneralGov : Bool     -- in the general government universe, national accounts
  seram : Bool            -- company of the Madeira public business sector
  isPublic : Bool         -- public entity
  negativeEquity : Bool   -- negative equity on an annual basis

/-- Source: DLR 28-A/2021/M [decreto] art. 10 (vigor 1900-01-01). The operation. -/
structure Art10Op where
  derivative : Bool
  creditInstitution : Bool
  termMonths : Nat

/-- Source: DLR 28-A/2021/M [decreto] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). Prior authorisation of the finance
member needed. -/
def art10_needsAuthorisation (e : Art10Entity) (o : Art10Op) : Bool :=
  e.inGeneralGov ||
  (e.seram && !e.inGeneralGov && e.negativeEquity && !o.derivative && o.creditInstitution)

/-- Source: DLR 28-A/2021/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Prior favourable opinion needed: public
entities outside the general government, financing over one year or derivatives. -/
def art10_needsOpinion (e : Art10Entity) (o : Art10Op) : Bool :=
  e.isPublic && !e.inGeneralGov && (o.derivative || decide (12 < o.termMonths))

/-- Source: DLR 28-A/2021/M [decreto] art. 10 n.º 4 (vigor 1900-01-01). The act is effective only if every required
control was obtained; otherwise it is ineffective. -/
def art10_effective (e : Art10Entity) (o : Art10Op) (gotAuthorisation gotOpinion : Bool) : Bool :=
  (!art10_needsAuthorisation e o || gotAuthorisation) && (!art10_needsOpinion e o || gotOpinion)

/-- n.º 2 and n.º 3 apply together to a loss-making public SERAM company borrowing long-term from a bank. -/
theorem art10_cumulative :
    let e : Art10Entity := ⟨false, true, true, true⟩
    let o : Art10Op := ⟨false, true, 24⟩
    art10_needsAuthorisation e o = true ∧ art10_needsOpinion e o = true ∧
    art10_effective e o true false = false := by decide

/-! ## Art. 11 — active operations -/

/-- Source: DLR 28-A/2021/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Ceiling of 200 million euros, in cents. -/
def art11_ceiling : Cents := euro 200000000

/-- Source: DLR 28-A/2021/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). An active operation. -/
structure Art11Op where
  principal : Int
  capitalisedInterest : Int
  treasuryOrRestructuring : Bool   -- aplicações de tesouraria, reestruturações ou consolidações de créditos

/-- Source: DLR 28-A/2021/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Amount counted against the ceiling,
capitalised interest included. -/
def art11_counted (o : Art11Op) : Int :=
  if o.treasuryOrRestructuring then 0 else o.principal + o.capitalisedInterest

/-- Source: DLR 28-A/2021/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). The operations of the year are within the
authorisation. -/
def art11_within (ops : List Art11Op) : Bool :=
  decide ((ops.map art11_counted).foldl (· + ·) 0 ≤ art11_ceiling)

/-! ## Art. 19-A — reduced IRC rate -/

/-- Source: DLR 28-A/2021/M [decreto] art. 19-A (vigor 2022-12-30). Bracket of taxable profit taxed at 8,75 %:
the first € 50 000. -/
def art19A_bracket : Cents := euro 50000

/-- Source: DLR 28-A/2021/M [decreto] art. 19-A (vigor 2022-12-30). IRC (10⁻⁵ cent) for a qualifying micro, small,
medium or small-mid-cap company with its principal activity in a beneficiary area: 8,75 % on the first € 50 000, the
otherwise applicable rate (parameter) on the excess; non-qualifying companies pay the normal rate throughout. -/
def art19A_tax (qualifies : Bool) (normalRate : Rate) (taxable : Cents) : Int :=
  if qualifies then
    8750 * min taxable art19A_bracket + normalRate * max 0 (taxable - art19A_bracket)
  else normalRate * taxable

/-- With a normal rate of at least 8,75 %, the reduced regime never costs more than the normal one. -/
theorem art19A_le_normal (r x : Int) (hr : 8750 ≤ r) (hx : 0 ≤ x) :
    art19A_tax true r x ≤ art19A_tax false r x := by
  unfold art19A_tax
  simp only [if_true, Bool.false_eq_true, if_false]
  have hsum : min x art19A_bracket + max 0 (x - art19A_bracket) = x := by omega
  have hmin : 0 ≤ min x art19A_bracket := by unfold art19A_bracket euro; omega
  have h1 : 8750 * min x art19A_bracket ≤ r * min x art19A_bracket :=
    Int.mul_le_mul_of_nonneg_right hr hmin
  have e : r * x = r * min x art19A_bracket + r * max 0 (x - art19A_bracket) := by
    rw [← Int.mul_add, hsum]
  rw [e]
  generalize r * max 0 (x - art19A_bracket) = q
  omega

/-! ## Art. 23 — cativações -/

/-- Source: DLR 28-A/2021/M [decreto] art. 23 n.º 1 (vigor 1900-01-01). Budget headings, with their exceptions. -/
inductive Art23Heading
  | overtime                                            -- a)
  | otherAllowances (insularity : Bool)                 -- b)
  | goodsServices                                       -- c)
  | currentTransfers (sfaStaffOrHealth : Bool)          -- d)
  | subsidies (concessions : Bool)                      -- e)
  | capitalGoods                                        -- f)
  | capitalTransfers (cofinanced : Bool)                -- g)
  | cofinancedNoApproval                                -- h)
  | other

/-- Source: DLR 28-A/2021/M [decreto] art. 23 n.º 1, n.º 3 (vigor 1900-01-01). Freeze rate in milli-percent; c) does
not apply to SESARAM. -/
def art23_rate (h : Art23Heading) (sesaram : Bool) : Rate :=
  match h with
  | .overtime => 45000
  | .otherAllowances ins => if ins then 0 else 25000
  | .goodsServices => if sesaram then 0 else 25000
  | .currentTransfers ex => if ex then 0 else 25000
  | .subsidies con => if con then 0 else 35000
  | .capitalGoods => 25000
  | .capitalTransfers cof => if cof then 0 else 25000
  | .cofinancedNoApproval => 50000
  | .other => 0

/-- Source: DLR 28-A/2021/M [decreto] art. 23 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Amount frozen (10⁻⁵ cent):
nothing for allocations exempt under n.º 2 a) to m), nor for co-financed allocations once the application is approved
(automatic unfreezing). -/
def art23_frozen (h : Art23Heading) (sesaram exemptN2 approved : Bool) (allocation : Cents) : Int :=
  if exemptN2 then 0
  else match h with
    | .cofinancedNoApproval => if approved then 0 else scaled allocation 50000
    | _ => scaled allocation (art23_rate h sesaram)

theorem art23_rate_le_half (h : Art23Heading) (s : Bool) : art23_rate h s ≤ 50000 := by
  cases h <;> simp only [art23_rate] <;> (try split) <;> decide

/-- Source: DLR 28-A/2021/M [decreto] art. 23 n.º 7 (vigor 1900-01-01). The finance member may freeze other headings
instead of those of n.º 1 only if the global frozen amount is identical. -/
def art23_substitutionOk (originalFrozen substituteFrozen : Int) : Bool := originalFrozen == substituteFrozen

/-! ## Art. 24 — saldos de gerência -/

/-- Source: DLR 28-A/2021/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). Delivery deadline. -/
def art24_deliveryDeadline : Date := ⟨2023, 4, 10⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Deadline for the request of dispensation. -/
def art24_requestDeadline : Date := ⟨2023, 2, 28⟩

theorem art24_deadline_monday : Date.weekday art24_deliveryDeadline = 0 := by decide

theorem art24_request_before_delivery : art24_requestDeadline < art24_deliveryDeadline := by decide

/-- Source: DLR 28-A/2021/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Dispensation: justified, requested in time
and granted by the finance member. -/
def art24_dispensed (justified granted : Bool) (requested : Date) : Bool :=
  justified && granted && decide (requested ≤ art24_requestDeadline)

/-- Source: DLR 28-A/2021/M [decreto] art. 24 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Whether an SFA must hand its
own-revenue balances to the regional Treasury (on time): not for general-government entities (n.º 4, which instead
apply them first to prior-year debts), not if dispensed. -/
def art24_mustDeliver (inGeneralGov dispensed : Bool) : Bool := !inGeneralGov && !dispensed

/-- Source: DLR 28-A/2021/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). Delivery on time. -/
def art24_onTime (delivered : Date) : Bool := decide (delivered ≤ art24_deliveryDeadline)

/-! ## Arts. 27, 28, 29, 32 — spending powers -/

/-- Source: DLR 28-A/2021/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Authorities. -/
inductive Art27Authority | director | sfaBoard | secretary | president | council
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/2021/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Limit in cents (`none` = unlimited). -/
def art27_limit : Art27Authority → Option Cents
  | .director => some (euro 100000)
  | .sfaBoard => some (euro 200000)
  | .secretary => some (euro 3750000)
  | .president => some (euro 7500000)
  | .council => none

/-- Source: DLR 28-A/2021/M [decreto] art. 27 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Competence in public
procurement; `none` = article not applicable (public companies in the general government; PRR procedures for which
other limits were fixed). -/
def art27_competent (a : Art27Authority) (amount : Cents) (ggCompany prrOtherLimits : Bool) : Option Bool :=
  if ggCompany || prrOtherLimits then none
  else some (match art27_limit a with | none => true | some l => decide (amount ≤ l))

/-- Source: DLR 28-A/2021/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Bodies for expenses in approved activity
plans. -/
inductive Art28Body | director | sfaBoard
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/2021/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Limits in cents. -/
def art28_limit : Art28Body → Cents
  | .director => euro 150000
  | .sfaBoard => euro 300000

/-- Source: DLR 28-A/2021/M [decreto] art. 28 n.º 2, n.º 3 (vigor 1900-01-01). Who authorises extras (alterations,
variants, price revisions, additional contracts) after an initial authorisation by `b`: `b` itself while their total
cost is at most 10 % of its limit; otherwise the n.º 1 body competent for the total (`none` if none is). -/
def art28_extrasAuthority (b : Art28Body) (initial extras : Cents) : Option Art28Body :=
  if 10 * extras ≤ art28_limit b then some b
  else if initial + extras ≤ art28_limit .director then some .director
  else if initial + extras ≤ art28_limit .sfaBoard then some .sfaBoard
  else none

/-- A director can end up authorising 110 % of its limit. -/
theorem art28_total_over_limit :
    art28_extrasAuthority .director (euro 150000) (euro 15000) = some .director ∧
    art28_limit .director < euro 150000 + euro 15000 := by decide

/-- Above € 300 000 in total, n.º 1 names no body for n.º 3. -/
theorem art28_noBodyAbove (b : Art28Body) (i e : Int) (h1 : art28_limit b < 10 * e)
    (h2 : euro 300000 < i + e) : art28_extrasAuthority b i e = none := by
  unfold art28_extrasAuthority art28_limit euro at *
  unfold Cents at *
  cases b <;> simp only at * <;> rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

/-- Source: DLR 28-A/2021/M [decreto] art. 29 n.º 2 (vigor 1900-01-01). Authorities for multi-year plan expenses. -/
inductive Art29Authority | director | sfaBoard | presidentOrSecretary
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/2021/M [decreto] art. 29 n.º 1, n.º 2, n.º 4, n.º 5 (vigor 1900-01-01). A multi-year expense is
validly authorised: prior authorisation of the finance member (not needed for PRR measures, n.º 5), then within the
n.º 2 limit (€ 500 000 / € 1 000 000 / unlimited). Under n.º 4, an entity without arrears whose commitments involve
only own revenue or EU co-financing decides by its own board. -/
def art29_authorised (a : Art29Authority) (amount : Cents) (financePrior prr : Bool)
    (noArrears ownOrEuOnly : Bool) : Bool :=
  (noArrears && ownOrEuOnly) ||
  ((financePrior || prr) && match a with
    | .director => decide (amount ≤ euro 500000)
    | .sfaBoard => decide (amount ≤ euro 1000000)
    | .presidentOrSecretary => true)

/-- Source: DLR 28-A/2021/M [decreto] art. 32 (vigor 1900-01-01). Entity type. -/
inductive Art32Entity | sesaram | issm | other
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/2021/M [decreto] art. 32 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Commitments above € 300 000
need the finance member's prior authorisation; SESARAM is dispensed up to € 500 000; ISSM and PRR projects are
excluded. -/
def art32_needsPrior (e : Art32Entity) (prr : Bool) (amount : Cents) : Bool :=
  if prr then false
  else match e with
    | .issm => false
    | .sesaram => decide (euro 500000 < amount)
    | .other => decide (euro 300000 < amount)

theorem art32_sesaram_subset (a : Int) :
    art32_needsPrior .sesaram false a = true → art32_needsPrior .other false a = true := by
  intro h; simp [art32_needsPrior, euro] at h ⊢; unfold Cents at *; omega

/-! ## Art. 43 — health contratos-programa -/

/-- Source: DLR 28-A/2021/M [decreto] art. 43 n.º 1, n.º 2 (vigor 1900-01-01). RRCCI contratos-programa: prior
favourable finance opinion, multi-year charges at most three years, published in the JORAM. -/
def art43_ok (financeOpinion published : Bool) (years : Nat) : Bool :=
  financeOpinion && published && decide (years ≤ 3)

/-- Source: DLR 28-A/2021/M [decreto] art. 43 n.º 2 (vigor 1900-01-01). Effective from signature. -/
def art43_effectiveFrom (signature : Date) : Date := signature

/-! ## Art. 49 — holidays -/

/-- Source: DLR 28-A/2021/M [decreto] art. 49 n.º 1, n.º 2 (vigor 1900-01-01). Last day to take accrued holidays. -/
def art49_deadline : Date := ⟨2022, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 49 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Accumulated holidays may be
taken by agreement until 31 December 2022: those accrued in 2019 and not taken in 2020 (n.º 1), and those accrued in
2020 and 2021 safeguarding 10 consecutive working days (CT art. 241 n.º 8, n.º 2). Other years are outside the
article (`false`). -/
def art49_mayTake (accruedYear : Nat) (notTakenIn2020 agreement consecutiveBlockKept : Bool) (d : Date) : Bool :=
  agreement && decide (d ≤ art49_deadline) &&
  (if accruedYear = 2019 then notTakenIn2020
   else if accruedYear = 2020 || accruedYear = 2021 then consecutiveBlockKept
   else false)

/-- Source: DLR 28-A/2021/M [decreto] art. 49 n.º 1 (vigor 1900-01-01). 2019 holidays prescribe only if not taken by
the end of 2022. -/
def art49_2019Prescribed (takenBy : Option Date) : Bool :=
  match takenBy with
  | some d => !decide (d ≤ art49_deadline)
  | none => true

/-! ## Art. 50 — mobility -/

/-- Source: DLR 28-A/2021/M [decreto] art. 50 n.º 1, n.º 2 (vigor 1900-01-01). New end date. -/
def art50_newEnd : Date := ⟨2022, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 50 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Mobility / cession of public
interest automatically extended to 31 December 2022 (only communication to the finance member required): existing at
entry into force with maximum duration ending in 2022, or ending on 31 December 2021; unless the bodies, or the worker
where his agreement was needed, expressly oppose. -/
def art50_extended (existingAtEIF : Bool) (maxEnd : Date)
    (bodiesOppose workerAgreementNeeded workerOpposes : Bool) : Bool :=
  let opposed := bodiesOppose || (workerAgreementNeeded && workerOpposes)
  !opposed && ((existingAtEIF && decide (maxEnd.y = 2022)) || decide (maxEnd = ⟨2021, 12, 31⟩))

/-- Source: DLR 28-A/2021/M [decreto] art. 50 n.º 1 (vigor 1900-01-01). Resulting end date. -/
def art50_end (existingAtEIF : Bool) (maxEnd : Date) (bo wn wo : Bool) : Date :=
  if art50_extended existingAtEIF maxEnd bo wn wo then art50_newEnd else maxEnd

/-- The extension never shortens a mobility (for a date with month ≤ 12 and day ≤ 31). -/
theorem art50_end_ge (x : Bool) (m : Date) (bo wn wo : Bool) (hm : m.m ≤ 12) (hd : m.d ≤ 31) :
    m ≤ art50_end x m bo wn wo := by
  unfold art50_end
  show m.key ≤ _
  split
  · rename_i h
    unfold art50_extended at h
    simp only [Bool.and_eq_true, Bool.not_eq_true', Bool.or_eq_true, decide_eq_true_eq] at h
    rcases h with ⟨_, (⟨_, hy⟩ | he)⟩
    · simp only [art50_newEnd, Date.key]; omega
    · subst he; decide
  · exact Nat.le_refl _

/-! ## Art. 52 — staff acts -/

/-- Source: DLR 28-A/2021/M [decreto] art. 52 n.º 1 (vigor 1900-01-01). Acts subject to the prior opinion in 2022. -/
inductive Art52Act
  | appointment                                 -- a)
  | organicDiploma                              -- b)
  | multidisciplinaryTeam                       -- c)
  | missionStructure (increasesSpending : Bool) -- d)
  | cessionIntoRegional (increasesStaff managerOrGestor : Bool) -- e)
  | mobilityOutsideAtOriginCost                 -- f)
  | interCareerMobility                         -- g)
  | returnFromUnpaidLeave (rightToPost : Bool)  -- h)

/-- Source: DLR 28-A/2021/M [decreto] art. 52 n.º 1 (vigor 1900-01-01). Whether the act (in 2022) needs the finance
member's prior opinion. -/
def art52_needsOpinion (a : Art52Act) (d : Date) : Bool :=
  decide (d.y = 2022) && match a with
    | .missionStructure inc => inc
    | .cessionIntoRegional inc mg => inc && !mg
    | .returnFromUnpaidLeave r => !r
    | _ => true

/-- Source: DLR 28-A/2021/M [decreto] art. 52 n.º 2 (vigor 1900-01-01). Acts to be communicated. -/
inductive Art52Comm
  | recruitmentInternal (increasesStaff : Bool)                   -- a)
  | mobilityIntoRegional (increasesStaff coveredByN1g : Bool)     -- b)
  | teacherNonTeaching                                            -- c)
  | cessionToNonGGCompany (managerOrGestor : Bool)                -- d)

/-- Source: DLR 28-A/2021/M [decreto] art. 52 n.º 2 (vigor 1900-01-01). Whether the act must be communicated. -/
def art52_needsCommunication : Art52Comm → Bool
  | .recruitmentInternal inc => inc
  | .mobilityIntoRegional inc g => inc && !g
  | .teacherNonTeaching => true
  | .cessionToNonGGCompany mg => !mg

/-- Source: DLR 28-A/2021/M [decreto] art. 52 n.º 6 (vigor 1900-01-01). Acts done without the required opinion or
communication of n.os 1 to 2 are null. -/
def art52_null (required observed : Bool) : Bool := required && !observed

/-- Source: DLR 28-A/2021/M [decreto] art. 52 n.º 3 (vigor 1900-01-01). In 2022, mobility or assignment between
direct / indirect regional services requires transferring the art. 22 n.º 3 amount. -/
def art52_transferRequired (betweenRegionalServices : Bool) (d : Date) : Bool :=
  betweenRegionalServices && decide (d.y = 2022)

/-! ## Art. 54 — teachers' caducity compensation -/

/-- Source: DLR 28-A/2021/M [decreto] art. 54 n.º 1 (vigor 1900-01-01). Deadline for the new contract: 31 December of
the calendar year in which the next school year starts. -/
def art54_deadline (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 54 n.º 1 (vigor 1900-01-01). Compensation due unless a new contract is
signed by the deadline. -/
def art54_compensationDue (nextSchoolYearStart : Nat) (newContract : Option Date) : Bool :=
  match newContract with
  | some c => !decide (c ≤ art54_deadline nextSchoolYearStart)
  | none => true

/-- Source: DLR 28-A/2021/M [decreto] art. 54 n.º 2 (vigor 1900-01-01). First payment date of the compensation. -/
def art54_paymentFrom (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart + 1, 1, 1⟩

theorem art54_payment_after_deadline (s : Nat) : art54_deadline s < art54_paymentFrom s := by
  change (⟨s, 12, 31⟩ : Date).key < (⟨s + 1, 1, 1⟩ : Date).key
  simp only [Date.key]; omega

/-! ## Art. 55 — doctors in shortage specialties -/

/-- Source: DLR 28-A/2021/M [decreto] art. 55 n.º 3 (vigor 1900-01-01). Deadline of the joint despacho: 30 days from
publication (30 December 2021). -/
def art55_despachoDeadline : Date := Date.addDays ⟨2021, 12, 30⟩ 30

theorem art55_despachoDeadline_eq : art55_despachoDeadline = ⟨2022, 1, 29⟩ := by decide

/-- Source: DLR 28-A/2021/M [decreto] art. 55 (vigor 1900-01-01). A doctor's situation. -/
structure Art55Doctor where
  medicalCareer : Bool
  shortageSpecialty : Bool
  activeAtSESARAM : Bool
  exceptionalJustified : Bool
  weeklyRestKept : Bool
  otherShortageIncentive : Bool

/-- Source: DLR 28-A/2021/M [decreto] art. 55 n.º 1, n.º 4, n.º 6, n.º 7 (vigor 1900-01-01). Incentive due for medical
production beyond the normal hours (which include the legal urgent hours), until 31 December 2022, whatever the
contract type; not cumulable with other shortage incentives. -/
def art55_due (doc : Art55Doctor) (d : Date) (hoursBeyondNormal : Nat) : Bool :=
  decide (d ≤ ⟨2022, 12, 31⟩) && doc.medicalCareer && doc.shortageSpecialty && doc.activeAtSESARAM &&
  doc.exceptionalJustified && doc.weeklyRestKept && decide (0 < hoursBeyondNormal) &&
  !doc.otherShortageIncentive

/-! ## Art. 59 — QUAR objectives -/

/-- Source: DLR 28-A/2021/M [decreto] art. 59 n.º 1, n.º 2 (vigor 1900-01-01). The 2022 QUAR of a regional service
complies: it includes the objectives a) to e) and their combined relative weight is at least 40 % (milli-percent). -/
def art59_quarOk (hasA hasB hasC hasD hasE : Bool) (combinedWeight : Rate) : Bool :=
  hasA && hasB && hasC && hasD && hasE && decide (40000 ≤ combinedWeight)

/-! ## Art. 62 — service contracts -/

/-- Source: DLR 28-A/2021/M [decreto] art. 62 n.º 8, n.º 9 (vigor 1900-01-01). Exemption class of a contract. -/
inductive Art62Exemption | none | n8 | n9
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/2021/M [decreto] art. 62 (vigor 1900-01-01). A 2022 service contract. -/
structure Art62Contract where
  inScope : Bool                 -- n.º 7 a) to e)
  exemption : Art62Exemption
  cofinanced : Bool
  sameObjectOrParty2021 : Bool   -- renewal / same object or counterparty as a 2021 contract
  paid : Int
  paid2021 : Int                 -- aggregate 2021 value for that counterparty and acquirer
  unitPrice : Option Int
  unitPrice2021 : Option Int
  newApproved : Bool             -- n.º 4 prior approval
  dispensed : Bool               -- n.º 3 dispensation
  communicatedWorkingDay : Nat   -- n.º 6, working day of the following month (0 = never)

/-- Source: DLR 28-A/2021/M [decreto] art. 62 n.º 1 (vigor 1900-01-01). Global charges (non co-financed) may not
exceed those paid in 2021, unless dispensed (n.º 3). -/
def art62_globalOk (global2022 global2021 : Int) (dispensed : Bool) : Bool :=
  dispensed || decide (global2022 ≤ global2021)

/-- Source: DLR 28-A/2021/M [decreto] art. 62 n.º 2 to n.º 9, n.º 13 (vigor 1900-01-01). Contract-level compliance
(otherwise null): n.º 2 caps (aggregate value and unit price), n.º 4 approval of new contracts, n.º 6 communication in
the first 10 working days; n.º 8 exemptions lift n.os 1-6, n.º 9 only n.os 2, 4, 5; n.º 3 dispensation lifts n.os 1-2. -/
def art62_valid (c : Art62Contract) : Bool :=
  if !c.inScope || c.exemption == .n8 then true
  else
    let skip245 := c.exemption == .n9
    let n2 := skip245 || c.dispensed || !c.sameObjectOrParty2021 ||
      (decide (c.paid ≤ c.paid2021) &&
        match c.unitPrice, c.unitPrice2021 with
        | some u, some u0 => decide (u ≤ u0)
        | _, _ => true)
    let n4 := skip245 || c.sameObjectOrParty2021 || c.newApproved
    let n6 := decide (1 ≤ c.communicatedWorkingDay) && decide (c.communicatedWorkingDay ≤ 10)
    n2 && n4 && n6

/-! ## Art. 67 — SITEPR -/

/-- Source: DLR 28-A/2021/M [decreto] art. 67 n.º 3 (vigor 1900-01-01). Data loaded quarterly: loads per year. -/
def art67_loadsPerYear : Nat := 4

/-- Source: DLR 28-A/2021/M [decreto] art. 67 n.º 4 a) (vigor 1900-01-01). For each month following a breach, 10 % of
the appropriations are frozen or 10 % of the transfers withheld (10⁻⁵ cent). -/
def art67_sanction (breach : Bool) (monthlyAppropriationOrTransfer : Cents) : Int :=
  if breach then scaled monthlyAppropriationOrTransfer 10000 else 0

/-- Source: DLR 28-A/2021/M [decreto] art. 67 n.º 4 b) (vigor 1900-01-01). HR and procurement files sent to the
finance department are not processed while in breach. -/
def art67_processed (breach : Bool) : Bool := !breach

/-! ## Art. 69 — insularity subsidy 2022 -/

/-- Source: DLR 28-A/2021/M [decreto] art. 69 n.º 1 a) to f) (vigor 1900-01-01). Rate by monthly remuneration
bracket. -/
def insularityRate (monthly : Cents) : Rate :=
  if monthly ≤ euro 750 then 2000
  else if monthly ≤ euro 920 then 1500
  else if monthly ≤ euro 1400 then 1000
  else if monthly ≤ euro 1900 then 750
  else if monthly ≤ euro 2800 then 500
  else 250

/-- Source: DLR 28-A/2021/M [decreto] art. 69 n.º 1, n.º 2 (vigor 1900-01-01). Subsidy (10⁻⁵ cent) = rate × annual
base, with a € 140 floor in brackets a) to c). -/
def insularitySubsidy (monthly annualBase : Cents) : Int :=
  let v := scaled annualBase (insularityRate monthly)
  if monthly ≤ euro 1400 then max v (euro 140 * 100000) else v

/-- Source: DLR 42-A/2016/M [decreto] art. 59 n.º 7 (vigor 2016-12-30). Annual base remuneration of the previous year
including holiday and Christmas subsidies: 14 monthly payments for a full year. -/
def fullYearBase (monthly : Cents) : Cents := 14 * monthly

/-- Total annual pay for a full year: base plus subsidy (10⁻⁵ cent). -/
def totalPay (monthly : Cents) : Int :=
  fullYearBase monthly * 100000 + insularitySubsidy monthly (fullYearBase monthly)

/-- Not a finding, because the drop is the arithmetic of the rates by bracket of art. 69 n.º 1: at
each bracket limit a 1-cent monthly raise lowers total annual pay. -/
theorem insularity_raise_lowers_total_pay :
    [euro 750, euro 920, euro 1400, euro 1900, euro 2800].all
      (fun t => decide (totalPay (t + 1) < totalPay t)) = true := by decide

/-- Size of the subsidy drops in cents (≈ € 52.50, € 53.20, € 49.00, € 66.50, € 98.00). Not a
finding. -/
theorem insularity_subsidy_drops :
    [euro 750, euro 920, euro 1400, euro 1900, euro 2800].map
      (fun t => (insularitySubsidy t (fullYearBase t) - insularitySubsidy (t+1) (fullYearBase (t+1))) / 100000)
      = [5249, 5320, 4899, 6649, 9799] := by decide

/-- Not a finding, because art. 69 n.º 2 gives the € 140 minimum only to brackets a) to c): just
above € 1 900 the subsidy is ≈ € 133. -/
theorem insularity_e_below_floor :
    insularitySubsidy (euro 1900 + 1) (fullYearBase (euro 1900 + 1)) < euro 140 * 100000 := by decide

/-- Source: DLR 42-A/2016/M [decreto] art. 59 n.º 9 a) to f) (vigor 2016-12-30). The 2017 rate table. -/
def insularityRate2017 (monthly : Cents) : Rate :=
  if monthly ≤ euro 750 then 2000
  else if monthly ≤ euro 920 then 1500
  else if monthly ≤ euro 1400 then 1000
  else if monthly ≤ euro 1900 then 750
  else if monthly ≤ euro 2800 then 500
  else 250

/-- The 2022 table repeats the 2017 table. -/
theorem insularity_same_as_2017 (m : Cents) : insularityRate m = insularityRate2017 m := rfl

/-! ## Art. 87 — rent arrears -/

/-- Source: DLR 28-A/2021/M [decreto] art. 87 n.º 2 (vigor 1900-01-01). The contracting public entity must start
extrajudicial or judicial collection when payment is more than 90 days overdue and no voluntary settlement was
agreed. -/
def art87_mustCollect (daysOverdue : Nat) (settlementAgreed : Bool) : Bool :=
  decide (90 < daysOverdue) && !settlementAgreed

/-- Source: DLR 28-A/2021/M [decreto] art. 87 n.º 3 (vigor 1900-01-01). Information to the property department is
quarterly: reports per year. -/
def art87_reportsPerYear : Nat := 4

/-! ## Art. 90 — treasury balances -/

/-- Source: DLR 28-A/2021/M [decreto] art. 90 (vigor 1900-01-01). Deadline to restore consigned balances used. -/
def art90_restoreBy : Date := ⟨2022, 12, 31⟩

/-- Source: DLR 28-A/2021/M [decreto] art. 90 (vigor 1900-01-01). Use of bank and treasury balances is lawful only
exceptionally, for public interest and with no delay in handing funds to third parties; consigned balances must be
restored by the end of 2022. -/
def art90_useOk (publicInterest delaysThirdParties consigned : Bool) (restored : Option Date) : Bool :=
  publicInterest && !delaysThirdParties &&
  (!consigned || match restored with | some d => decide (d ≤ art90_restoreBy) | none => false)

end Law.Acts.DLR_28_A_2021_M.P013
