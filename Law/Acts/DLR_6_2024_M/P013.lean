import Law.Common
import Law.IRS.Rates

/-!
# Madeira Regional Budget 2024 (DLR 6/2024/M), batch 013: debt, tax differentials, freezes, spending powers, staff

## Articles formalized
DLR 6/2024/M arts. 3 (OPRAM contract extension), 5 (contratos-programa with municipalities), 7 (net-debt ceiling),
8 (loan ceiling), 10 (debt of public entities), 11 (active treasury operations), 18 (regional IRS table and
liberatory-rate reduction), 19 (regional IRC rates), 23 (CFI-RAM amendments), 27 (cativações), 28 (saldos de gerência),
31, 32, 33, 36 (spending powers), 38 (subsidies), 45 (health contratos-programa), 52 (Portal da Transparência),
53, 54 (holidays), 55 (extension of mobility), 57 (prior opinion / communication of staff acts), 61 (teachers'
caducity compensation), 62 (incentive for doctors in shortage specialties).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`), written `Int`. Judgment calls ("casos excecionais e
  devidamente justificados", "situações devidamente justificadas") are named `Bool` inputs. Amounts fixed by other
  acts (the State-Budget net-debt amount in art. 7, the n.º 5 IRC rate of DLR 2/2001/M, the national CIRS/CIRC rates)
  are parameters.
* Art. 3 n.º 2 "prorrogados até 31 de dezembro de 2024": a contract already ending later is not shortened.
* Art. 7 n.º 2 says "números anteriores" but the article has only one previous number: drafting slip, no effect.
* Art. 10: n.º 2 and n.º 3 can apply cumulatively (a SERAM company outside the general government with negative equity
  borrowing from a bank for more than one year needs both the authorisation and the favourable opinion,
  `art10_cumulative`). Read as cumulative requirements, not a conflict.
* Art. 18: the table is encoded with `Law.IRS.Schedule` (column A, marginal) and `Law.IRS.Row` (column B).
  Art. 121 n.º 3 (read from the DB) defers the 30 % liberatory-rate reduction to 1 January 2025; before that date the
  rule is the previous wording of DLR 3/2001/M, not in this batch (`none`). Art. 121 n.º 3 also defers "the 30 %
  differential to the IRC liberatory rates" (art. 19); which IRC rates are "liberatórias" is not said, so the IRC
  rates are modelled without a start date.
* Art. 19 art. 3 n.º 1: alíneas d), h), i) of CIRC art. 87 n.º 4 are set at 35 % whatever the national rate.
* Art. 23 / CFI art. 11 n.º 8 a): "aumento líquido" read as strictly more workers than the 12-month average.
* Art. 28 n.º 1: "último dia útil de fevereiro de 2025" is 28 February 2025, a Friday (`art28_deadline_friday`);
  holidays are not modelled (none is assumed on that day).
* Art. 32 n.º 2: the 10 % is of the initial competence limit, so a body can end up authorising up to 110 % of its
  limit (`art32_total_over_limit`). Art. 32 n.º 3 sends larger extras to "a entidade que, nos termos do n.º 1, detém a
  competência" for the total; n.º 1 names nobody above € 300 000 (`art32_noBodyAbove`): left as `none`, note only
  (the general powers of art. 31 are outside n.º 3's reference).
* Art. 52: entry into force 30 July 2024 (art. 121 n.º 1, day after publication on 29 July 2024 per the DB header);
  six months end on 30 January 2025.
* Art. 55: n.º 1 says "podem ser prorrogadas" but n.º 3 makes the extension automatic unless expressly opposed;
  read as automatic. The worker's opposition counts only where his agreement was needed for the constitution.
* Art. 61: "31 de dezembro do ano letivo seguinte" read as the 31 December falling in the next school year, i.e. of
  the calendar year in which that school year starts; payment from the next 1 January (n.º 2), the day after.

## Findings
None.

## Notes (not findings)
* `art18_cliff_at_first_limit`, `art18_colB_below_marginal`, `art18_colB_gap_bound`: in the table of
  art. 18 (new art. 2 of DLR 3/2001/M), column B of the first bracket is 9,275 % while column A is
  9,28 %. Reading n.º 1 alone as fixing the tax up to € 7 703 (n.º 2 applies only "quando superior a
  € 7 703"), the tax at € 7 703,01 is lower than at € 7 703,00, by about € 0,39. Every column-B rate
  is below the exact column-A average at its limit, so n.º 2 gives less tax than the marginal
  reading of column A, by up to € 0,87. This is not a finding: DLR 2/2025/M art. 17 replaced this
  table (read from the DB), and in the new one the first bracket («Até 8 059») has the same rate in
  both columns, 9,10 %.

## Left out
Purely organisational parts: art. 3 n.os 1 and 3, art. 5 n.º 1 (authorisation turning on "casos excecionais"),
art. 27 n.os 5 to 8 (discretionary freezes / unfreezes), art. 38 n.os 1 to 5, 7 to 9, 15, 16 (purposes of support),
art. 52 n.os 1, 3 to 5, art. 57 n.os 5 and 6 (amounts fixed by other acts), art. 62 n.os 2, 3 (amount left to a
despacho).
-/

namespace Law.Acts.DLR_6_2024_M.P013

open Law Law.IRS

/-! ## Art. 3 — OPRAM -/

/-- Source: DLR 6/2024/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Extension date of OPRAM contratos-programa. -/
def opramExtension : Date := ⟨2024, 12, 31⟩

/-- Source: DLR 6/2024/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). End date of an OPRAM contrato-programa: if not
fully executed it is automatically extended to 31 December 2024 (never shortened). -/
def opramContractEnd (originalEnd : Date) (fullyExecuted : Bool) : Date :=
  if fullyExecuted then originalEnd
  else if originalEnd < opramExtension then opramExtension else originalEnd

theorem opramContractEnd_ge (e : Date) (f : Bool) : e ≤ opramContractEnd e f := by
  unfold opramContractEnd
  show e.key ≤ _
  split
  · exact Nat.le_refl _
  · split
    · rename_i h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-! ## Art. 5 — contratos-programa with municipalities -/

/-- Source: DLR 6/2024/M [decreto] art. 5 n.º 2 (vigor 1900-01-01). A contrato-programa under DLR 6/2005/M signed
before 2024 and not ended by the end of 2023 stays in force in 2024 without further formalities. -/
def art5_continues (signed term : Date) : Bool :=
  decide (signed.y < 2024) && decide ((⟨2023, 12, 31⟩ : Date) < term)

/-- Source: DLR 6/2024/M [decreto] art. 5 n.º 2 (vigor 1900-01-01). The only formality kept: the new schedule and
financial reprogramming for 2024 of the charges not borne by the 2023 Budget. -/
def art5_needsReprogramming (signed term : Date) (unpaid2023 : Int) : Bool :=
  art5_continues signed term && decide (0 < unpaid2023)

/-! ## Arts. 7 and 8 — debt -/

/-- Source: DLR 6/2024/M [decreto] art. 7 n.º 1, n.º 2 (vigor 1900-01-01). Ceiling on the increase of regional net
debt: the amount resulting from the State Budget law plus balances foreseen and unused up to the end of 2023. -/
def art7_ceiling (stateBudgetAmount unusedBalances2023 : Int) : Int :=
  stateBudgetAmount + unusedBalances2023

/-- Source: DLR 6/2024/M [decreto] art. 8 (vigor 1900-01-01). Inputs a) to d). -/
structure Art8Inputs where
  netDebtIncrease : Int   -- a) resulting from art. 7
  regularisation : Int    -- b) overdue debts and liabilities, incl. debt substitution
  amortisations : Int     -- c) amortisations made during the year
  otherReductions : Int   -- d) other debt-reducing operations, at market acquisition cost

/-- Source: DLR 6/2024/M [decreto] art. 8 (vigor 1900-01-01). Loan ceiling: sum of a) to d). -/
def art8_ceiling (i : Art8Inputs) : Int :=
  i.netDebtIncrease + i.regularisation + i.amortisations + i.otherReductions

/-- Source: DLR 6/2024/M [decreto] art. 8 (vigor 1900-01-01). A loan is authorised if within the ceiling and with a
term of at most 50 years. -/
def art8_loanAuthorised (i : Art8Inputs) (amount termYears : Int) : Bool :=
  decide (amount ≤ art8_ceiling i) && decide (termYears ≤ 50)

/-- With a) taken at the art. 7 ceiling and b)–d) nonnegative, borrowing may exceed the net-debt increase. -/
theorem art8_ge_art7 (sb ub b c d : Int) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    art7_ceiling sb ub ≤ art8_ceiling ⟨art7_ceiling sb ub, b, c, d⟩ := by
  unfold art8_ceiling; simp only; omega

/-! ## Art. 10 — debt of public entities -/

/-- Source: DLR 6/2024/M [decreto] art. 10 (vigor 1900-01-01). The entity. -/
structure Art10Entity where
  inGeneralGov : Bool     -- in the general government universe, national accounts
  seram : Bool            -- company of the Madeira public business sector
  isPublic : Bool         -- public entity
  negativeEquity : Bool   -- negative equity on an annual basis

/-- Source: DLR 6/2024/M [decreto] art. 10 (vigor 1900-01-01). The operation. -/
structure Art10Op where
  derivative : Bool
  creditInstitution : Bool
  termMonths : Nat

/-- Source: DLR 6/2024/M [decreto] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). Prior authorisation of the finance member
needed. -/
def art10_needsAuthorisation (e : Art10Entity) (o : Art10Op) : Bool :=
  e.inGeneralGov ||
  (e.seram && !e.inGeneralGov && e.negativeEquity && !o.derivative && o.creditInstitution)

/-- Source: DLR 6/2024/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Prior favourable opinion needed: public entities
outside the general government, financing over one year or derivatives. -/
def art10_needsOpinion (e : Art10Entity) (o : Art10Op) : Bool :=
  e.isPublic && !e.inGeneralGov && (o.derivative || decide (12 < o.termMonths))

/-- Source: DLR 6/2024/M [decreto] art. 10 n.º 4 (vigor 1900-01-01). The act is effective only if every required
control was obtained; otherwise it is ineffective. -/
def art10_effective (e : Art10Entity) (o : Art10Op) (gotAuthorisation gotOpinion : Bool) : Bool :=
  (!art10_needsAuthorisation e o || gotAuthorisation) && (!art10_needsOpinion e o || gotOpinion)

/-- n.º 2 and n.º 3 apply together to a loss-making SERAM company borrowing long-term from a bank. -/
theorem art10_cumulative :
    let e : Art10Entity := ⟨false, true, true, true⟩
    let o : Art10Op := ⟨false, true, 24⟩
    art10_needsAuthorisation e o = true ∧ art10_needsOpinion e o = true ∧
    art10_effective e o true false = false := by decide

/-! ## Art. 11 — active operations -/

/-- Source: DLR 6/2024/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Ceiling of 225 million euros, in cents. -/
def art11_ceiling : Int := 22500000000

/-- Source: DLR 6/2024/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). An active operation. -/
structure Art11Op where
  principal : Int
  capitalisedInterest : Int
  treasuryOrRestructuring : Bool   -- aplicações de tesouraria, reestruturações ou consolidações de créditos

/-- Source: DLR 6/2024/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Amount counted against the ceiling. -/
def art11_counted (o : Art11Op) : Int :=
  if o.treasuryOrRestructuring then 0 else o.principal + o.capitalisedInterest

/-- Source: DLR 6/2024/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). The operations of the year are within the
authorisation. -/
def art11_within (ops : List Art11Op) : Bool :=
  decide ((ops.map art11_counted).foldl (· + ·) 0 ≤ art11_ceiling)

/-! ## Art. 18 — regional IRS -/

/-- Column A (marginal rates) of the regional table, limits in cents.
Source: DLR 6/2024/M [decreto] art. 18 (vigor 1900-01-01). New art. 2 n.º 1 of DLR 3/2001/M, column A. -/
def art18A : Schedule :=
  ⟨[(770300, 9280), (1162300, 12600), (1647200, 16100), (2132100, 18200),
    (2714600, 22930), (3979100, 33670), (5199700, 42200), (8119900, 43650)], 47520⟩

theorem art18A_sorted : Sorted 0 art18A.brackets := by simp [Sorted, art18A]
theorem art18A_ratesUp : RatesUp 0 art18A.brackets art18A.top := by simp [RatesUp, art18A]

/-- Column A alone (marginal method) is monotone. -/
theorem art18A_mono {x y : Int} (h : x ≤ y) : art18A.tax x ≤ art18A.tax y :=
  art18A.tax_mono art18A_sorted art18A_ratesUp h

/-- Source: DLR 6/2024/M [decreto] art. 18 (vigor 1900-01-01). New art. 2 n.º 1 of DLR 3/2001/M: limit, column B of
that bracket, column A of the next bracket. -/
def art18Rows : List Row :=
  [⟨770300, 9275, 12600⟩, ⟨1162300, 10396, 16100⟩, ⟨1647200, 12075, 18200⟩,
   ⟨2132100, 13468, 22930⟩, ⟨2714600, 15498, 33670⟩, ⟨3979100, 21272, 42200⟩,
   ⟨5199700, 26185, 43650⟩, ⟨8119900, 32466, 47520⟩]

/-- Source: DLR 6/2024/M [decreto] art. 18 (vigor 1900-01-01). New art. 2 n.º 1 and n.º 2 of DLR 3/2001/M: up to
€ 7 703 the first-bracket rate; above, column B of the largest bracket fitting plus column A of the next bracket on the
excess. In units of 10⁻⁵ cent. -/
def art18Tax (x : Int) : Int :=
  if 770300 < x then
    match largestFit art18Rows x with
    | some r => r.avg * r.lim + r.next * (x - r.lim)
    | none => 9280 * x
  else 9280 * x

/-- One cent above € 7 703 the tax falls (column B 9,275 % vs column A 9,28 %). Not a finding,
because DLR 2/2025/M art. 17 replaced this table and the two columns of the first bracket are now
equal. -/
theorem art18_cliff_at_first_limit : art18Tax 770301 < art18Tax 770300 := by decide

/-- In this table, since replaced by DLR 2/2025/M art. 17, every column-B rate is below the exact
column-A average at its limit. Not a finding. -/
theorem art18_colB_below_marginal :
    art18Rows.all (fun r => decide (r.avg * r.lim < art18A.tax r.lim)) = true := by decide

/-- The shortfall at each limit is under € 0,87 (87 cents = 8 700 000 units of 10⁻⁵ cent). -/
theorem art18_colB_gap_bound :
    art18Rows.all (fun r => decide (art18A.tax r.lim - r.avg * r.lim ≤ 8700000)) = true := by decide

/-- Source: DLR 6/2024/M [decreto] art. 121 n.º 3 (vigor 1900-01-01). The 30 % differential on liberatory rates
applies from 1 January 2025. -/
def liberatoryStart : Date := ⟨2025, 1, 1⟩

/-- Source: DLR 6/2024/M [decreto] art. 18 (vigor 1900-01-01). New art. 4 n.º 1 of DLR 3/2001/M: CIRS art. 71
liberatory rates reduced by 30 %, except those of art. 71 n.º 17; `none` before 1 January 2025 (previous wording). -/
def art18_liberatory (nationalRate : Int) (isN17 : Bool) (d : Date) : Option Int :=
  if d < liberatoryStart then none
  else if isN17 then some nationalRate else some (nationalRate * 70 / 100)

/-! ## Art. 19 — regional IRC -/

/-- Source: DLR 6/2024/M [decreto] art. 19 (vigor 1900-01-01). New art. 2 n.º 8 of DLR 2/2001/M: the n.º 5 rate is
reduced to 8,75 % for qualified startups meeting art. 2 n.º 1 f) of Lei 21/2023 (de minimis, n.º 6, as a `Bool`). -/
def art19_n5Rate (n5Rate : Int) (startup alineaF deMinimisOk : Bool) : Option Int :=
  if !deMinimisOk then none
  else if startup && alineaF then some 8750 else some n5Rate

/-- Source: DLR 6/2024/M [decreto] art. 19 (vigor 1900-01-01). Alínea of CIRC art. 87 n.º 4. -/
inductive Art87n4 | d | h | i | other
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 19 (vigor 1900-01-01). New art. 3 n.º 1 of DLR 2/2001/M: CIRC art. 87 n.º 4
rates reduced by 30 %, alíneas d), h), i) kept at 35 %. -/
def art19_rate87n4 (al : Art87n4) (nationalRate : Int) : Int :=
  match al with
  | .other => nationalRate * 70 / 100
  | _ => 35000

/-- Source: DLR 6/2024/M [decreto] art. 19 (vigor 1900-01-01). New art. 3 n.º 2 of DLR 2/2001/M: CIRC art. 94
withholding rates reduced by 30 %, except income taxed at 35 %. -/
def art19_withholding (nationalRate : Int) : Int :=
  if nationalRate = 35000 then 35000 else nationalRate * 70 / 100

/-- The withholding reduction never raises a rate. -/
theorem art19_withholding_le (r : Int) (h : 0 ≤ r) : art19_withholding r ≤ r := by
  unfold art19_withholding; split <;> omega

/-! ## Art. 23 — CFI-RAM -/

/-- Source: DLR 6/2024/M [decreto] art. 23 (vigor 1900-01-01). CFI-RAM art. 11 n.º 1 d): a combination of a), b), c)
may not exceed the highest of the three. -/
def cfi11_combinationCap (a b c : Int) : Int := max a (max b c)

/-- Source: DLR 6/2024/M [decreto] art. 23 (vigor 1900-01-01). CFI-RAM art. 11 n.º 9: maintenance period of each job,
3 years for SMEs / small mid caps, otherwise 5 (n.º 8 c)). -/
def cfi11_maintenanceYears (smeOrSmallMidCap : Bool) : Nat := if smeOrSmallMidCap then 3 else 5

/-- Source: DLR 6/2024/M [decreto] art. 23 (vigor 1900-01-01). CFI-RAM art. 11 n.º 8: conditions when salary costs
are relevant applications: net increase of workers over the 12-month average, each post filled within 3 years of the
end of the works, and kept for the n.º 8 c) / n.º 9 period from first filling. -/
def cfi11_jobConditions (workers avg12 : Nat) (yearsToFill yearsKept : Nat) (sme : Bool) : Bool :=
  decide (avg12 < workers) && decide (yearsToFill ≤ 3) && decide (cfi11_maintenanceYears sme ≤ yearsKept)

/-- Source: DLR 6/2024/M [decreto] art. 23 (vigor 1900-01-01). CFI-RAM art. 13 n.º 3: the regime under which level-7+
staff costs count, in the order art. 11, art. 22, art. 37 (first regime the taxpayer enjoys). -/
def cfi13_regime (uses11 uses22 uses37 : Bool) : Option Nat :=
  if uses11 then some 11 else if uses22 then some 22 else if uses37 then some 37 else none

/-- Source: DLR 6/2024/M [decreto] art. 23 (vigor 1900-01-01). CFI-RAM art. 22 n.º 3: for non-SMEs, applications b)
and c) may not exceed 50 % of the relevant applications. -/
def cfi22_capOk (sme : Bool) (bPlusC total : Int) : Bool :=
  sme || decide (2 * bPlusC ≤ total)

/-- Source: DLR 6/2024/M [decreto] art. 23 (vigor 1900-01-01). CFI-RAM art. 22 n.º 7: in art. 107(3)(c) TFEU regions
non-SMEs benefit only for a new economic activity. -/
def cfi22_eligible (sme inRegion107c newActivity : Bool) : Bool :=
  sme || !inRegion107c || newActivity

/-! ## Art. 27 — cativações -/

/-- Source: DLR 6/2024/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Budget headings, with their exceptions. -/
inductive Art27Heading
  | overtime                                            -- a)
  | otherAllowances (insularity : Bool)                 -- b)
  | goodsServices                                       -- c)
  | currentTransfers (sfaStaffOrHealth : Bool)          -- d)
  | subsidies (concessions : Bool)                      -- e)
  | capitalGoods                                        -- f)
  | capitalTransfers (cofinanced : Bool)                -- g)
  | cofinancedNoApproval                                -- h)
  | other

/-- Source: DLR 6/2024/M [decreto] art. 27 n.º 1, n.º 3 (vigor 1900-01-01). Freeze rate in milli-percent; c) does not
apply to SESARAM. -/
def art27_rate (h : Art27Heading) (sesaram : Bool) : Int :=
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

/-- Source: DLR 6/2024/M [decreto] art. 27 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Amount frozen (10⁻⁵ cent): nothing
for allocations exempt under n.º 2 a) to m), nor for co-financed allocations once the application is approved. -/
def art27_frozen (h : Art27Heading) (sesaram exemptN2 approved : Bool) (allocation : Int) : Int :=
  if exemptN2 then 0
  else match h with
    | .cofinancedNoApproval => if approved then 0 else allocation * 50000
    | _ => allocation * art27_rate h sesaram

theorem art27_rate_le_half (h : Art27Heading) (s : Bool) : art27_rate h s ≤ 50000 := by
  cases h <;> simp only [art27_rate] <;> (try split) <;> decide

/-! ## Art. 28 — saldos de gerência -/

/-- Source: DLR 6/2024/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Last working day of February 2025. -/
def art28_deliveryDeadline : Date := ⟨2025, 2, 28⟩

/-- Source: DLR 6/2024/M [decreto] art. 28 n.º 2 (vigor 1900-01-01). Deadline for the request of dispensation. -/
def art28_requestDeadline : Date := ⟨2025, 1, 31⟩

theorem art28_deadline_friday : Date.weekday art28_deliveryDeadline = 4 := by decide

/-- Source: DLR 6/2024/M [decreto] art. 28 n.º 2 (vigor 1900-01-01). Dispensation: justified, requested in time and
granted by the finance member. -/
def art28_dispensed (justified granted : Bool) (requested : Date) : Bool :=
  justified && granted && decide (requested ≤ art28_requestDeadline)

/-- Source: DLR 6/2024/M [decreto] art. 28 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Whether an SFA must hand its
own-revenue balances to the regional Treasury: not for general-government entities (n.º 4), not if dispensed. -/
def art28_mustDeliver (inGeneralGov dispensed : Bool) : Bool := !inGeneralGov && !dispensed

/-- Source: DLR 6/2024/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Delivery on time. -/
def art28_onTime (delivered : Date) : Bool := decide (delivered ≤ art28_deliveryDeadline)

theorem art28_request_before_delivery : art28_requestDeadline < art28_deliveryDeadline := by decide

/-! ## Arts. 31, 32, 33, 36 — spending powers -/

/-- Source: DLR 6/2024/M [decreto] art. 31 n.º 1 (vigor 1900-01-01). Authorities. -/
inductive Art31Authority | director | sfaBoard | secretary | president | council
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 31 n.º 1 (vigor 1900-01-01). Limit in cents (`none` = unlimited). -/
def art31_limit : Art31Authority → Option Int
  | .director => some 10000000
  | .sfaBoard => some 20000000
  | .secretary => some 375000000
  | .president => some 750000000
  | .council => none

/-- Source: DLR 6/2024/M [decreto] art. 31 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Competence in public procurement;
`none` = article not applicable (public companies in the general government; PRR limits fixed otherwise). -/
def art31_competent (a : Art31Authority) (amount : Int) (ggCompany prr : Bool) : Option Bool :=
  if ggCompany || prr then none
  else some (match art31_limit a with | none => true | some l => decide (amount ≤ l))

/-- Source: DLR 6/2024/M [decreto] art. 32 n.º 1 (vigor 1900-01-01). Bodies and limits (cents) for expenses in
approved activity plans. -/
inductive Art32Body | director | sfaBoard
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 32 n.º 1 (vigor 1900-01-01). -/
def art32_limit : Art32Body → Int
  | .director => 15000000
  | .sfaBoard => 30000000

/-- Source: DLR 6/2024/M [decreto] art. 32 n.º 2, n.º 3 (vigor 1900-01-01). Who authorises extras (alterations,
variants, price revisions, additional contracts) after an initial authorisation by `b`: `b` itself while their total
cost is at most 10 % of its limit; otherwise the n.º 1 body competent for the total (`none` if none is). -/
def art32_extrasAuthority (b : Art32Body) (initial extras : Int) : Option Art32Body :=
  if 10 * extras ≤ art32_limit b then some b
  else if initial + extras ≤ art32_limit .director then some .director
  else if initial + extras ≤ art32_limit .sfaBoard then some .sfaBoard
  else none

/-- A director can end up authorising 110 % of its limit. -/
theorem art32_total_over_limit :
    art32_extrasAuthority .director 15000000 1500000 = some .director ∧
    art32_limit .director < 15000000 + 1500000 := by decide

/-- Above € 300 000 in total, n.º 1 names no body for n.º 3. -/
theorem art32_noBodyAbove (b : Art32Body) (i e : Int) (h1 : art32_limit b < 10 * e)
    (h2 : 30000000 < i + e) : art32_extrasAuthority b i e = none := by
  unfold art32_extrasAuthority art32_limit at *
  cases b <;> simp only at * <;> rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

/-- Source: DLR 6/2024/M [decreto] art. 33 n.º 2 (vigor 1900-01-01). Authorities for multi-year plan expenses. -/
inductive Art33Authority | director | sfaBoard | presidentOrSecretary
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 33 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). A multi-year expense is validly
authorised: prior authorisation of the finance member, then within the n.º 2 limit (€ 500 000 / € 1 000 000 /
unlimited). Under n.º 4, an entity without arrears acting on own or EU co-financing revenue, or housing support funded
by multi-year instruments, decides by its own board. -/
def art33_authorised (a : Art33Authority) (amount : Int) (financePrior : Bool)
    (noArrears ownOrEuOrHousing : Bool) : Bool :=
  (noArrears && ownOrEuOrHousing) ||
  (financePrior && match a with
    | .director => decide (amount ≤ 50000000)
    | .sfaBoard => decide (amount ≤ 100000000)
    | .presidentOrSecretary => true)

/-- Source: DLR 6/2024/M [decreto] art. 36 (vigor 1900-01-01). Entity type. -/
inductive Art36Entity | sesaram | issm | other
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 36 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Commitments above € 300 000 need
the finance member's prior authorisation; SESARAM is dispensed up to € 500 000; ISSM and PRR projects are excluded. -/
def art36_needsPrior (e : Art36Entity) (prr : Bool) (amount : Int) : Bool :=
  if prr then false
  else match e with
    | .issm => false
    | .sesaram => decide (50000000 < amount)
    | .other => decide (30000000 < amount)

theorem art36_sesaram_subset (a : Int) :
    art36_needsPrior .sesaram false a = true → art36_needsPrior .other false a = true := by
  intro h; simp [art36_needsPrior] at h ⊢; omega

/-! ## Art. 38 — subsidies -/

/-- Source: DLR 6/2024/M [decreto] art. 38 n.º 1 d) (vigor 1900-01-01). Housing support for persons with disability
or incapacity of at least 60 % (in percent). -/
def art38_disabilityEligible (incapacityPct : Nat) : Bool := decide (60 ≤ incapacityPct)

/-- Source: DLR 6/2024/M [decreto] art. 38 n.º 6 (vigor 1900-01-01). Interest subsidy at most the DL 359/89
reference rate. -/
def art38_bonusOk (bonus referenceRate : Int) : Bool := decide (bonus ≤ referenceRate)

/-- Source: DLR 6/2024/M [decreto] art. 38 n.º 10 (vigor 1900-01-01). Amount retained when the beneficiary owes the
Region: up to the amount owed. -/
def art38_retained (support owed : Int) : Int := max 0 (min support owed)

/-- Source: DLR 6/2024/M [decreto] art. 38 n.º 11 to n.º 14 (vigor 1900-01-01). A grant. -/
structure Art38Grant where
  quantified : Bool
  councilResolution : Bool
  financeOpinion : Bool
  communicated : Bool
  contract : Bool              -- n.º 10, not required for credit lines
  creditLine : Bool
  amount : Int
  previous : Option Int        -- earlier amount, same purpose, same entity
  pradWithinCap : Bool         -- PRAD support within the portaria maxima

/-- Source: DLR 6/2024/M [decreto] art. 38 n.º 12 (vigor 1900-01-01). Dispensation of the finance opinion. -/
def art38_opinionDispensed (g : Art38Grant) : Bool :=
  (match g.previous with | some p => decide (g.amount ≤ p) | none => false) || g.pradWithinCap

/-- Source: DLR 6/2024/M [decreto] art. 38 n.º 10, n.º 11, n.º 13, n.º 14 (vigor 1900-01-01). Valid grant: quantified,
council resolution, favourable opinion or (if dispensed) prior communication, and contrato-programa unless a credit
line; otherwise null. -/
def art38_valid (g : Art38Grant) : Bool :=
  g.quantified && g.councilResolution &&
  (if art38_opinionDispensed g then g.communicated else g.financeOpinion) &&
  (g.creditLine || g.contract)

/-! ## Art. 45 — health contratos-programa -/

/-- Source: DLR 6/2024/M [decreto] art. 45 n.º 1, n.º 2 (vigor 1900-01-01). RRCCI contratos-programa: prior favourable
finance opinion, multi-year charges at most three years. -/
def art45_ok (financeOpinion : Bool) (years : Nat) : Bool := financeOpinion && decide (years ≤ 3)

/-- Source: DLR 6/2024/M [decreto] art. 45 n.º 2 (vigor 1900-01-01). Effective from signature. -/
def art45_effectiveFrom (signature : Date) : Date := signature

/-! ## Art. 52 — Portal da Transparência -/

/-- Source: DLR 6/2024/M [decreto] art. 121 n.º 1 (vigor 1900-01-01). Entry into force: day after publication
(29 July 2024). -/
def entryIntoForce : Date := ⟨2024, 7, 30⟩

/-- Source: DLR 6/2024/M [decreto] art. 52 n.º 2 (vigor 1900-01-01). IDR must make the portal operational within six
months of entry into force. -/
def art52_deadline : Date := ⟨2025, 1, 30⟩

/-- Source: DLR 6/2024/M [decreto] art. 52 n.º 2 (vigor 1900-01-01). On time. -/
def art52_onTime (operational : Date) : Bool := decide (operational ≤ art52_deadline)

theorem art52_deadline_eq : Date.addDays entryIntoForce 184 = art52_deadline := by decide +kernel

/-! ## Arts. 53, 54 — holidays -/

/-- Source: DLR 6/2024/M [decreto] art. 53 n.º 1, n.º 2 (vigor 1900-01-01). Holidays accrued in 2023 and not taken may
be taken by agreement until 31 December 2024; they lapse afterwards. -/
def art53_mayTake (accruedYear : Nat) (agreement : Bool) (d : Date) : Bool :=
  decide (accruedYear = 2023) && agreement && decide (d ≤ ⟨2024, 12, 31⟩)

/-- Source: DLR 6/2024/M [decreto] art. 54 (vigor 1900-01-01). Kinds of SRS holiday days. -/
inductive Art54Kind | accrued2022 | accrued2023 | recognisedDLR23_2023
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 54 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Last day to take them. -/
def art54_deadline : Art54Kind → Date
  | .accrued2022 => ⟨2024, 12, 31⟩
  | .accrued2023 => ⟨2024, 12, 31⟩
  | .recognisedDLR23_2023 => ⟨2025, 4, 30⟩

/-- Source: DLR 6/2024/M [decreto] art. 54 n.º 2, n.º 4 (vigor 1900-01-01). May take by agreement, before the
deadline, safeguarding 10 consecutive working days (CT art. 241 n.º 8) for 2023 days. -/
def art54_mayTake (k : Art54Kind) (agreement : Bool) (d : Date) (consecutiveBlockKept : Bool) : Bool :=
  agreement && decide (d ≤ art54_deadline k) && (k != .accrued2023 || consecutiveBlockKept)

/-! ## Art. 55 — mobility -/

/-- Source: DLR 6/2024/M [decreto] art. 55 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Mobility / cession automatically
extended to 31 December 2024: existing at entry into force with maximum duration ending in 2024, or ending on
31 December 2023; unless the bodies, or the worker where his agreement was needed, expressly oppose. -/
def art55_extended (existingAtEIF : Bool) (maxEnd : Date) (bodiesOppose workerAgreementNeeded workerOpposes : Bool) :
    Bool :=
  let opposed := bodiesOppose || (workerAgreementNeeded && workerOpposes)
  !opposed && ((existingAtEIF && decide (maxEnd.y = 2024)) || decide (maxEnd = ⟨2023, 12, 31⟩))

/-- Source: DLR 6/2024/M [decreto] art. 55 n.º 1 (vigor 1900-01-01). New end date. -/
def art55_newEnd : Date := ⟨2024, 12, 31⟩

/-! ## Art. 57 — staff acts -/

/-- Source: DLR 6/2024/M [decreto] art. 57 n.º 1, n.º 2 (vigor 1900-01-01). Control required for an act. -/
inductive Art57Control | opinion | communication (socialBalance : Bool)
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 57 n.º 1 f) (vigor 1900-01-01). Cession of public interest into regional
bodies needs the opinion if it increases the cessionary's staff, unless for gestor público or managerial posts. -/
def art57_cessionNeedsOpinion (increasesStaff managerOrGestor : Bool) : Bool := increasesStaff && !managerOrGestor

/-- Source: DLR 6/2024/M [decreto] art. 57 n.º 3, n.º 4 (vigor 1900-01-01). The opinion can be given only with a prior
budget-cover declaration, unless the transfer of the remuneration (art. 26 n.º 3) is mandatory. -/
def art57_opinionAdmissible (budgetCover transferMandatory : Bool) : Bool := budgetCover || transferMandatory

/-- Source: DLR 6/2024/M [decreto] art. 57 n.º 7 (vigor 1900-01-01). Act null when the opinion or communication was
not observed, except the communication of social balances (n.º 2 d)). -/
def art57_null (c : Art57Control) (observed : Bool) : Bool :=
  !observed && match c with
    | .opinion => true
    | .communication sb => !sb

/-! ## Art. 61 — teachers' caducity compensation -/

/-- Source: DLR 6/2024/M [decreto] art. 61 n.º 1 (vigor 1900-01-01). Deadline for the new contract: 31 December of the
calendar year in which the next school year starts. -/
def art61_deadline (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart, 12, 31⟩

/-- Source: DLR 6/2024/M [decreto] art. 61 n.º 1, n.º 2 (vigor 1900-01-01). Compensation due (and payable only from
1 January after that deadline) unless a new contract is signed by the deadline. -/
def art61_compensationDue (nextSchoolYearStart : Nat) (newContract : Option Date) : Bool :=
  match newContract with
  | some c => !decide (c ≤ art61_deadline nextSchoolYearStart)
  | none => true

/-- Source: DLR 6/2024/M [decreto] art. 61 n.º 2 (vigor 1900-01-01). First payment date. -/
def art61_paymentFrom (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart + 1, 1, 1⟩

theorem art61_payment_after_deadline (s : Nat) : art61_deadline s < art61_paymentFrom s := by
  change (⟨s, 12, 31⟩ : Date).key < (⟨s + 1, 1, 1⟩ : Date).key
  simp only [Date.key]; omega

/-! ## Art. 62 — doctors in shortage specialties -/

/-- Source: DLR 6/2024/M [decreto] art. 62 (vigor 1900-01-01). A doctor's situation. -/
structure Art62Doctor where
  medicalCareer : Bool
  shortageSpecialty : Bool
  activeAtSESARAM : Bool
  exceptionalJustified : Bool
  weeklyRestKept : Bool
  otherShortageIncentive : Bool       -- another incentive for shortage areas
  otherIsDLR12_2020Art11 : Bool        -- that incentive is art. 11 of DLR 12/2020/M

/-- Source: DLR 6/2024/M [decreto] art. 62 n.º 1, n.º 4, n.º 6, n.º 7 (vigor 1900-01-01). Incentive due for medical
production beyond the normal hours (which include the legal urgent hours), until 31 December 2024; not cumulable with
other shortage incentives except art. 11 of DLR 12/2020/M. -/
def art62_due (doc : Art62Doctor) (d : Date) (hoursBeyondNormal : Nat) : Bool :=
  decide (d ≤ ⟨2024, 12, 31⟩) && doc.medicalCareer && doc.shortageSpecialty && doc.activeAtSESARAM &&
  doc.exceptionalJustified && doc.weeklyRestKept && decide (0 < hoursBeyondNormal) &&
  (!doc.otherShortageIncentive || doc.otherIsDLR12_2020Art11)

end Law.Acts.DLR_6_2024_M.P013
