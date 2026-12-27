import Law.Common
import Law.Prazos.Suspensos

/-!
# Madeira Regional Budget 2025 (DLR 2/2025/M), batch 013: debt, freezes, spending powers, subsidies, staff

## Articles formalized
DLR 2/2025/M arts. 3 (OPRAM contract extension), 5 (contratos-programa with municipalities), 7 (net-debt ceiling),
8 (loan ceiling), 10 (debt of public entities), 11 (active treasury operations), 23 (cativações), 24 (saldos de
gerência), 27, 28, 29, 34 (spending powers), 36 (subsidies), 42 (health contratos-programa), 48 (GA-TPC),
49 (Portal da Transparência), 51 (holidays accrued in 2024), 52 (extension of mobility), 54 (prior opinion /
communication of staff acts), 57 (incentive for registrars), 58 (SAF-MAR call regime), 59 (extraordinary tenure of
teachers), 60 (teachers' caducity compensation).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`), written `Int`. Judgment calls ("casos excecionais e
  devidamente justificados", "situações devidamente justificadas", urgency of a call) are named `Bool` inputs.
  Amounts fixed by other acts (the State-Budget net-debt amount in art. 7, the reference rate of DL 359/89 in art. 36,
  the overtime pay in art. 58) are parameters.
* Dates: published 2 July 2025 (DB header), in force the next day, 3 July 2025, with effects from 1 January 2025
  (art. 128, read from the DB). Periods use the national calendar; Madeira regional and municipal
  holidays are not in it.
* Year-on-year comparison (values read from DLR 6/2024/M in the DB and defined locally): the art. 11 ceiling rises
  from € 225 M to € 250 M (`art11_up_vs_2024`); the SESARAM dispensation of art. 34 n.º 2 from € 500 000 to € 750 000
  (`art34_sesaram_up_vs_2024`). Art. 52 n.º 2 changes from "cujo termo ocorra a 31 de dezembro de 2023" (2024) to
  "cujo termo tenha ocorrido até 31 de dezembro de 2024" (see the finding).
* Art. 3 n.º 2 "prorrogados até 31 de dezembro de 2025": a contract already ending later is not shortened.
* Art. 10: n.º 2 and n.º 3 apply cumulatively (`art10_cumulative`); read as cumulative requirements, not a conflict.
* Art. 23 n.º 1: alínea h) (co-financed projects without an approved application, 50 %) overlaps the alíneas by
  economic class c) to f) (25 % / 35 %), since every allocation also has an economic class; only g) excludes
  co-financed projects. Read h) as the special rule prevailing (`art23_rate`); the cumulative reading would freeze
  75 % (`art23_overlap`). Note, not a finding: lex specialis resolves it.
* Art. 24 n.º 1: "último dia útil de fevereiro de 2026" is Friday 27 February 2026, since the 28th is a Saturday
  (`art24_deadline_is_friday_27`). N.º 2: 31 January 2026 is a Saturday and stays, as Código Civil
  art. 279 e) passes only Sundays and holidays; the other reading (CPA art. 87 f)) passes it to 2
  February.
* Art. 28 n.º 2: the 10 % is of the initial competence limit, so a body can authorise up to 110 % of its limit.
  Art. 28 n.º 3 sends larger extras to the n.º 1 body competent for the total; n.º 1 names nobody above € 300 000
  (`art28_extrasAuthority` gives `none`): note only, the general powers of art. 27 sit outside n.º 3's reference.
* Art. 48: "mais de metade dos deputados em efetividade de funções" is `2 * votes > inOffice`; four-year term,
  at most two renewals of equal length, so at most 12 years (`art48_maxYears`). N.º 6: the 60 days
  are calendar days, the end passed from a Sunday or holiday (CC art. 279 e)); the other reading is
  CPA art. 87, in working days.
* Art. 51 n.º 1 "prescrevendo apenas se não forem gozadas até final deste último ano": days lapse after 2025-12-31.
* Art. 52: n.º 1 says "podem ser prorrogadas" but n.º 3 makes the extension automatic unless expressly opposed; read
  as automatic. The worker's opposition counts only where his agreement was needed for the constitution.
* Art. 54 n.º 4 refers to the transfer of "n.º 3 do artigo 22.º", which (read from the DB) excepts the ISSM, IP-RAM;
  art. 54 n.º 4 itself has no such exception. Modelled through a `transferMandatory` input; note only.
* Art. 57: the start "após a vigência do Decreto-Lei n.º 247/2003" is a `Bool` input (that date is not read here).
* Art. 58 n.º 4: pay = the overtime pay for the same time plus 50 %, exact in 10⁻⁵ cent.
* Art. 59 n.º 5: "dois dias úteis após a publicitação" of a list published on entry into force (Thursday 3 July 2025):
  Monday 7 July 2025 (`art59_acceptance_deadline`).
* Art. 60: "31 de dezembro do ano letivo seguinte" read as the 31 December falling in the next
  school year, i.e. of the calendar year in which that school year starts; payment from the next 1
  January (n.º 2). The date does not move from a Sunday or holiday, as n.º 2 pays from 1 January.
  The other reading passes the last day for signing the contract (CC art. 279 e)); 31 December 2023,
  for one, was a Sunday.

## Findings
Both points of art. 52 (mobility extension) depend on the reading.
* Situations whose maximum duration ended between 1 January and 2 July 2025. If «existentes à data
  de entrada em vigor» (n.º 1) means 3 July 2025, they no longer exist on that date and are outside
  n.º 2: neither number covers them (`art52_gap_early_2025`). If existence is tested on 1 January
  2025, because the act «produz efeitos a 1 de janeiro de 2025» (art. 128), n.º 1 covers them and
  there is no gap.
* N.º 2 reaches «situações de mobilidade ou cedência, cujo termo tenha ocorrido até 31 de dezembro
  de 2024». By the letter alone there is no lower bound, and a situation that ended in 2015 is
  revived (`art52_revives_old`). If «prorrogação» presupposes a situation that still continues, it
  is not.

## Left out
Organisational parts: art. 3 n.os 1 and 3, art. 5 n.º 1 (authorisation turning on "casos excecionais"), art. 11
n.º 2, art. 23 n.os 5 to 8 (discretionary freezes / unfreezes), art. 24 n.os 3, 5, 6, art. 29 n.os 3, 5,
art. 36 n.os 1 to 5, 7 to 9, 15, 16 (purposes of support), art. 48 n.os 1, 2, 5, 7 to 9, art. 49 n.os 1, 3, 4,
art. 54 n.os 5, 6 (amounts fixed by other acts), art. 58 n.os 3, 5, 6, art. 59 n.os 3, 4, 6 to 9.
-/

namespace Law.Acts.DLR_2_2025_M.P013

open Law
open Law.Prazos (passaFim cpaEnd calendario)

/-- Source: DLR 2/2025/M [decreto] art. 128 (vigor 1900-01-01). Entry into force: the day after publication
(2 July 2025, DB header). -/
def entryIntoForce : Date := ⟨2025, 7, 3⟩

theorem entryIntoForce_thursday : Date.weekday entryIntoForce = 3 := by decide

/-! ## Art. 3 — OPRAM -/

/-- Source: DLR 2/2025/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Extension date of OPRAM contratos-programa. -/
def opramExtension : Date := ⟨2025, 12, 31⟩

/-- Source: DLR 2/2025/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). End date of an OPRAM contrato-programa: if not
fully executed it is automatically extended to 31 December 2025 (never shortened). -/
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

/-- Source: DLR 2/2025/M [decreto] art. 5 n.º 2 (vigor 1900-01-01). A contrato-programa under DLR 6/2005/M signed
before 2025 and not ended by the end of 2024 stays in force in 2025 without further formalities. -/
def art5_continues (signed term : Date) : Bool :=
  decide (signed.y < 2025) && decide ((⟨2024, 12, 31⟩ : Date) < term)

/-- Source: DLR 2/2025/M [decreto] art. 5 n.º 2 (vigor 1900-01-01). The only formality kept: the new schedule and
financial reprogramming for 2025 of the charges not borne by the 2024 Budget. -/
def art5_needsReprogramming (signed term : Date) (unpaid2024 : Int) : Bool :=
  art5_continues signed term && decide (0 < unpaid2024)

/-! ## Arts. 7 and 8 — debt -/

/-- Source: DLR 2/2025/M [decreto] art. 7 n.º 1, n.º 2 (vigor 1900-01-01). Ceiling on the increase of regional net
debt: the amount resulting from the State Budget law plus balances foreseen and unused up to the end of 2024. -/
def art7_ceiling (stateBudgetAmount unusedBalances2024 : Int) : Int :=
  stateBudgetAmount + unusedBalances2024

/-- Source: DLR 2/2025/M [decreto] art. 8 (vigor 1900-01-01). Inputs a) to d). -/
structure Art8Inputs where
  netDebtIncrease : Int   -- a) resulting from art. 7
  regularisation : Int    -- b) overdue debts and liabilities, incl. debt substitution
  amortisations : Int     -- c) amortisations made during the year
  otherReductions : Int   -- d) other debt-reducing operations, at market acquisition cost

/-- Source: DLR 2/2025/M [decreto] art. 8 (vigor 1900-01-01). Loan ceiling: sum of a) to d). -/
def art8_ceiling (i : Art8Inputs) : Int :=
  i.netDebtIncrease + i.regularisation + i.amortisations + i.otherReductions

/-- Source: DLR 2/2025/M [decreto] art. 8 (vigor 1900-01-01). A loan is authorised if within the ceiling and with a
term of at most 50 years. -/
def art8_loanAuthorised (i : Art8Inputs) (amount termYears : Int) : Bool :=
  decide (amount ≤ art8_ceiling i) && decide (termYears ≤ 50)

/-- With a) at the art. 7 ceiling and b)–d) nonnegative, gross borrowing may exceed the net-debt increase. -/
theorem art8_ge_art7 (sb ub b c d : Int) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) :
    art7_ceiling sb ub ≤ art8_ceiling ⟨art7_ceiling sb ub, b, c, d⟩ := by
  unfold art8_ceiling; simp only; omega

/-! ## Art. 10 — debt of public entities -/

/-- Source: DLR 2/2025/M [decreto] art. 10 (vigor 1900-01-01). The entity. -/
structure Art10Entity where
  inGeneralGov : Bool     -- in the general government universe, national accounts
  seram : Bool            -- company of the Madeira public business sector
  isPublic : Bool         -- public entity
  negativeEquity : Bool   -- negative equity on an annual basis

/-- Source: DLR 2/2025/M [decreto] art. 10 (vigor 1900-01-01). The operation. -/
structure Art10Op where
  derivative : Bool
  creditInstitution : Bool
  termMonths : Nat

/-- Source: DLR 2/2025/M [decreto] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). Prior authorisation of the finance member
needed. -/
def art10_needsAuthorisation (e : Art10Entity) (o : Art10Op) : Bool :=
  e.inGeneralGov ||
  (e.seram && !e.inGeneralGov && e.negativeEquity && !o.derivative && o.creditInstitution)

/-- Source: DLR 2/2025/M [decreto] art. 10 n.º 3 (vigor 1900-01-01). Prior favourable opinion needed: public entities
outside the general government, financing over one year or derivatives. -/
def art10_needsOpinion (e : Art10Entity) (o : Art10Op) : Bool :=
  e.isPublic && !e.inGeneralGov && (o.derivative || decide (12 < o.termMonths))

/-- Source: DLR 2/2025/M [decreto] art. 10 n.º 4 (vigor 1900-01-01). The act is effective only if every required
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

/-- Source: DLR 2/2025/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Ceiling of 250 million euros, in cents. -/
def art11_ceiling : Int := 25000000000

/-- Source: DLR 6/2024/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). The 2024 ceiling, 225 million euros, in cents. -/
def art11_ceiling2024 : Int := 22500000000

/-- Source: DLR 2/2025/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). An active operation. -/
structure Art11Op where
  principal : Int
  capitalisedInterest : Int
  treasuryOrRestructuring : Bool   -- aplicações de tesouraria, reestruturações ou consolidações de créditos

/-- Source: DLR 2/2025/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). Amount counted against the ceiling. -/
def art11_counted (o : Art11Op) : Int :=
  if o.treasuryOrRestructuring then 0 else o.principal + o.capitalisedInterest

/-- Source: DLR 2/2025/M [decreto] art. 11 n.º 1 (vigor 1900-01-01). The operations of the year are within the
authorisation. -/
def art11_within (ops : List Art11Op) : Bool :=
  decide ((ops.map art11_counted).foldl (· + ·) 0 ≤ art11_ceiling)

/-- The 2025 ceiling is 25 million euros above the 2024 one. -/
theorem art11_up_vs_2024 : art11_ceiling - art11_ceiling2024 = 2500000000 := by decide

/-! ## Art. 23 — cativações -/

/-- Source: DLR 2/2025/M [decreto] art. 23 n.º 1 (vigor 1900-01-01). Economic heading of an allocation, with the
exceptions carved out in the alíneas. -/
inductive Art23Heading
  | overtime                                   -- a) 01.02.02
  | otherAllowances (insularity : Bool)        -- b) 01.02.14, except subsídio de insularidade
  | goodsServices                              -- c) 02.01.00 / 02.02.00
  | currentTransfers (excepted : Bool)         -- d) 04, except SFA staff costs and health SFA
  | subsidies (concessions : Bool)             -- e) 05, except concession liabilities
  | capitalGoods                               -- f) 07
  | capitalTransfers                           -- g) 08 (co-financed projects excepted)
  | other
  deriving DecidableEq

/-- Source: DLR 2/2025/M [decreto] art. 23 n.º 1 a) to g), n.º 3 (vigor 1900-01-01). Rate by economic class
(milli-percent); SESARAM is outside c). -/
def art23_classRate (h : Art23Heading) (cofinanced sesaram : Bool) : Int :=
  match h with
  | .overtime => 45000
  | .otherAllowances ins => if ins then 0 else 25000
  | .goodsServices => if sesaram then 0 else 25000
  | .currentTransfers exc => if exc then 0 else 25000
  | .subsidies conc => if conc then 0 else 35000
  | .capitalGoods => 25000
  | .capitalTransfers => if cofinanced then 0 else 25000
  | .other => 0

/-- Source: DLR 2/2025/M [decreto] art. 23 n.º 1 h), n.º 4 (vigor 1900-01-01). Rate applied (milli-percent): a
co-financed project without approved application is frozen at 50 % (h, read as prevailing over the class rate);
once the application is approved it is unfrozen automatically. -/
def art23_rate (h : Art23Heading) (cofinanced approved sesaram : Bool) : Int :=
  if cofinanced then (if approved then 0 else 50000)
  else art23_classRate h cofinanced sesaram

/-- Source: DLR 2/2025/M [decreto] art. 23 n.º 1, n.º 2 (vigor 1900-01-01). Amount frozen (10⁻⁵ cent); the n.º 2
exempt allocations (debt regularisation, OPRAM, PRR, listed events, …) are not frozen. -/
def art23_frozen (h : Art23Heading) (cofinanced approved sesaram exemptN2 : Bool) (allocation : Int) : Int :=
  if exemptN2 then 0 else scaled allocation (art23_rate h cofinanced approved sesaram)

/-- Cumulative reading of h) with the class rate. -/
def art23_rateCumulative (h : Art23Heading) (cofinanced approved sesaram : Bool) : Int :=
  (if cofinanced && !approved then 50000 else 0) + art23_classRate h cofinanced sesaram

/-- Overlap of c) and h): an unapproved co-financed purchase of services is frozen at 50 % on the special reading
and at 75 % on the cumulative one. -/
theorem art23_overlap :
    art23_rate .goodsServices true false false = 50000 ∧
    art23_rateCumulative .goodsServices true false false = 75000 := by decide

theorem art23_rate_le_half (h : Art23Heading) (c a s : Bool) : art23_rate h c a s ≤ 50000 := by
  unfold art23_rate art23_classRate
  cases c <;> cases a <;> cases s <;> cases h <;> simp <;> split <;> decide

/-! ## Art. 24 — saldos de gerência -/

/-- Source: DLR 2/2025/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). Last business day of February 2026. -/
def art24_deliveryDeadline : Date := ⟨2026, 2, 27⟩

/-- Source: DLR 2/2025/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Deadline for the dispensation request. -/
def art24_requestDeadline : Date := ⟨2026, 1, 31⟩

/-- 28 February 2026 is a Saturday, so the last business day is Friday the 27th. -/
theorem art24_deadline_is_friday_27 :
    Date.weekday ⟨2026, 2, 28⟩ = 5 ∧ Date.weekday art24_deliveryDeadline = 4 := by decide

/-- Source: DLR 2/2025/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Dispensation: justified, granted by the finance
member and requested by 31 January 2026. -/
def art24_dispensed (justified granted : Bool) (requested : Date) : Bool :=
  justified && granted && decide (requested ≤ art24_requestDeadline)

/-- Source: DLR 2/2025/M [decreto] art. 24 n.º 1, n.º 4, n.º 6 (vigor 1900-01-01). SFA must deliver own-revenue
balances unless dispensed; general-government entities (n.º 4, paying prior-year debt first) and the Legislative
Assembly (n.º 6) are outside. -/
def art24_mustDeliver (inGeneralGov assembly dispensed : Bool) : Bool :=
  !inGeneralGov && !assembly && !dispensed

/-- Source: DLR 2/2025/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). Delivery on time. -/
def art24_onTime (delivered : Date) : Bool := decide (delivered ≤ art24_deliveryDeadline)

/-! ## Arts. 27, 28, 29, 34 — spending powers -/

/-- Source: DLR 2/2025/M [decreto] art. 27 n.º 1 (vigor 1900-01-01). Authorities. -/
inductive Art27Authority | director | sfaBoard | secretary | president | council

/-- Source: DLR 2/2025/M [decreto] art. 27 n.º 1 a) to e) (vigor 1900-01-01). Limits in cents (`none` = unlimited). -/
def art27_limit : Art27Authority → Option Int
  | .director => some 10000000
  | .sfaBoard => some 20000000
  | .secretary => some 375000000
  | .president => some 750000000
  | .council => none

/-- Source: DLR 2/2025/M [decreto] art. 27 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Competence for a public-procurement
expense; `none` where the article does not apply (general-government public companies) or PRR limits may differ. -/
def art27_competent (a : Art27Authority) (amount : Int) (ggCompany prr : Bool) : Option Bool :=
  if ggCompany || prr then none
  else some (match art27_limit a with | some l => decide (amount ≤ l) | none => true)

/-- Source: DLR 2/2025/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Bodies. -/
inductive Art28Body | director | sfaBoard
  deriving DecidableEq

/-- Source: DLR 2/2025/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). Limits for expenses in approved activity plans. -/
def art28_limit : Art28Body → Int
  | .director => 15000000
  | .sfaBoard => 30000000

/-- Source: DLR 2/2025/M [decreto] art. 28 n.º 2, n.º 3 (vigor 1900-01-01). Who authorises extras (alterations,
variants, price revisions, additional contracts): the initial body while they do not exceed 10 % of its limit;
otherwise the n.º 1 body competent for the total, `none` if no n.º 1 body is. -/
def art28_extrasAuthority (b : Art28Body) (initial extras : Int) : Option Art28Body :=
  if 10 * extras ≤ art28_limit b then some b
  else if initial + extras ≤ art28_limit .director then some .director
  else if initial + extras ≤ art28_limit .sfaBoard then some .sfaBoard
  else none

/-- A body can end up authorising 110 % of its limit. -/
theorem art28_total_over_limit :
    art28_extrasAuthority .sfaBoard 30000000 3000000 = some .sfaBoard := by decide

/-- Source: DLR 2/2025/M [decreto] art. 29 n.º 2 (vigor 1900-01-01). Authorities for multi-year plan expenses. -/
inductive Art29Authority | director | sfaBoard | presidentOrSecretary

/-- Source: DLR 2/2025/M [decreto] art. 29 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Authorised: within the limit and
with prior authorisation of the finance member; the direction body of an entity without arrears decides alone where
only own revenue / EU co-financing or housing support with multi-year instruments is involved. -/
def art29_authorised (a : Art29Authority) (amount : Int) (financePrior : Bool)
    (noArrears ownOrEuOrHousing directionBody : Bool) : Bool :=
  if noArrears && ownOrEuOrHousing && directionBody then true
  else financePrior &&
    match a with
    | .director => decide (amount ≤ 50000000)
    | .sfaBoard => decide (amount ≤ 100000000)
    | .presidentOrSecretary => true

/-- Source: DLR 2/2025/M [decreto] art. 34 (vigor 1900-01-01). Entity. -/
inductive Art34Entity | sesaram | issm | other

/-- Source: DLR 2/2025/M [decreto] art. 34 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Prior authorisation of the finance
member needed: commitments above € 300 000; SESARAM dispensed up to € 750 000; ISSM and PRR projects excluded. -/
def art34_needsPrior (e : Art34Entity) (prr : Bool) (amount : Int) : Bool :=
  match e with
  | .issm => false
  | .sesaram => !prr && decide (75000000 < amount)
  | .other => !prr && decide (30000000 < amount)

/-- Source: DLR 6/2024/M [decreto] art. 36 n.º 2 (vigor 1900-01-01). The 2024 SESARAM dispensation, € 500 000. -/
def art34_sesaram2024 : Int := 50000000

/-- Source: DLR 6/2024/M [decreto] art. 36 n.º 1, n.º 2 (vigor 1900-01-01). 2024 rule for SESARAM (non-PRR). -/
def art34_needsPriorSesaram2024 (amount : Int) : Bool := decide (art34_sesaram2024 < amount)

/-- SESARAM commitments above € 500 000 and up to € 750 000 needed prior authorisation in 2024, not in 2025. -/
theorem art34_sesaram_up_vs_2024 (a : Int) (h1 : art34_sesaram2024 < a) (h2 : a ≤ 75000000) :
    art34_needsPriorSesaram2024 a = true ∧ art34_needsPrior .sesaram false a = false := by
  unfold art34_needsPrior art34_needsPriorSesaram2024 art34_sesaram2024 at *; simp; omega

/-! ## Art. 36 — subsidies -/

/-- Source: DLR 2/2025/M [decreto] art. 36 n.º 1 d) (vigor 1900-01-01). Housing support for persons with disability
or incapacity of at least 60 %. -/
def art36_disabilityEligible (incapacityPct : Nat) : Bool := decide (60 ≤ incapacityPct)

/-- Source: DLR 2/2025/M [decreto] art. 36 n.º 6 (vigor 1900-01-01). Interest subsidy on credit lines up to the
reference rate of DL 359/89 (parameter). -/
def art36_bonusOk (bonus referenceRate : Int) : Bool := decide (bonus ≤ referenceRate)

/-- Source: DLR 2/2025/M [decreto] art. 36 n.º 10 (vigor 1900-01-01). Retention by the finance department up to the
amount the beneficiary owes the Region. -/
def art36_retained (support owed : Int) : Int := max 0 (min support owed)

/-- Source: DLR 2/2025/M [decreto] art. 36 n.os 10 to 14 (vigor 1900-01-01). A grant and its formalities. -/
structure Art36Grant where
  creditLine : Bool             -- n.º 6 credit line (no contrato-programa needed)
  contract : Bool               -- n.º 10 contrato-programa
  quantified : Bool             -- n.º 11
  councilResolution : Bool      -- n.º 11
  financeOpinion : Bool         -- n.º 11
  amount : Int
  previousSame : Option Int     -- n.º 12 a) previous amount, same purpose, same entity
  prad : Bool                   -- n.º 12 b) PRAD support
  pradCap : Int
  communicated : Bool           -- n.º 13

/-- Source: DLR 2/2025/M [decreto] art. 36 n.º 12 (vigor 1900-01-01). The finance opinion is dispensed. -/
def art36_opinionDispensed (g : Art36Grant) : Bool :=
  (match g.previousSame with | some p => decide (g.amount ≤ p) | none => false) ||
  (g.prad && decide (g.amount ≤ g.pradCap))

/-- Source: DLR 2/2025/M [decreto] art. 36 n.os 10, 11, 13, 14 (vigor 1900-01-01). Valid (not null) only with every
formality: contract (except credit lines), quantification, council resolution, and the finance opinion or, where
dispensed, prior communication. -/
def art36_valid (g : Art36Grant) : Bool :=
  (g.creditLine || g.contract) && g.quantified && g.councilResolution &&
  (g.financeOpinion || (art36_opinionDispensed g && g.communicated))

/-! ## Art. 42 — health contratos-programa -/

/-- Source: DLR 2/2025/M [decreto] art. 42 n.º 1, n.º 2 (vigor 1900-01-01). RCCI contratos-programa: prior favourable
finance opinion, multi-year charges limited to three years. -/
def art42_ok (financeOpinion : Bool) (years : Nat) : Bool := financeOpinion && decide (years ≤ 3)

/-- Source: DLR 2/2025/M [decreto] art. 42 n.º 2 (vigor 1900-01-01). Effective on signature. -/
def art42_effectiveFrom (signature : Date) : Date := signature

/-! ## Art. 48 — GA-TPC -/

/-- Source: DLR 2/2025/M [decreto] art. 48 n.º 3 a) (vigor 2025-12-31). The Coordinator is elected by more than half
of the deputies in office, on a proposal of the Council of the Regional Government. -/
def art48_elected (votesFor deputiesInOffice : Nat) (councilProposal : Bool) : Bool :=
  councilProposal && decide (deputiesInOffice < 2 * votesFor)

/-- Source: DLR 2/2025/M [decreto] art. 48 n.º 4 (vigor 2025-12-31). Four-year commission, renewable for equal
periods up to two renewals: may serve the given term number (1-based). -/
def art48_termAllowed (termNumber : Nat) : Bool := decide (1 ≤ termNumber) && decide (termNumber ≤ 3)

/-- Source: DLR 2/2025/M [decreto] art. 48 n.º 4 (vigor 2025-12-31). Years served after `terms` terms. -/
def art48_years (terms : Nat) : Nat := 4 * terms

theorem art48_maxYears (t : Nat) (h : art48_termAllowed t = true) : art48_years t ≤ 12 := by
  unfold art48_termAllowed at h; unfold art48_years; simp at h; omega

/-- Source: DLR 2/2025/M [decreto] art. 48 n.º 6 (vigor 2025-12-31). Declaration of no incompatibility within 60 days
of the election, the end passed from a Sunday or holiday. -/
def art48DeclarationOnTime (election filed : Date) : Bool :=
  decide (filed ≤ passaFim (Date.addDays election 60))

/-- Elected on 2 September 2025: the 60th day, Saturday 1 November, is a holiday, so 3 November is
in time. -/
example : art48DeclarationOnTime ⟨2025, 9, 2⟩ ⟨2025, 11, 3⟩ = true ∧
    art48DeclarationOnTime ⟨2025, 9, 2⟩ ⟨2025, 11, 4⟩ = false := by
  decide +kernel

/-! ## Art. 49 — Portal da Transparência -/

/-- Source: DLR 2/2025/M [decreto] art. 49 n.º 2 (vigor 1900-01-01). Full operation by the end of 2025. -/
def art49_onTime (operational : Date) : Bool := decide (operational ≤ (⟨2025, 12, 31⟩ : Date))

/-! ## Art. 51 — holidays accrued in 2024 -/

/-- Source: DLR 2/2025/M [decreto] art. 51 n.º 1, n.º 2 (vigor 1900-01-01). Holidays accrued in 2024 and not taken,
whatever the number of days, may be taken until 31 December 2025, by agreement between the head of service and the
worker; after that date they lapse. -/
def art51_mayTake (agreement : Bool) (d : Date) : Bool :=
  agreement && decide (d ≤ (⟨2025, 12, 31⟩ : Date))

/-! ## Art. 52 — mobility -/

/-- Source: DLR 2/2025/M [decreto] art. 52 n.º 1, n.º 2 (vigor 1900-01-01). New end of an extended situation. -/
def art52_newEnd : Date := ⟨2025, 12, 31⟩

/-- Source: DLR 2/2025/M [decreto] art. 52 n.º 1 (vigor 1900-01-01). A situation exists at entry into force if it
was not terminated early and its maximum duration has not yet been reached on 3 July 2025. -/
def art52_existingAtEIF (terminatedEarly : Bool) (maxEnd : Date) : Bool :=
  !terminatedEarly && decide (entryIntoForce ≤ maxEnd)

/-- Source: DLR 2/2025/M [decreto] art. 52 n.º 1, n.º 2 (vigor 1900-01-01). Within the scope of the extension:
n.º 1, existing at entry into force with maximum duration ending in 2025; n.º 2, term occurred up to 31-12-2024
(`maxEnd` is then the date the term occurred). -/
def art52_inScope (terminatedEarly : Bool) (maxEnd : Date) : Bool :=
  (art52_existingAtEIF terminatedEarly maxEnd && decide (maxEnd.y = 2025)) ||
  decide (maxEnd ≤ (⟨2024, 12, 31⟩ : Date))

/-- Source: DLR 2/2025/M [decreto] art. 52 n.º 3 (vigor 1900-01-01). Extended automatically unless expressly opposed by
the bodies involved, or by the worker where his agreement was needed for the constitution. -/
def art52_extended (terminatedEarly : Bool) (maxEnd : Date)
    (bodiesOppose workerAgreementNeeded workerOpposes : Bool) : Bool :=
  art52_inScope terminatedEarly maxEnd && !bodiesOppose && !(workerAgreementNeeded && workerOpposes)

/-- Finding that depends on the reading: by the letter of n.º 2, with no lower bound, a situation
whose term occurred in 2015 is revived. Not so if «prorrogação» presupposes one that still
continues. -/
theorem art52_revives_old : art52_extended false ⟨2015, 6, 30⟩ false false false = true := by decide

/-- Finding that depends on the reading: with existence tested on 3 July 2025, a situation whose
maximum duration ended between 1 January and 2 July 2025 is covered by neither number. Tested on 1
January 2025, the date of effects of art. 128, n.º 1 covers it. -/
theorem art52_gap_early_2025 (d : Date) (h1 : (⟨2025, 1, 1⟩ : Date) ≤ d) (h2 : d < entryIntoForce)
    (t b w o : Bool) : art52_extended t d b w o = false := by
  have h1' : (⟨2025, 1, 1⟩ : Date).key ≤ d.key := h1
  have h2' : d.key < entryIntoForce.key := h2
  have hA : ¬ (d ≤ (⟨2024, 12, 31⟩ : Date)) := by
    show ¬ (d.key ≤ _); simp [Date.key] at h1' ⊢; omega
  have hB : ¬ (entryIntoForce ≤ d) := by
    show ¬ (entryIntoForce.key ≤ d.key); omega
  unfold art52_extended art52_inScope art52_existingAtEIF
  simp [hA, hB]

/-! ## Art. 54 — staff acts -/

/-- Source: DLR 2/2025/M [decreto] art. 54 n.º 1, n.º 2 (vigor 1900-01-01). Control required in 2025. -/
inductive Art54Control | opinion | communication

/-- Source: DLR 2/2025/M [decreto] art. 54 n.º 1 f) (vigor 1900-01-01). A cession into the regional administration needs
an opinion if it increases staff, unless for public manager or management posts. -/
def art54_cessionNeedsOpinion (increasesStaff managerOrGestor : Bool) : Bool := increasesStaff && !managerOrGestor

/-- Source: DLR 2/2025/M [decreto] art. 54 n.º 3, n.º 4 (vigor 1900-01-01). The opinion depends on a prior budget-cover
declaration, except where the transfer of the remuneration funds is mandatory. -/
def art54_opinionAdmissible (budgetCover transferMandatory : Bool) : Bool := budgetCover || transferMandatory

/-- Source: DLR 2/2025/M [decreto] art. 54 n.º 7 (vigor 1900-01-01). Acts done without the required opinion or
communication are null. -/
def art54_null (_c : Art54Control) (observed : Bool) : Bool := !observed

/-! ## Art. 57 — registrars' incentive -/

/-- Source: DLR 2/2025/M [decreto] art. 57 (vigor 1900-01-01). A registrar. -/
structure Art57Registrar where
  afterDL247 : Bool          -- took office after DL 247/2003 came into force
  tookOffice : Date          -- in an external service of the DRAJ
  servingInRAM : Bool
  enteredRAMQuadro : Bool    -- n.º 3 a)
  alreadyBenefits : Bool     -- n.º 3 c)

/-- Source: DLR 2/2025/M [decreto] art. 57 n.º 1, n.º 3 (vigor 1900-01-01). Entitled to the incentive(s). -/
def art57_entitled (r : Art57Registrar) : Bool :=
  r.afterDL247 && decide (r.tookOffice ≤ (⟨2024, 12, 31⟩ : Date)) && r.servingInRAM &&
  !r.enteredRAMQuadro && !r.alreadyBenefits

/-- Source: DLR 2/2025/M [decreto] art. 57 n.º 1, n.º 2 (vigor 1900-01-01). Which incentive: the insularity incentive
once the DL 145/2019 art. 6 n.º 2 amount is fixed, otherwise the compensation and fixation incentives. -/
inductive Art57Incentive | insularity | compensationAndFixation

def art57_incentive (r : Art57Registrar) (insularityAmountFixed : Bool) : Option Art57Incentive :=
  if art57_entitled r then
    some (if insularityAmountFixed then .insularity else .compensationAndFixation)
  else none

/-! ## Art. 58 — SAF-MAR call regime -/

/-- Source: DLR 2/2025/M [decreto] art. 58 n.º 1, n.º 3 (vigor 1900-01-01). A call is lawful when a) urgent ship
transaction across time zones or b) unforeseeable situation, demonstrated in writing. -/
def art58_callLawful (urgentA unforeseeableB demonstratedInWriting : Bool) : Bool :=
  (urgentA || unforeseeableB) && demonstratedInWriting

/-- Source: DLR 2/2025/M [decreto] art. 58 n.º 2 (vigor 1900-01-01). The minimum 11-hour rest is guaranteed. -/
def art58_restOk (restHours : Nat) : Bool := decide (11 ≤ restHours)

/-- Source: DLR 2/2025/M [decreto] art. 58 n.º 4 (vigor 1900-01-01). Pay for call work: the overtime pay for the same
time plus 50 %, in 10⁻⁵ cent. -/
def art58_pay (overtimePay : Int) : Int := scaled overtimePay 150000

theorem art58_pay_ge (o : Int) (h : 0 ≤ o) : scaled o 100000 ≤ art58_pay o := by
  unfold art58_pay scaled; omega

/-! ## Art. 59 — extraordinary tenure of teachers -/

/-- Source: DLR 2/2025/M [decreto] art. 59 n.º 1, n.º 2 (vigor 1900-01-01). A teacher's record, counting only
contracts and service with the regional education department and with professional qualification. -/
structure Art59Teacher where
  annualFull2024_25 : Bool          -- fixed-term, annual and full timetable contract in 2024/2025
  consecutiveSameGroup : Nat        -- consecutive annual full contracts, same recruitment group
  consecutiveAnyGroup : Nat         -- consecutive annual full contracts, any group
  serviceYears : Nat

/-- Source: DLR 2/2025/M [decreto] art. 59 n.º 1, n.º 2 (vigor 1900-01-01). Tenured in the quadro de zona pedagógica
from 2025/2026. -/
def art59_tenured (t : Art59Teacher) : Bool :=
  t.annualFull2024_25 &&
  (decide (3 ≤ t.consecutiveSameGroup) || decide (4 ≤ t.consecutiveAnyGroup) || decide (5 ≤ t.serviceYears))

/-- Source: DLR 2/2025/M [decreto] art. 59 n.º 4, n.º 5 (vigor 1900-01-01). Acceptance deadline: two
working days after the list is published on entry into force. -/
def art59AcceptanceDeadline : Date :=
  Date.ofDays (cpaEnd calendario false entryIntoForce.toDays 2)

theorem art59_acceptance_deadline : art59AcceptanceDeadline = ⟨2025, 7, 7⟩ := by decide +kernel

/-! ## Art. 60 — teachers' caducity compensation -/

/-- Source: DLR 2/2025/M [decreto] art. 60 n.º 1 (vigor 1900-01-01). Deadline for a new contract: 31 December of the
year in which the next school year starts. -/
def art60_deadline (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart, 12, 31⟩

/-- Source: DLR 2/2025/M [decreto] art. 60 n.º 1 (vigor 1900-01-01). Compensation not due if a new contract is signed
by that deadline. -/
def art60_compensationDue (nextSchoolYearStart : Nat) (newContract : Option Date) : Bool :=
  match newContract with
  | some d => !decide (d ≤ art60_deadline nextSchoolYearStart)
  | none => true

/-- Source: DLR 2/2025/M [decreto] art. 60 n.º 2 (vigor 1900-01-01). Payment only from 1 January of the next year. -/
def art60_paymentFrom (nextSchoolYearStart : Nat) : Date := ⟨nextSchoolYearStart + 1, 1, 1⟩

theorem art60_payment_after_deadline (s : Nat) : art60_deadline s < art60_paymentFrom s := by
  show Date.key _ < Date.key _; simp [Date.key, art60_deadline, art60_paymentFrom]; omega

end Law.Acts.DLR_2_2025_M.P013
