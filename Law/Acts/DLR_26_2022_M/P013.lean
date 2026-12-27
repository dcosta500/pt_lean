import Law.Common

/-!
# Madeira Regional Budget 2023 (DLR 26/2022/M), batch 013: debt, freezes, spending powers, staff, insularity

## Articles formalized
DLR 26/2022/M arts. 3 (OPRAM contract extension), 7 (net-debt ceiling), 8 (loan ceiling), 10 (debt of public
entities), 11 (active treasury operations), 23 (cativações), 24 (saldos de gerência), 27, 28, 29, 32 (spending
powers), 43 (health contratos-programa), 49 (accrued holidays), 50 (extension of mobility), 52 (prior opinion /
communication of staff acts), 54 (teachers' caducity compensation), 55 (incentive for doctors in shortage
specialties), 58 (good-practice prize), 59 (QUAR common objectives), 62 (service-acquisition contracts),
65 (integration of workers of restructured entities), 67 (SITEPR information duty), 69 (insularity subsidy 2023),
89 (rents of regional leases and concessions).

## Modelling choices and readings
* Money in cents (`Int`), rates in milli-percent (`Law.Common`); products are in 10⁻⁵ cent. Judgment calls
  ("casos excecionais e devidamente fundamentados", "situações devidamente justificadas"), approvals, opinions and
  despachos are `Bool` inputs. Amounts fixed elsewhere (the State-Budget net-debt amount of art. 7, the points per
  position of the general career regime in art. 65) are parameters.
* The act is the 2023 budget; many rules are dated 2023 in their own text. The year is kept in the rule (as a date
  test) rather than triaged, as for the 2024 budget (DLR 6/2024/M).
* Art. 3 n.º 2: extension "até 31 de dezembro de 2023" applies only to contracts not fully executed because of
  COVID-19; a contract already ending later is not shortened.
* Art. 10: n.º 2 requires both the prior measures in the General Assembly (CSC art. 35) and the authorisation;
  n.º 2 and n.º 3 can apply cumulatively (`art10_cumulative`), read as cumulative requirements, not a conflict.
* Art. 24 n.º 1: "último dia útil de fevereiro de 2024" is 29 February 2024 (leap year), a Thursday
  (`art24_deadline_thursday`), a working day, so it does not move, nor does the 31 January 2024 of
  n.º 2, a Wednesday. Madeira regional and municipal holidays are not in the national calendar.
* Art. 28 n.º 2: the 10 % is of the initial competence limit, so a body can authorise up to 110 % of its limit
  (`art28_total_over_limit`). n.º 3 sends larger extras to the n.º 1 body competent for the total; n.º 1 names nobody
  above € 300 000 (`art28_noBodyAbove`): `none`, note only (the general powers of art. 27 are outside the
  reference).
* Art. 29 n.º 3: for ISSM the finance member's prior authorisation needs the favourable opinion of the sector member.
* Art. 49: "acumuladas ... prescrevendo apenas se não forem gozadas até final deste último ano": 2021 and 2022
  days may be taken until 31 December 2023, by agreement (n.º 3); for 2022 days the 10 consecutive working days stated
  in n.º 2 must be safeguarded.
* Art. 50: n.º 1 says "podem ser prorrogadas" but n.º 3 makes the extension automatic unless expressly opposed; read
  as automatic. The worker's opposition counts only where his agreement was needed.
* Art. 52: n.º 2 ("São ainda comunicados") is read within the 2023 frame of n.º 1. n.º 2 b) applies only to mobility
  "não ... já abrangida" by n.º 1 g); g) covers every mobility constituted in the regional administration services, so
  b) is never triggered (`art52_n2b_subsumed`): redundancy, note. n.º 7 makes null the acts done without the n.º 1
  or n.º 2 control, read literally including n.º 2 e) (social balances, which are not really acts): note.
  n.º 4 (transfer of the amount of art. 22 n.º 3), n.º 5 and n.º 6 (amounts fixed by other acts) are not modelled.
* Art. 54: "31 de dezembro do ano letivo seguinte" read as the 31 December falling in the next
  school year, i.e. of the calendar year in which that school year starts; payment from the next 1
  January (n.º 2). The date does not move from a Sunday or holiday, as n.º 2 pays from 1 January.
  The other reading passes the last day for signing the contract (CC art. 279 e)); 31 December 2023,
  for one, was a Sunday.
* Art. 62: same structure as the 2024 rule but the ceilings are the 2022 values with no margin. n.º 2 a) «sempre que
  a mesma contraparte preste mais do que um serviço» is read as qualifying only the aggregation; read literally as a
  condition of the whole of a), a single-service contract without a determinable unit price escapes n.º 2
  (`art62_readings_differ`). Noted, not a finding. n.º 2 and n.º 4 partition all contracts (`art62_n2_n4_partition`).
* Art. 69: the brackets use the worker's remuneration (`rem`, monthly, as the € 800 to € 2 800 thresholds suggest);
  the percentage applies to the annual base remuneration of the previous year including holiday and Christmas
  subsidies (DLR 42-A/2016/M art. 59 n.º 7, read from the DB), an input. The € 140 minimum covers a) to c) only, so a
  worker just above € 1 900 can get less than the minimum guaranteed up to € 1 400 (`insularity_e_below_minimum`,
  with annual base = 14 × monthly): ordinary bracket design, noted. The pro-rating by time served (n.º 4) is left to
  art. 59 and not modelled.

## Findings
None.

## Left out
Art. 3 n.os 1 and 3, art. 23 n.os 5, 6 and 8 (discretionary freezes / unfreezes, AL competence), art. 24 n.º 3
(reallocation of consigned balances, discretionary), art. 29 n.º 5 (PRR charges follow DLR 2/2022/M), art. 55 n.os 2,
3 (amount left to a despacho), art. 58 n.os 1 to 3 and 5, art. 59 n.os 1 and 3, art. 62 n.º 11, art. 65 n.º 8,
art. 67 n.os 1, 2, 5, 6, art. 89 n.º 1 (competences without a decidable condition beyond what is encoded).
-/

namespace Law.Acts.DLR_26_2022_M.P013

open Law

/-! ## Art. 3 — OPRAM -/

/-- Source: DLR 26/2022/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Extension date of OPRAM contratos-programa. -/
def opramExtension : Date := ⟨2023, 12, 31⟩

/-- Source: DLR 26/2022/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). End date of an OPRAM contrato-programa: if not
fully executed because of COVID-19 it is automatically extended to 31 December 2023 (never shortened). -/
def opramContractEnd (originalEnd : Date) (fullyExecuted dueToCovid : Bool) : Date :=
  if fullyExecuted || !dueToCovid then originalEnd
  else if originalEnd < opramExtension then opramExtension else originalEnd

theorem opramContractEnd_ge (e : Date) (f c : Bool) : e ≤ opramContractEnd e f c := by
  unfold opramContractEnd
  show e.key ≤ _
  split
  · exact Nat.le_refl _
  · split
    · rename_i h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-! ## Arts. 7 and 8 — debt -/

/-- Source: DLR 26/2022/M [decreto] art. 7 n.º 1, n.º 2 (vigor 1900-01-01). Ceiling on the increase of regional net
debt: the amount resulting from the State Budget law plus balances foreseen and unused up to the end of 2022. -/
def art7_ceiling (stateBudgetAmount unusedBalances2022 : Int) : Int :=
  stateBudgetAmount + unusedBalances2022

/-- Source: DLR 26/2022/M [decreto] art. 8 (vigor 1900-01-01). Inputs a) to d). -/
structure Art8Inputs where
  netDebtIncrease : Int   -- a) resulting from art. 7
  regularisation : Int    -- b) overdue debts and liabilities, incl. debt substitution
  amortisations : Int     -- c) amortisations made during the year
  otherReductions : Int   -- d) other debt-reducing operations, at market acquisition cost

/-- Source: DLR 26/2022/M [decreto] art. 8 (vigor 1900-01-01). Loan ceiling: sum of a) to d). -/
def art8_ceiling (i : Art8Inputs) : Int :=
  i.netDebtIncrease + i.regularisation + i.amortisations + i.otherReductions

/-- Source: DLR 26/2022/M [decreto] art. 8 (vigor 1900-01-01). A loan is authorised if within the ceiling and with a
term of at most 50 years. -/
def art8_loanAuthorised (i : Art8Inputs) (amount termYears : Int) : Bool :=
  decide (amount ≤ art8_ceiling i) && decide (termYears ≤ 50)

/-- With a) at the art. 7 ceiling and b)–d) nonnegative, gross borrowing may exceed the net-debt increase. -/
theorem art8_ge_art7 (sb ub b c d : Int) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    art7_ceiling sb ub ≤ art8_ceiling ⟨art7_ceiling sb ub, b, c, d⟩ := by
  unfold art8_ceiling; simp only; omega

/-! ## Art. 10 — debt of public entities -/

/-- Source: DLR 26/2022/M [decreto] art. 10 (vigor 1900-01-01). The entity. -/
structure Art10Entity where
  inGeneralGov : Bool     -- in the general government universe, national accounts
  seram : Bool            -- company of the Madeira public business sector
  isPublic : Bool         -- public entity
  negativeEquity : Bool   -- negative equity on an annual basis

/-- Source: DLR 26/2022/M [decreto] art. 10 (vigor 1900-01-01). The operation. -/
structure Art10Op where
  derivative : Bool
  termMonths : Nat

/-- Source: DLR 26/2022/M [decreto] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). Prior authorisation of the finance member
needed: any financing or derivative of a general-government entity; financing of a loss-making SERAM company outside
the general government. -/
def art10_needsAuthorisation (e : Art10Entity) (o : Art10Op) : Bool :=
  e.inGeneralGov || (e.seram && !e.inGeneralGov && e.negativeEquity && !o.derivative)

/-- Source: DLR 26/2022/M [decreto] art. 10 n.º 2 (vigor 1900-01-01). Measures in the General Assembly to avoid the
breach of CSC art. 35 must be taken beforehand. -/
def art10_needsMeasures (e : Art10Entity) (o : Art10Op) : Bool :=
  e.seram && !e.inGeneralGov && e.negativeEquity && !o.derivative

/-- Source: DLR 26/2022/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Prior favourable opinion needed: public entities
outside the general government, financing over one year or derivatives. -/
def art10_needsOpinion (e : Art10Entity) (o : Art10Op) : Bool :=
  e.isPublic && !e.inGeneralGov && (o.derivative || decide (12 < o.termMonths))

/-- Source: DLR 26/2022/M [decreto] art. 10 n.º 4 (vigor 1900-01-01). The act is effective only if every required
control was obtained; otherwise it is ineffective. -/
def art10_effective (e : Art10Entity) (o : Art10Op) (gotAuthorisation gotOpinion tookMeasures : Bool) : Bool :=
  (!art10_needsAuthorisation e o || gotAuthorisation) && (!art10_needsOpinion e o || gotOpinion) &&
  (!art10_needsMeasures e o || tookMeasures)

/-- n.º 2 and n.º 3 apply together to a loss-making public SERAM company borrowing for two years. -/
theorem art10_cumulative :
    let e : Art10Entity := ⟨false, true, true, true⟩
    let o : Art10Op := ⟨false, 24⟩
    art10_needsAuthorisation e o = true ∧ art10_needsOpinion e o = true ∧
    art10_effective e o true false true = false ∧ art10_effective e o true true false = false := by decide

/-! ## Art. 11 — active operations -/

/-- Source: DLR 26/2022/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Ceiling of 200 million euros, in cents. -/
def art11_ceiling : Int := 20000000000

/-- Source: DLR 26/2022/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). An active operation. -/
structure Art11Op where
  principal : Int
  capitalisedInterest : Int
  treasuryOrRestructuring : Bool   -- aplicações de tesouraria, reestruturações ou consolidações de créditos

/-- Source: DLR 26/2022/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Amount counted against the ceiling (capitalised
interest included). -/
def art11_counted (o : Art11Op) : Int :=
  if o.treasuryOrRestructuring then 0 else o.principal + o.capitalisedInterest

/-- Source: DLR 26/2022/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). The operations of the year are within the
authorisation. -/
def art11_within (ops : List Art11Op) : Bool :=
  decide ((ops.map art11_counted).foldl (· + ·) 0 ≤ art11_ceiling)

/-! ## Art. 23 — cativações -/

/-- Source: DLR 26/2022/M [decreto] art. 23 n.º 1 (vigor 1900-01-01). Budget headings, with their exceptions. -/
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

/-- Source: DLR 26/2022/M [decreto] art. 23 n.º 1, n.º 3 (vigor 1900-01-01). Freeze rate in milli-percent; c) does
not apply to SESARAM. -/
def art23_rate (h : Art23Heading) (sesaram : Bool) : Int :=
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

/-- Source: DLR 26/2022/M [decreto] art. 23 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Amount frozen (10⁻⁵ cent):
nothing for allocations exempt under n.º 2 a) to m), nor for co-financed allocations once the application is
approved (automatic unfreezing). -/
def art23_frozen (h : Art23Heading) (sesaram exemptN2 approved : Bool) (allocation : Int) : Int :=
  if exemptN2 then 0
  else match h with
    | .cofinancedNoApproval => if approved then 0 else allocation * 50000
    | _ => allocation * art23_rate h sesaram

theorem art23_rate_le_half (h : Art23Heading) (s : Bool) : art23_rate h s ≤ 50000 := by
  cases h <;> simp only [art23_rate] <;> (try split) <;> decide

/-- Source: DLR 26/2022/M [decreto] art. 23 n.º 7 (vigor 1900-01-01). The finance member may freeze other headings in
substitution only if the global amount frozen is identical. -/
def art23_substitutionOk (frozenN1 frozenSubstitute : Int) : Bool := decide (frozenSubstitute = frozenN1)

/-! ## Art. 24 — saldos de gerência -/

/-- Source: DLR 26/2022/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). Last working day of February 2024. -/
def art24_deliveryDeadline : Date := ⟨2024, 2, 29⟩

/-- Source: DLR 26/2022/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Deadline for the request of dispensation. -/
def art24_requestDeadline : Date := ⟨2024, 1, 31⟩

theorem art24_deadline_thursday : Date.weekday art24_deliveryDeadline = 3 := by decide

/-- Source: DLR 26/2022/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Dispensation: justified, requested in time and
granted by the finance member. -/
def art24_dispensed (justified granted : Bool) (requested : Date) : Bool :=
  justified && granted && decide (requested ≤ art24_requestDeadline)

/-- Source: DLR 26/2022/M [decreto] art. 24 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Whether an SFA must hand its
own-revenue balances to the regional Treasury: not for general-government entities (n.º 4, which instead apply them
first to prior-year debts), not if dispensed. -/
def art24_mustDeliver (inGeneralGov dispensed : Bool) : Bool := !inGeneralGov && !dispensed

/-- Source: DLR 26/2022/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). Delivery on time. -/
def art24_onTime (delivered : Date) : Bool := decide (delivered ≤ art24_deliveryDeadline)

/-! ## Arts. 27, 28, 29, 32 — spending powers -/

/-- Source: DLR 26/2022/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Authorities. -/
inductive Art27Authority | director | sfaBoard | secretary | president | council
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Limit in cents (`none` = unlimited). -/
def art27_limit : Art27Authority → Option Int
  | .director => some 10000000
  | .sfaBoard => some 20000000
  | .secretary => some 375000000
  | .president => some 750000000
  | .council => none

/-- Source: DLR 26/2022/M [decreto] art. 27 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Competence in public procurement;
`none` = article not applicable (public companies in the general government; PRR limits may be fixed otherwise). -/
def art27_competent (a : Art27Authority) (amount : Int) (ggCompany prr : Bool) : Option Bool :=
  if ggCompany || prr then none
  else some (match art27_limit a with | none => true | some l => decide (amount ≤ l))

/-- Source: DLR 26/2022/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Bodies for expenses in approved activity
plans. -/
inductive Art28Body | director | sfaBoard
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Limits in cents. -/
def art28_limit : Art28Body → Int
  | .director => 15000000
  | .sfaBoard => 30000000

/-- Source: DLR 26/2022/M [decreto] art. 28 n.º 2, n.º 3 (vigor 1900-01-01). Who authorises extras (alterations,
variants, price revisions, additional contracts) after an initial authorisation by `b`: `b` itself while their total
cost is at most 10 % of its limit; otherwise the n.º 1 body competent for the total (`none` if none is). -/
def art28_extrasAuthority (b : Art28Body) (initial extras : Int) : Option Art28Body :=
  if 10 * extras ≤ art28_limit b then some b
  else if initial + extras ≤ art28_limit .director then some .director
  else if initial + extras ≤ art28_limit .sfaBoard then some .sfaBoard
  else none

/-- A director can end up authorising 110 % of its limit. -/
theorem art28_total_over_limit :
    art28_extrasAuthority .director 15000000 1500000 = some .director ∧
    art28_limit .director < 15000000 + 1500000 := by decide

/-- Above € 300 000 in total, n.º 1 names no body for n.º 3. -/
theorem art28_noBodyAbove (b : Art28Body) (i e : Int) (h1 : art28_limit b < 10 * e)
    (h2 : 30000000 < i + e) : art28_extrasAuthority b i e = none := by
  unfold art28_extrasAuthority art28_limit at *
  cases b <;> simp only at * <;> rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

/-- Source: DLR 26/2022/M [decreto] art. 29 n.º 2 (vigor 1900-01-01). Authorities for multi-year plan expenses. -/
inductive Art29Authority | director | sfaBoard | presidentOrSecretary
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 29 n.º 1, n.º 3 (vigor 1900-01-01). The finance member's prior authorisation
is effective; for ISSM it requires the favourable opinion of the sector member. -/
def art29_priorOk (issm financePrior sectorOpinion : Bool) : Bool :=
  financePrior && (!issm || sectorOpinion)

/-- Source: DLR 26/2022/M [decreto] art. 29 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). A multi-year expense is validly
authorised: prior authorisation, then within the n.º 2 limit (€ 500 000 / € 1 000 000 / unlimited). Under n.º 4, an
LEO art. 2 entity without arrears acting on own or EU co-financing revenue, or housing support funded by multi-year
financial instruments, decides by its own board. -/
def art29_authorised (a : Art29Authority) (amount : Int) (priorOk noArrears ownOrEuOrHousing : Bool) : Bool :=
  (noArrears && ownOrEuOrHousing) ||
  (priorOk && match a with
    | .director => decide (amount ≤ 50000000)
    | .sfaBoard => decide (amount ≤ 100000000)
    | .presidentOrSecretary => true)

/-- Source: DLR 26/2022/M [decreto] art. 32 (vigor 1900-01-01). Entity type. -/
inductive Art32Entity | sesaram | issm | other
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 32 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Commitments above € 300 000 need
the finance member's prior authorisation; SESARAM is dispensed up to € 500 000; ISSM and PRR projects are excluded. -/
def art32_needsPrior (e : Art32Entity) (prr : Bool) (amount : Int) : Bool :=
  if prr then false
  else match e with
    | .issm => false
    | .sesaram => decide (50000000 < amount)
    | .other => decide (30000000 < amount)

theorem art32_sesaram_subset (a : Int) :
    art32_needsPrior .sesaram false a = true → art32_needsPrior .other false a = true := by
  intro h; simp [art32_needsPrior] at h ⊢; omega

/-! ## Art. 43 — health contratos-programa -/

/-- Source: DLR 26/2022/M [decreto] art. 43 n.º 1, n.º 2 (vigor 1900-01-01). RRCCI contratos-programa: prior favourable
finance opinion, multi-year charges of at most three years, publication in the JORAM. -/
def art43_ok (financeOpinion : Bool) (years : Nat) (publishedJORAM : Bool) : Bool :=
  financeOpinion && decide (years ≤ 3) && publishedJORAM

/-- Source: DLR 26/2022/M [decreto] art. 43 n.º 2 (vigor 1900-01-01). Effective from signature. -/
def art43_effectiveFrom (signature : Date) : Date := signature

/-! ## Art. 49 — accrued holidays -/

/-- Source: DLR 26/2022/M [decreto] art. 49 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Holidays accrued in 2021 (not
taken in 2022) or in 2022 may be taken, by agreement with the head of service, until 31 December 2023; for 2022 days the
minimum of 10 consecutive working days must be safeguarded. -/
def art49_mayTake (accruedYear : Nat) (agreement : Bool) (d : Date) (consecutiveBlockKept : Bool) : Bool :=
  (decide (accruedYear = 2021) || (decide (accruedYear = 2022) && consecutiveBlockKept)) &&
  agreement && decide (d ≤ ⟨2023, 12, 31⟩)

/-- Source: DLR 26/2022/M [decreto] art. 49 n.º 1 (vigor 1900-01-01). 2021 days lapse if not taken by the end of
2023. -/
def art49_lapsed2021 (takenBy : Option Date) : Bool :=
  match takenBy with
  | some d => !decide (d ≤ ⟨2023, 12, 31⟩)
  | none => true

/-! ## Art. 50 — mobility -/

/-- Source: DLR 26/2022/M [decreto] art. 50 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Mobility / cession automatically
extended to 31 December 2023: existing at entry into force with maximum duration ending in 2023, or ending on
31 December 2022; unless the bodies, or the worker where his agreement was needed, expressly oppose. -/
def art50_extended (existingAtEIF : Bool) (maxEnd : Date) (bodiesOppose workerAgreementNeeded workerOpposes : Bool) :
    Bool :=
  let opposed := bodiesOppose || (workerAgreementNeeded && workerOpposes)
  !opposed && ((existingAtEIF && decide (maxEnd.y = 2023)) || decide (maxEnd = ⟨2022, 12, 31⟩))

/-- Source: DLR 26/2022/M [decreto] art. 50 n.º 1 (vigor 1900-01-01). New end date. -/
def art50_newEnd : Date := ⟨2023, 12, 31⟩

/-! ## Art. 52 — staff acts in 2023 -/

/-- Source: DLR 26/2022/M [decreto] art. 52 n.º 1, n.º 2 (vigor 1900-01-01). Kinds of act, with the facts their
alíneas turn on. -/
inductive Art52Act
  | directorAppointment (serviceNotRestructured : Bool)              -- 1 a)
  | organicDiploma                                                   -- 1 b)
  | multidisciplinaryTeam                                            -- 1 c)
  | missionStructure (increasesSpending : Bool)                      -- 1 d)
  | cessionIntoRegional (increasesStaff managerOrGestor : Bool)      -- 1 e)
  | mobilityOutside (costBorneByOrigin : Bool)                       -- 1 f)
  | mobilityIntoRegional                                             -- 1 g) (constitution / consolidation)
  | returnFromUnpaidLeave (givesPostRight : Bool)                    -- 1 h)
  | internalRecruitment (increasesStaff : Bool)                      -- 2 a)
  | mobilityIncreasingStaff (increasesStaff : Bool)                  -- 2 b)
  | teacherNonTeachingMobility                                       -- 2 c)
  | cessionToNonGGCompany (managerOrGestor : Bool)                   -- 2 d)
  | socialBalance                                                    -- 2 e)
  | other

/-- Source: DLR 26/2022/M [decreto] art. 52 (vigor 1900-01-01). Control required. -/
inductive Art52Control | opinion | communication
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 52 n.º 1, n.º 2 (vigor 1900-01-01). Control required for an act done on `d`:
only in 2023. n.º 2 b) applies only when not already under the prior control of n.º 1 g). -/
def art52_control (a : Art52Act) (d : Date) : Option Art52Control :=
  if d.y ≠ 2023 then none
  else match a with
    | .directorAppointment nr => if nr then some .opinion else none
    | .organicDiploma => some .opinion
    | .multidisciplinaryTeam => some .opinion
    | .missionStructure s => if s then some .opinion else none
    | .cessionIntoRegional inc mg => if inc && !mg then some .opinion else none
    | .mobilityOutside c => if c then some .opinion else none
    | .mobilityIntoRegional => some .opinion
    | .returnFromUnpaidLeave r => if r then none else some .opinion
    | .internalRecruitment inc => if inc then some .communication else none
    | .mobilityIncreasingStaff inc =>
        -- such a mobility is constituted in regional bodies, hence already under 1 g)
        if inc then some .opinion else none
    | .teacherNonTeachingMobility => some .communication
    | .cessionToNonGGCompany mg => if mg then none else some .communication
    | .socialBalance => some .communication
    | .other => none

/-- n.º 2 b) never yields a mere communication: every mobility it describes is already under the n.º 1 g) opinion. -/
theorem art52_n2b_subsumed (inc : Bool) (d : Date) :
    art52_control (.mobilityIncreasingStaff inc) d ≠ some .communication := by
  unfold art52_control
  split
  · simp
  · cases inc <;> simp

/-- Source: DLR 26/2022/M [decreto] art. 52 n.º 3 (vigor 1900-01-01). The opinion depends on a prior budget-cover
declaration by the requesting body. -/
def art52_opinionAdmissible (budgetCoverDeclared : Bool) : Bool := budgetCoverDeclared

/-- Source: DLR 26/2022/M [decreto] art. 52 n.º 7 (vigor 1900-01-01). An act done without the required opinion or
communication is null. -/
def art52_null (a : Art52Act) (d : Date) (observed : Bool) : Bool :=
  (art52_control a d).isSome && !observed

/-! ## Art. 54 — teachers' caducity compensation -/

/-- Source: DLR 26/2022/M [decreto] art. 54 n.º 1 (vigor 1900-01-01). Deadline for the new contract: 31 December of
the calendar year in which the next school year starts. -/
def art54_deadline (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart, 12, 31⟩

/-- Source: DLR 26/2022/M [decreto] art. 54 n.º 1, n.º 2 (vigor 1900-01-01). Compensation (LTFP art. 293 n.º 3,
art. 294 n.º 4) due, and payable only from 1 January after that deadline, unless a new contract is signed by it. -/
def art54_compensationDue (nextSchoolYearStart : Nat) (newContract : Option Date) : Bool :=
  match newContract with
  | some c => !decide (c ≤ art54_deadline nextSchoolYearStart)
  | none => true

/-- Source: DLR 26/2022/M [decreto] art. 54 n.º 2 (vigor 1900-01-01). First payment date. -/
def art54_paymentFrom (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart + 1, 1, 1⟩

theorem art54_payment_after_deadline (s : Nat) : art54_deadline s < art54_paymentFrom s := by
  change (⟨s, 12, 31⟩ : Date).key < (⟨s + 1, 1, 1⟩ : Date).key
  simp only [Date.key]; omega

/-! ## Art. 55 — doctors in shortage specialties -/

/-- Source: DLR 26/2022/M [decreto] art. 55 (vigor 1900-01-01). A doctor's situation. -/
structure Art55Doctor where
  medicalCareer : Bool
  shortageSpecialty : Bool
  activeAtSESARAM : Bool
  exceptionalJustified : Bool
  weeklyRestKept : Bool
  otherShortageIncentive : Bool       -- another incentive for shortage areas
  otherIsDLR12_2020Art11 : Bool        -- that incentive is art. 11 of DLR 12/2020/M

/-- Source: DLR 26/2022/M [decreto] art. 55 n.º 1, n.º 4, n.º 6, n.º 7 (vigor 1900-01-01). Incentive due for medical
production beyond the normal hours (which include the legal urgent hours), until 31 December 2023; not cumulable with
other shortage incentives except art. 11 of DLR 12/2020/M. Not paid as overtime (n.º 5). -/
def art55_due (doc : Art55Doctor) (d : Date) (hoursBeyondNormal : Nat) : Bool :=
  decide (d ≤ ⟨2023, 12, 31⟩) && doc.medicalCareer && doc.shortageSpecialty && doc.activeAtSESARAM &&
  doc.exceptionalJustified && doc.weeklyRestKept && decide (0 < hoursBeyondNormal) &&
  (!doc.otherShortageIncentive || doc.otherIsDLR12_2020Art11)

/-! ## Arts. 58 and 59 — prize and QUAR -/

/-- Source: DLR 26/2022/M [decreto] art. 58 n.º 4 (vigor 1900-01-01). At least one winner, at most 3 merit mentions
and 5 honourable mentions. -/
def art58_awardOk (winners merit honourable : Nat) : Bool :=
  decide (1 ≤ winners) && decide (merit ≤ 3) && decide (honourable ≤ 5)

/-- Source: DLR 26/2022/M [decreto] art. 58 n.º 2, n.º 3 (vigor 1900-01-01). Eligible candidates: listed public bodies,
or mission units / working groups including workers bound to them. -/
def art58_eligible (listedBody missionGroupWithTheirWorkers : Bool) : Bool :=
  listedBody || missionGroupWithTheirWorkers

/-- Source: DLR 26/2022/M [decreto] art. 59 n.º 1, n.º 2 (vigor 1900-01-01). The 2023 QUAR must include the n.º 1
objectives with a combined relative weight of at least 40 %. -/
def art59_quarOk (allObjectivesIncluded : Bool) (commonWeight totalWeight : Nat) : Bool :=
  allObjectivesIncluded && decide (40 * totalWeight ≤ 100 * commonWeight)

/-! ## Art. 62 — service-acquisition contracts -/

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 7, n.º 8, n.º 9 (vigor 1900-01-01). Scope of the contract. -/
structure Art62Scope where
  inScope : Bool      -- n.º 7 a) to e)
  excludedN8 : Bool   -- n.º 8 a) to l)
  excludedN9 : Bool   -- n.º 9 a), b)

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 7, n.º 8 (vigor 1900-01-01). n.º 1-6 apply. -/
def art62_appliesN1to6 (s : Art62Scope) : Bool := s.inScope && !s.excludedN8

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 9 (vigor 1900-01-01). n.º 2, 4, 5 apply. -/
def art62_appliesN245 (s : Art62Scope) : Bool := art62_appliesN1to6 s && !s.excludedN9

/-- Source: DLR 26/2022/M [decreto] art. 62 (vigor 1900-01-01). The facts of a 2023 contract. -/
structure Art62Act where
  global2023 : Int          -- n.º 1, co-financed contracts excluded
  global2022 : Int
  sameObject : Bool
  sameCounterparty : Bool
  value2023 : Int
  value2022 : Int
  multipleServices : Bool
  unitPrices : Option (Int × Int)   -- (2023, 2022) when determinable
  justified : Bool                  -- n.º 3
  sectorApproved : Bool
  financeAuthorized : Bool
  n4Approval : Bool                 -- n.º 4
  compensationIndicated : Bool
  studyOrConsultancy : Bool         -- n.º 12
  decidedByTopManager : Bool
  exceptionalJustified : Bool

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 3 (vigor 1900-01-01). Dispensation of n.º 1-2. -/
def art62_dispensation (a : Art62Act) : Bool := a.justified && a.sectorApproved && a.financeAuthorized

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 1 (vigor 1900-01-01). Global charges ≤ those paid in 2022. -/
def art62_globalOk (a : Art62Act) : Bool := decide (a.global2023 ≤ a.global2022)

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 2 b) (vigor 1900-01-01). Unit price ≤ the 2022 unit price. -/
def art62_unitOk (a : Art62Act) : Bool :=
  match a.unitPrices with
  | some (p23, p22) => decide (p23 ≤ p22)
  | none => true

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 2 (vigor 1900-01-01). Main reading: values ≤ 2022 (aggregated when
the counterparty provides several services) and unit price ≤ the 2022 one. -/
def art62_n2Main (a : Art62Act) : Bool := decide (a.value2023 ≤ a.value2022) && art62_unitOk a

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 2 a) (vigor 1900-01-01). Literal reading: a) binds only when the
counterparty provides more than one service. -/
def art62_n2Literal (a : Art62Act) : Bool :=
  (!a.multipleServices || decide (a.value2023 ≤ a.value2022)) && art62_unitOk a

def art62_inN2 (a : Art62Act) : Bool := a.sameObject || a.sameCounterparty
def art62_inN4 (a : Art62Act) : Bool := !a.sameObject && !a.sameCounterparty

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 1 to n.º 4, n.º 12, n.º 13 (vigor 1900-01-01). Valid (not null)
act, main reading of n.º 2. -/
def art62_valid (s : Art62Scope) (a : Art62Act) : Bool :=
  (!art62_appliesN1to6 s || art62_dispensation a || art62_globalOk a) &&
  (!art62_appliesN245 s || !art62_inN2 a || art62_dispensation a || art62_n2Main a) &&
  (!art62_appliesN245 s || !art62_inN4 a || (a.n4Approval && a.compensationIndicated)) &&
  (!a.studyOrConsultancy || (a.decidedByTopManager && a.exceptionalJustified))

theorem art62_n2_n4_partition (a : Art62Act) :
    (art62_inN2 a || art62_inN4 a) = true ∧ (art62_inN2 a && art62_inN4 a) = false := by
  cases h1 : a.sameObject <;> cases h2 : a.sameCounterparty <;> simp [art62_inN2, art62_inN4, h1, h2]

/-- The two readings of n.º 2 a) differ for a single-service contract with a 50 % increase and no unit price. -/
theorem art62_readings_differ :
    let a : Art62Act := ⟨0, 0, true, true, 15000, 10000, false, none,
      false, false, false, false, false, false, false, false⟩
    art62_n2Literal a = true ∧ art62_n2Main a = false := by decide

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 5 (vigor 1900-01-01). When n.º 1 is not assured the sector member
must refuse or forward to the finance member (`approve` allowed only if n.º 1 is assured). -/
inductive Art62Decision | approve | unfavourable | forwardToFinance
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 5 (vigor 1900-01-01). Admissible decision. -/
def art62_decisionAllowed (n1Assured : Bool) : Art62Decision → Bool
  | .approve => n1Assured
  | _ => true

/-- Source: DLR 26/2022/M [decreto] art. 62 n.º 6 (vigor 1900-01-01). Communication in the first 10 working days of
the month after the acquisition (months as absolute indices, working day of the month as input). -/
def art62_communicationTimely (acqMonth commMonth workingDayOfMonth : Nat) : Bool :=
  commMonth == acqMonth + 1 && 1 ≤ workingDayOfMonth && workingDayOfMonth ≤ 10

/-! ## Art. 65 — integration of workers -/

/-- Source: DLR 26/2022/M [decreto] art. 65 n.º 1, n.º 2, n.º 5 (vigor 1900-01-01). Conditions of integration:
restructuring or extinction, worker in the regional public administration on 31 December 2011, joint despacho
(grounded and published in the JORAM), express acceptance. -/
def art65_allowed (restructuring inAPOn20111231 jointDespacho groundedPublished accepts : Bool) : Bool :=
  restructuring && inAPOn20111231 && jointDespacho && groundedPublished && accepts

/-- Source: DLR 26/2022/M [decreto] art. 65 n.º 3, n.º 4 (vigor 1900-01-01). Placement. -/
inductive Art65Placement
  | equivalentLevel (level : Nat)
  | virtualLevel
  | concursalMinimum
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 65 n.º 3, n.º 4 (vigor 1900-01-01). TRU level equivalent to the base pay;
failing that, a virtual level, unless the origin pay is below the minimum concursal placement, which then applies. -/
def art65_placement (equivalent : Option Nat) (originPay concursalMinimumPay : Int) : Art65Placement :=
  match equivalent with
  | some l => .equivalentLevel l
  | none => if originPay < concursalMinimumPay then .concursalMinimum else .virtualLevel

/-- Source: DLR 26/2022/M [decreto] art. 65 n.º 6 (vigor 1900-01-01). One point per complete year of service in the
entity; counts towards mandatory changes up to 2 positions (`pointsPerPosition` is a parameter). -/
def art65_creditedPositions (completeYears pointsPerPosition : Nat) : Nat :=
  min (completeYears / pointsPerPosition) 2

theorem art65_creditedPositions_le_two (y p : Nat) : art65_creditedPositions y p ≤ 2 := Nat.min_le_right _ _

/-! ## Art. 67 — SITEPR -/

/-- Source: DLR 26/2022/M [decreto] art. 67 n.º 4 (vigor 1900-01-01). Funding situation of the defaulting entity. -/
inductive Art67Funding | ownAppropriations | transfersFromBudget
  deriving DecidableEq, Repr

/-- Source: DLR 26/2022/M [decreto] art. 67 n.º 3, n.º 4, n.º 7 (vigor 1900-01-01). Quarterly upload (public companies
included); failure freezes 10 % of appropriations or retains 10 % of transfers in the following month(s), and blocks
HR / procurement files. Result: (frozen, retained, blocked), money in 10⁻⁵ cent. -/
def art67_sanction (uploadedThisQuarter : Bool) (f : Art67Funding) (base : Int) : Int × Int × Bool :=
  if uploadedThisQuarter then (0, 0, false)
  else match f with
    | .ownAppropriations => (base * 10000, 0, true)
    | .transfersFromBudget => (0, base * 10000, true)

/-! ## Art. 69 — insularity subsidy 2023 -/

/-- Source: DLR 26/2022/M [decreto] art. 69 n.º 1 (vigor 1900-01-01). Rate by remuneration (cents): 2 % up to € 800,
1,5 % up to € 920, 1 % up to € 1 400, 0,75 % up to € 1 900, 0,5 % up to € 2 800, 0,25 % above. -/
def insularityRate (rem : Int) : Int :=
  if rem ≤ 80000 then 2000
  else if rem ≤ 92000 then 1500
  else if rem ≤ 140000 then 1000
  else if rem ≤ 190000 then 750
  else if rem ≤ 280000 then 500
  else 250

/-- Source: DLR 26/2022/M [decreto] art. 69 n.º 1, n.º 2 (vigor 1900-01-01). 2023 subsidy (10⁻⁵ cent): the bracket
rate on the annual base remuneration, with a minimum of € 140 for brackets a) to c). -/
def insularitySubsidy (rem annualBase : Int) : Int :=
  let s := annualBase * insularityRate rem
  if rem ≤ 140000 then max s (14000 * 100000) else s

theorem insularityRate_antitone (a b : Int) (h : a ≤ b) : insularityRate b ≤ insularityRate a := by
  unfold insularityRate
  repeat' split
  all_goals omega

/-- With annual base = 14 × monthly pay, a worker at € 1 900,01 gets € 133,00, below the € 140 floor guaranteed up to
€ 1 400. -/
theorem insularity_e_below_minimum :
    insularitySubsidy 190001 (14 * 190001) < insularitySubsidy 140000 (14 * 140000) ∧
    insularitySubsidy 190001 (14 * 190001) < 14000 * 100000 := by decide

/-! ## Art. 89 — rents -/

/-- Source: DLR 26/2022/M [decreto] art. 89 n.º 2 (vigor 1900-01-01). Recovery proceedings must be started when payment
is more than 90 days overdue without a voluntary settlement agreement. -/
def art89_mustStartRecovery (daysOverdue : Nat) (settlementAgreement : Bool) : Bool :=
  decide (90 < daysOverdue) && !settlementAgreement

/-- Source: DLR 26/2022/M [decreto] art. 89 n.º 3 (vigor 1900-01-01). Quarterly report to the Património
department. -/
def art89_reportsPerYear : Nat := 4

end Law.Acts.DLR_26_2022_M.P013
